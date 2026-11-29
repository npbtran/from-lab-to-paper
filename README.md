# From Lab to Paper

Website khóa học **From Lab to Paper – Viết khoa học bằng tiếng Anh, từ phòng thí nghiệm đến bài báo** của TS. Nguyễn Phương Bảo Trân.

## Cấu trúc

| File | Nội dung |
| --- | --- |
| `index.html` | Trang giới thiệu khóa học, module, gói học, câu hỏi thường gặp |
| `bai-hoc-mau.html` | Bài học thử miễn phí (Module 1, Unit 1) có bài tập tự chấm |
| `giang-vien.html` | Hồ sơ giảng viên |
| `kem-1-1.html` | Các gói kèm 1-1 trực tuyến |
| `dang-ky.html` | Đăng ký, tạo mã đơn, mã QR chuyển khoản |
| `chinh-sach.html` | Điều khoản và chính sách dữ liệu (bản nháp) |
| `assets/config.js` | **Chỗ duy nhất cần sửa**: Supabase, tài khoản nhận tiền, email, giá |
| `sql/schema.sql` | Cấu trúc cơ sở dữ liệu Supabase |

## Nguyên tắc

- Repo này công khai. **Nội dung bài học trả phí không đặt trong repo**; chúng nằm trong bảng `lessons` của Supabase và chỉ tài khoản đã kích hoạt mới đọc được.
- Không đặt `service_role key` hay mật khẩu database vào bất kỳ file nào ở đây. `anon key` thì được phép, vì quyền truy cập đã khóa bằng Row Level Security.
- Không dùng logo hay tên trường đại học trên site.

## Bật site

1. Supabase → tạo project → SQL Editor → chạy `sql/schema.sql`.
2. Điền `assets/config.js`.
3. Settings → Pages → Deploy from branch `main` → `/ (root)`.
