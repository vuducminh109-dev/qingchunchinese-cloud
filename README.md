# qingchunchinese.cloud

Web trung tâm tiếng Trung qingchunchinese (青春中文): Trang Chủ, Sách Tương Tác (HSK 1 đến 4), Trò Chơi, đăng nhập, mở sách theo thanh toán và trang Quản Trị.

- Một file `index.html` tĩnh, chạy trên GitHub Pages (tên miền trong `CNAME`).
- Đăng nhập, quyền đọc sách, yêu cầu mở khoá và quản trị dùng Supabase: `config.js` (địa chỉ và khoá anon công khai) và `supabase/schema.sql` (bảng và quyền RLS).
- Quyền xem liên kết sách được khoá ở phía máy chủ (RLS), không chỉ ẩn nút trên giao diện.
