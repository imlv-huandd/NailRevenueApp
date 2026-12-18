# Nail Revenue App (iOS)

App SwiftUI (iOS 16+) cho chủ tiệm nail: nhập doanh thu chi tiết hằng ngày
(theo dịch vụ/thợ/hình thức thanh toán), xem tổng doanh thu trên lịch
(calendar), và xem báo cáo tổng hợp theo tháng (biểu đồ + breakdown).

Môi trường build hiện tại không có macOS/Xcode nên source code này được viết
sẵn để bạn mở trên máy Mac. Project Xcode (`NailRevenueApp.xcodeproj`) đã được
commit sẵn cùng source, kèm shared scheme nên mở lên là build/run được ngay.

## Yêu cầu

- macOS + Xcode 15+ (hỗ trợ iOS 16 deployment target, Swift Charts)

## Mở project và chạy

```bash
cd ios/NailRevenueApp
open NailRevenueApp.xcodeproj
```

Sau đó chọn simulator (hoặc thiết bị thật) và Run (Cmd+R).

Nếu cần thêm file/target mới và muốn sinh lại `.xcodeproj` từ khai báo khai
báo YAML, có thể dùng [XcodeGen](https://github.com/yonaskolb/XcodeGen)
(`brew install xcodegen`) với `project.yml` đã có sẵn trong thư mục này:

```bash
xcodegen generate
```

Lệnh này sẽ ghi đè `NailRevenueApp.xcodeproj` hiện tại.

## Cấu hình kết nối tới backend

Mặc định app gọi `http://127.0.0.1:8000` (chạy đúng khi dùng iOS Simulator
và backend chạy trên cùng máy Mac). Nếu test trên thiết bị thật, hoặc
backend chạy trên máy khác trong mạng LAN:

1. Vào tab **Cài đặt** trong app sau khi đăng nhập.
2. Nhập Base URL mới, ví dụ `http://192.168.1.10:8000` (IP của máy chạy backend).
3. Nhấn "Lưu địa chỉ server".

`Info.plist` đã bật `NSAppTransportSecurity` exception cho `localhost`/`127.0.0.1`
để test với HTTP (không mã hóa TLS) trong môi trường dev. Khi deploy thật,
nên đổi backend sang HTTPS và bỏ exception này.

## Cấu trúc thư mục

```
Sources/
  App/            Entry point (NailRevenueApp.swift) + Info.plist
  Models/         Struct dữ liệu (Codable) khớp với response của backend
  Networking/     APIClient (URLSession async/await) + Keychain token store
  ViewModels/     ObservableObject cho từng màn hình (MVVM)
  Views/          Màn hình SwiftUI (Login, Calendar, Day detail, Add entry,
                  Monthly report, Settings)
```

## Luồng chính

1. **Đăng nhập / Đăng ký** – mỗi chủ tiệm có tài khoản riêng (JWT, lưu trong Keychain).
2. **Tab Lịch** – calendar theo tháng, mỗi ngày hiện tổng doanh thu rút gọn
   (vd "1.2M"); bấm vào 1 ngày để xem chi tiết từng lượt thu, thêm/sửa/xóa.
3. **Thêm doanh thu** – nhập dịch vụ, thợ thực hiện (không bắt buộc), số tiền,
   hình thức thanh toán, ghi chú.
4. **Tab Báo cáo** – chọn tháng, xem tổng doanh thu, trung bình/ngày, biểu đồ
   cột theo ngày (Swift Charts), và breakdown theo dịch vụ / thợ / hình thức
   thanh toán.
5. **Tab Cài đặt** – xem thông tin tài khoản, đổi địa chỉ server, đăng xuất.
