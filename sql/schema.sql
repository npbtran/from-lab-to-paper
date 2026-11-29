-- From Lab to Paper — Supabase schema (bản nháp v0.1)
-- Cách dùng: Supabase → SQL Editor → New query → dán toàn bộ file → Run.
-- Sau đó thêm tài khoản giảng viên vào bảng admins (xem cuối file).

-- ========== Quản trị ==========
create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.admins enable row level security;
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admins where user_id = auth.uid());
$$;
create policy "admins read self" on public.admins for select using (user_id = auth.uid());

-- ========== Đơn đăng ký ==========
create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  order_code text not null unique check (order_code ~ '^FLP[A-Z0-9]{6}$'),
  package text not null check (package in ('self','feedback','group','tutor1','tutor3','tutor5')),
  amount integer not null default 0 check (amount >= 0),
  full_name text not null check (char_length(full_name) between 2 and 120),
  email text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  organization text, field text, level text,
  terms_accepted_at timestamptz not null,
  status text not null default 'pending' check (status in ('pending','paid','activated','cancelled')),
  paid_at timestamptz, note text
);
alter table public.orders enable row level security;
-- Khách chỉ được tạo đơn mới ở trạng thái pending; không đọc được đơn của ai.
create policy "anyone can create pending order" on public.orders for insert
  with check (status = 'pending' and paid_at is null);
create policy "admin manages orders" on public.orders for all using (public.is_admin()) with check (public.is_admin());

-- ========== Mã kích hoạt và quyền học ==========
create table if not exists public.activation_codes (
  code text primary key,
  order_id uuid references public.orders(id),
  package text not null,
  months integer not null default 6,
  created_at timestamptz not null default now(),
  used_by uuid references auth.users(id),
  used_at timestamptz
);
alter table public.activation_codes enable row level security;
create policy "admin manages codes" on public.activation_codes for all using (public.is_admin()) with check (public.is_admin());

create table if not exists public.enrollments (
  user_id uuid not null references auth.users(id) on delete cascade,
  package text not null,
  starts_at timestamptz not null default now(),
  expires_at timestamptz not null,
  primary key (user_id, package)
);
alter table public.enrollments enable row level security;
create policy "user reads own enrollments" on public.enrollments for select using (user_id = auth.uid());
create policy "admin manages enrollments" on public.enrollments for all using (public.is_admin()) with check (public.is_admin());

-- Người học nhập mã sau khi đăng nhập: hàm này kiểm tra mã và mở quyền học.
create or replace function public.redeem_code(p_code text) returns text
language plpgsql security definer set search_path = public as $$
declare c public.activation_codes;
begin
  if auth.uid() is null then return 'not_signed_in'; end if;
  select * into c from public.activation_codes where code = upper(trim(p_code)) for update;
  if not found then return 'invalid'; end if;
  if c.used_by is not null then return 'used'; end if;
  update public.activation_codes set used_by = auth.uid(), used_at = now() where code = c.code;
  insert into public.enrollments(user_id, package, expires_at)
    values (auth.uid(), c.package, now() + make_interval(months => c.months))
    on conflict (user_id, package) do update set expires_at = excluded.expires_at;
  if c.order_id is not null then update public.orders set status = 'activated' where id = c.order_id; end if;
  return 'ok';
end; $$;
revoke all on function public.redeem_code(text) from public;
grant execute on function public.redeem_code(text) to authenticated;

-- ========== Nội dung bài học (nội dung trả phí nằm ở đây, KHÔNG nằm trên GitHub) ==========
create table if not exists public.lessons (
  id text primary key,                 -- ví dụ 'm1-u2'
  module integer not null, unit integer not null,
  title text not null, content_html text not null,
  min_package text not null default 'self' check (min_package in ('free','self','feedback')),
  sort integer not null default 0
);
alter table public.lessons enable row level security;
create policy "free lessons are public" on public.lessons for select using (min_package = 'free');
create policy "enrolled users read lessons" on public.lessons for select using (
  exists (select 1 from public.enrollments e where e.user_id = auth.uid() and e.expires_at > now()
          and (e.package = 'feedback' or (e.package in ('self','group') and lessons.min_package in ('free','self'))))
);
create policy "admin manages lessons" on public.lessons for all using (public.is_admin()) with check (public.is_admin());

-- ========== Tiến độ, bài nộp, góp ý ==========
create table if not exists public.progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id text not null references public.lessons(id),
  score jsonb, completed_at timestamptz default now(),
  primary key (user_id, lesson_id)
);
alter table public.progress enable row level security;
create policy "user manages own progress" on public.progress for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "admin reads progress" on public.progress for select using (public.is_admin());

create table if not exists public.submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  task text not null,                  -- ví dụ 'baseline-essay', 'm2-introduction', 'm4-proposal-draft'
  version integer not null default 1,
  body text not null,
  word_count integer,
  started_at timestamptz, submitted_at timestamptz not null default now(),
  feedback text, feedback_at timestamptz
);
alter table public.submissions enable row level security;
create policy "user inserts own submissions" on public.submissions for insert with check (user_id = auth.uid() and feedback is null);
create policy "user reads own submissions" on public.submissions for select using (user_id = auth.uid());
create policy "admin manages submissions" on public.submissions for all using (public.is_admin()) with check (public.is_admin());

-- ========== Đồng ý tham gia nghiên cứu (tách riêng với điều khoản học) ==========
create table if not exists public.consents (
  user_id uuid primary key references auth.users(id) on delete cascade,
  research_consent boolean not null default false,
  consent_version text not null,
  decided_at timestamptz not null default now(),
  withdrawn_at timestamptz
);
alter table public.consents enable row level security;
create policy "user manages own consent" on public.consents for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "admin reads consents" on public.consents for select using (public.is_admin());

-- Bảng xuất dữ liệu nghiên cứu: chỉ người đồng ý và chưa rút lại; dùng mã thay cho email.
create table if not exists public.research_ids (
  user_id uuid primary key references auth.users(id) on delete cascade,
  learner_code text not null unique default ('L' || lpad((floor(random()*1000000))::int::text, 6, '0'))
);
alter table public.research_ids enable row level security;
create policy "admin manages research ids" on public.research_ids for all using (public.is_admin()) with check (public.is_admin());

create or replace view public.research_export with (security_invoker = true) as
  select r.learner_code, s.task, s.version, s.word_count, s.started_at, s.submitted_at, s.body
  from public.submissions s
  join public.consents c on c.user_id = s.user_id and c.research_consent and c.withdrawn_at is null
  join public.research_ids r on r.user_id = s.user_id;

-- ========== Sau khi chạy file ==========
-- 1. Authentication → Users → tạo tài khoản giảng viên bằng email của cô.
-- 2. Chạy lệnh dưới, thay email:
-- insert into public.admins(user_id) select id from auth.users where email = 'email-cua-co@example.com';
