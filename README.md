# ECO CITY – Green Action Map

Ứng dụng bản đồ cộng đồng và hành động xanh cho Đà Lạt: báo cáo điểm rác, tham gia dọn rác, tích điểm và đổi quà.

**REPORT – CLEAN – EARN – SHARE**

## Tệp

| Tệp | Nội dung |
|---|---|
| `index.html` | Giao diện, CSS (Premium Eco-Tech UI) |
| `app.js` | Toàn bộ logic: bản đồ Leaflet, báo cáo, nhiệm vụ, điểm, đổi quà, thống kê, quản trị |
| `demo.json` | Dữ liệu DEMO minh họa (không phải số liệu môi trường đã xác minh) |

## Chạy trên máy

Mở terminal trong thư mục này rồi chạy:

```
python3 -m http.server 8000
```

Sau đó mở http://localhost:8000. (Không mở trực tiếp bằng file:// vì app cần tải demo.json.)

## Đưa lên mạng bằng GitHub Pages

1. Settings → Pages
2. Source: **Deploy from a branch**, Branch: **main**, thư mục **/(root)** → Save
3. Sau 1–2 phút, app chạy ở `https://<tên-tài-khoản>.github.io/<tên-repo>/`

Trên GitHub Pages, bản đồ OpenStreetMap thật, GPS và tìm địa chỉ đều hoạt động.

## Tính năng đợt 1 (mới)

- **Vườn xanh:** mỗi tài khoản có một cây ảo lớn theo tổng điểm tích lũy (Mầm non 0 → Cây con 100 → Cây trưởng thành 300 → Rừng xanh 1.000). Mở khóa Thông Đà Lạt, Cẩm tú cầu (150), Mai anh đào (400). Đổi quà không làm cây nhỏ lại; 7 ngày không hoạt động cây hơi héo.
- **Trước & sau:** thanh trượt so sánh ảnh trước/sau khi dọn; tạo ảnh thành tích (logo, số kg, mã QR) để chia sẻ Facebook/Zalo.
- **Tác động xanh cá nhân:** kg rác, số chai nhựa, điểm rác đã dọn, báo cáo được xác minh, biểu đồ theo tháng (chỉ tính hoạt động đã xác nhận).
- **Cảnh báo rác nguy hiểm:** đánh dấu kim tiêm, thủy tinh vỡ, hóa chất, pin, rác y tế; điểm hiện cảnh báo trên bản đồ, tình nguyện viên không nhận được nhiệm vụ (máy chủ chặn), quản trị viên có bộ lọc "Nguy hiểm".

## Cộng đồng xanh

Mở từ Trang chủ hoặc Cá nhân → Cộng đồng xanh.

- **Bảng tin:** đăng hoạt động kèm một ảnh hoặc cặp ảnh trước/sau; thả tim, bình luận. Nhiệm vụ dọn rác đã được xác nhận có nút "Đăng lên Cộng đồng xanh".
- **Kiểm duyệt:** bài của thành viên chỉ hiện sau khi duyệt ở Quản trị → Bài đăng. Quản trị viên xóa được mọi bài và bình luận; thành viên xóa được bài và bình luận của mình.
- **Chiến dịch:** xem và đăng ký; quản trị viên tạo chiến dịch mới.
- **Vinh danh:** cá nhân, tập thể và người thu gom nhiều rác nhất trong tháng, chỉ tính hoạt động đã xác nhận.
- Đăng bài không cộng điểm. Giới hạn: 10 bài/ngày, 10 bình luận/phút.

Máy chủ: `supabase/migrations/20261223_eco_community.sql` (chạy một lần, chỉ thêm mới, không đổi dữ liệu cũ).

## Dữ liệu dùng chung (Supabase)

Khi mở bằng link GitHub Pages hoặc Google Sites, app lưu dữ liệu chung trên Supabase (dự án `eco-city`, vùng Singapore):
- Mọi báo cáo, ảnh, điểm, đổi quà từ mọi máy đều về một nơi; trang Thống kê và Quản trị là số liệu thật.
- Người dùng đăng ký bằng tên đăng nhập + mật khẩu (GET STARTED) và đăng nhập lại trên mọi máy. Có lựa chọn "Dùng thử không cần tài khoản"; hồ sơ dùng thử chuyển máy bằng mã chuyển máy hoặc đặt mật khẩu sau trong Cá nhân.
- Mật khẩu được mã hóa (bcrypt) trên máy chủ; nhập sai nhiều lần sẽ bị khóa tạm.
- Quản trị viên: Cá nhân → Nhập mã quản trị. Quản trị viên có thể cấp quyền cho giáo viên khác ở Quản trị → Tài khoản.
- Máy chủ tự kiểm tra quyền: học sinh không tự cộng điểm, không tự duyệt báo cáo; đổi quà được kiểm tra điểm và số lượng ngay trên máy chủ; địa chỉ giao hàng chỉ chủ đơn và quản trị viên xem được.
- Gói miễn phí của Supabase tạm dừng dự án nếu cả tuần không có hoạt động — vào trang quản lý Supabase để mở lại nếu cần.

Khi mở trong Claude (artifact), app không kết nối được Supabase và chạy dữ liệu DEMO trên máy.
