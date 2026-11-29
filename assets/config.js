// From Lab to Paper — cấu hình site.
// Điền các giá trị bên dưới khi đã có. Để trống thì trang đăng ký hiện thông báo "sắp mở".
// KHÔNG dán service_role key hay mật khẩu database vào file này: file này công khai trên GitHub.
window.FLP_CONFIG = {
  // Supabase: Project Settings → API
  SUPABASE_URL: "",
  SUPABASE_ANON_KEY: "",

  // Tài khoản nhận tiền (dùng để tạo mã VietQR). bankId: mã ngân hàng theo VietQR, ví dụ "VCB", "ACB", "TCB".
  BANK: { bankId: "", accountNo: "", accountName: "" },

  // Email liên hệ hiển thị trên site
  CONTACT_EMAIL: "anita.baotran@gmail.com",

  // Số Zalo liên hệ (chỉ chữ số, ví dụ "0912345678"). Để trống thì không hiện.
  ZALO: "",

  // Link trang đặt lịch Google Calendar cho kèm 1-1
  BOOKING_URL: "",

  // Giá các gói (VNĐ). Để 0 nghĩa là "công bố sau".
  PRICES: { self: 0, feedback: 0, group: 0, tutor1: 0, tutor3: 0, tutor5: 0 }
};
