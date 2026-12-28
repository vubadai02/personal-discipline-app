# Kỷ luật cá nhân

Ứng dụng web theo dõi thói quen cá nhân bằng giao diện tiếng Việt. Ứng dụng hỗ trợ lịch hằng ngày hoặc theo thứ trong tuần, đánh dấu hoàn thành, nhắc nhở trong app và thống kê tỷ lệ hoàn thành.

## Yêu cầu

- Flutter 3.47.7
- Google Chrome

## Chạy ứng dụng

Tại thư mục dự án, chạy:

```shell
flutter pub get
flutter run -d chrome --web-port=5000
```

Giữ cổng `5000` khi chạy ứng dụng. Trên web, dữ liệu được lưu theo địa chỉ (origin) của ứng dụng, bao gồm cổng; đổi cổng có thể khiến ứng dụng hiển thị một vùng dữ liệu khác.

## Thử các tính năng

1. **Thêm thói quen:** ở tab **Thói quen**, bấm nút `+`, nhập tên, chọn **Hằng ngày** hoặc các ngày trong tuần, tùy chọn mô tả và giờ nhắc, rồi bấm **Lưu**.
2. **Sửa thói quen:** chạm vào một thẻ thói quen, cập nhật thông tin và bấm **Lưu**.
3. **Xóa thói quen:** mở thẻ cần xóa, bấm **Xóa thói quen**, rồi xác nhận. Lịch sử hoàn thành của thói quen đó cũng bị xóa.
4. **Đánh dấu hoàn thành:** tại tab **Thói quen**, bấm ô đánh dấu của thói quen đến hạn hôm nay. Bấm lại để bỏ đánh dấu. Thói quen không đến hạn hôm nay sẽ không thể đánh dấu.
5. **Nhắc nhở trong app:** đặt giờ nhắc khi tạo hoặc sửa thói quen. Khi đến hoặc qua giờ nhắc mà thói quen chưa hoàn thành, thẻ hiển thị nhãn **Đã tới giờ nhắc**. Nhắc nhở được tính khi màn hình được dựng lại; không có thông báo hệ thống.
6. **Thống kê:** mở tab **Thống kê**, chọn **Ngày**, **Tuần** hoặc **Tháng** để xem tỷ lệ hoàn thành và biểu đồ. Các khoảng hiện tại chỉ tính đến hôm nay; những ngày trước ngày tạo thói quen không được tính là lần đến hạn.

## Hạn chế đã biết

- Dữ liệu web được lưu trong bộ nhớ của trình duyệt (localStorage qua SharedPreferences). Xóa dữ liệu duyệt web sẽ làm mất các thói quen và lịch sử hoàn thành.
- Bản web không gửi thông báo hệ thống; nhắc nhở chỉ hiển thị bên trong ứng dụng.
- Nếu sửa tần suất của một thói quen, cách tính số lần đến hạn cho cả những ngày đã qua sẽ sử dụng tần suất mới.
