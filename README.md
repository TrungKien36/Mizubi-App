# Mizubi — Uống Nước & Chibi Văn Phòng

Ứng dụng Flutter thuần (**100% Offline**, không quảng cáo, không thu thập dữ liệu) hỗ trợ dân văn phòng duy trì thói quen uống đủ nước và thư giãn mắt theo quy tắc **20-20-20** mỗi ngày.

## Tính năng chính
- **Theo dõi lượng nước thông minh:** Tự động tính mục tiêu ml/ngày theo cân nặng (`Cân nặng × 30ml`), ghi nhận nhanh 4 mức hoặc 6 loại đồ uống quy đổi cấp nước, cảnh báo an toàn khi vượt ngưỡng.
- **Lịch nhắc thông báo cục bộ:** Nhắc định kỳ theo khung giờ thức dậy – đi ngủ, tự hủy mốc kế tiếp trong ngày khi đã uống, bật/tắt từng mốc giờ, hỗ trợ quyền báo thức chính xác (`SCHEDULE_EXACT_ALARM`) và nút gửi thông báo thử (**Thử ngay / Hẹn thử 5s**).
- **Nghỉ mắt 20-20-20:** Bộ đếm ngược 20 giây kèm thưởng Vé Gacha miễn phí (tối đa 3 phiên/ngày).
- **Chibi Gacha 0đ & 24 ngoại trang:** 8 trang phục, 8 kiểu tóc, 8 phụ kiện (vẽ vector `CustomPainter` với 3 bậc `R / SR / SSR`), bảo hiểm SSR 20 lượt. Ngoại trang **SSR** chỉ mở khóa độc quyền qua quay Gacha; **R / SR** có thể đổi trực tiếp bằng Điểm thân mật.
- **6 góc bàn làm việc minh họa:** `Bàn Giấy Ấm`, `Cửa Sổ Hoàng Hôn`, `Phòng Lưu Trữ Hổ Phách`, `Góc Trà Zen Dịu Mắt`, `Phòng Mực Đêm`, `Tầng Thượng Ánh Sao CEO`.
- **Thống kê & Thành tựu:** Biểu đồ 7 ngày / 1 tháng / 3 tháng, lịch chuỗi ngày, 5 cấp bậc danh hiệu và 6 huy hiệu thành tựu.

## Kiến trúc
Thuần Flutter (`StatefulWidget` + `setState` + `InheritedWidget`), không dùng `provider` hay thư viện quản lý trạng thái bên thứ ba:
- `lib/main.dart` — Trạng thái trung tâm (`MizubiAppState`) & điều hướng 5 tab.
- `lib/constants.dart` — Hằng số tập trung (cấp nước, Gacha, lịch nhắc, thống kê, layout).
- `lib/theme.dart` — Bảng màu & Material 3 theme offline.
- `lib/data/` — Mô hình dữ liệu, danh mục ngoại trang/bàn, `LocalStorage` (`SharedPreferences`), `LocalNotifier`.
- `lib/screens/` — Các màn hình giao diện.
- `lib/widgets/` — Nhân vật Chibi vector & các BottomSheet.

## Chạy & Build
```bash
flutter pub get
flutter run
flutter build appbundle --release
```
