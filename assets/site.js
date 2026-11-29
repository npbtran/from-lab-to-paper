// From Lab to Paper — shared header, footer and helpers
(function () {
  const pages = [
    ["index.html", "Khóa học"],
    ["bai-hoc-mau.html", "Học thử"],
    ["giang-vien.html", "Giảng viên"],
    ["kem-1-1.html", "Kèm 1-1"],
  ];
  const here = location.pathname.split("/").pop() || "index.html";
  const head = document.getElementById("site-head");
  if (head) {
    head.className = "site-head";
    head.innerHTML = `
      <div class="wrap">
        <a class="brand" href="index.html"><span class="brand-mark">LP</span>From Lab to Paper</a>
        <button class="menu-btn" aria-label="Mở menu">☰</button>
        <nav class="nav">
          ${pages.map(([h, t]) => `<a href="${h}" class="${h === here ? "active" : ""}">${t}</a>`).join("")}
          <a class="btn small" href="dang-ky.html">Đăng ký</a>
        </nav>
      </div>`;
    head.querySelector(".menu-btn").addEventListener("click", () => head.querySelector(".nav").classList.toggle("open"));
  }
  const foot = document.getElementById("site-foot");
  if (foot) {
    const email = (window.FLP_CONFIG || {}).CONTACT_EMAIL;
    const zalo = (window.FLP_CONFIG || {}).ZALO;
    foot.innerHTML = `
      <div class="wrap">
        <div><b>From Lab to Paper</b> · Viết khoa học bằng tiếng Anh – từ phòng thí nghiệm đến bài báo<br>
        © ${new Date().getFullYear()} TS. Nguyễn Phương Bảo Trân. Nội dung khóa học thuộc bản quyền tác giả.</div>
        <div><a href="chinh-sach.html">Điều khoản và chính sách dữ liệu</a>${email ? ` · <a href="mailto:${email}">${email}</a>` : ""}${zalo ? ` · <a href="https://zalo.me/${zalo}" target="_blank" rel="noopener">Zalo ${zalo}</a>` : ""}</div>
      </div>`;
  }
})();

window.FLP = {
  cfg() { return window.FLP_CONFIG || {}; },
  supabaseReady() { const c = this.cfg(); return !!(c.SUPABASE_URL && c.SUPABASE_ANON_KEY && window.supabase); },
  client() { const c = this.cfg(); return window.supabase.createClient(c.SUPABASE_URL, c.SUPABASE_ANON_KEY); },
  contactHTML() {
    const c = this.cfg(), parts = [];
    if (c.CONTACT_EMAIL) parts.push(`email <a href="mailto:${c.CONTACT_EMAIL}">${c.CONTACT_EMAIL}</a>`);
    if (c.ZALO) parts.push(`Zalo <a href="https://zalo.me/${c.ZALO}" target="_blank" rel="noopener">${c.ZALO}</a>`);
    return parts.join(" hoặc ");
  },
  price(key) {
    const v = (this.cfg().PRICES || {})[key];
    return v ? v.toLocaleString("vi-VN") + " đ" : "Công bố khi mở đăng ký";
  },
};
