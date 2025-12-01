# Tính năng Cảnh báo Chi tiêu Vượt mức

## Mô tả

Ứng dụng quản lý chi tiêu đã được cập nhật với tính năng cảnh báo toàn diện khi chi tiêu vượt quá hạn mức. Hệ thống bao gồm:

1. **Notification Push** - Thông báo tự động trên điện thoại
2. **Visual Alert** - Thẻ cảnh báo trên trang chủ
3. **Kiểm tra Ngân sách Thông minh** - Phát hiện cảnh báo khi dùng ≥80% hạn mức

## Tính năng Chi tiết

### 1. Notification Push ⏰

Khi thêm chi tiêu mới, ứng dụng sẽ tự động gửi notification:

- **Cảnh báo Vượt mức** (🔴 Cao cấp):

  - Gửi khi chi tiêu vượt quá hạn mức đã được thiết lập
  - Hiển thị: Tên danh mục, tổng chi tiêu, hạn mức, số tiền vượt

- **Cảnh báo Gần mức** (🟡 Trung bình):

  - Gửi khi chi tiêu đạt ≥80% hạn mức nhưng chưa vượt
  - Giúp người dùng chủ động kiểm soát chi tiêu

- **Thông báo Thành công** (✅ Thấp):
  - Xác nhận chi tiêu được ghi nhận (có thể tắt)

### 2. Visual Alert - Trang chủ 📊

Trên trang Tổng quan (tab đầu tiên), có section **"⚠️ Cảnh báo chi tiêu"** hiển thị:

- **Danh mục có cảnh báo** (nếu không có sẽ ẩn)
- **Thanh tiến trình** cho mỗi danh mục:

  - 🟢 Xanh lá: Dưới 80% (an toàn)
  - 🟡 Cam: 80-99% (cảnh báo)
  - 🔴 Đỏ: >100% (vượt mức)

- **Thông tin chi tiết**:
  - Số tiền đã chi / hạn mức
  - Phần trăm sử dụng
  - Thông báo nếu vượt mức

### 3. Quy trình Hoạt động 🔄

```
1. Người dùng thêm chi tiêu mới
   ↓
2. TransactionController.addExpenseAndCheck() được gọi
   ↓
3. BudgetService kiểm tra tổng chi tiêu trong kỳ
   ↓
4. Phát hiện cảnh báo (nếu có)
   ↓
5. NotificationService gửi notification tương ứng
   ↓
6. Giao diện Tổng quan cập nhật và hiển thị cảnh báo
```

## File Thêm/Sửa

### File Thêm:

- `lib/services/notification_service.dart` - Dịch vụ quản lý notification
- `lib/views/home/widgets/budget_warning_card.dart` - Widget hiển thị cảnh báo
- `lib/views/home/widgets/budget_alert_section.dart` - Section cảnh báo trên trang chủ

### File Sửa:

- `pubspec.yaml` - Thêm dependency `flutter_local_notifications`
- `lib/main.dart` - Khởi tạo NotificationService
- `lib/controllers/transaction_controller.dart` - Thêm logic gửi notification
- `lib/views/home/overview_tab.dart` - Thêm BudgetAlertSection vào giao diện

## Dependencies Thêm

```yaml
flutter_local_notifications: ^18.0.0
```

## Cấu hình Android

Thêm vào `android/app/build.gradle`:

```gradle
compileSdkVersion 34
```

Thêm vào `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

## Cấu hình iOS

iOS 10+ hỗ trợ native local notifications, không cần cấu hình thêm.

## Hướng Dẫn Sử dụng 📱

1. **Thiết lập Hạn mức chi tiêu**:

   - Vào tab "Ngân sách"
   - Thiết lập hạn mức và kỳ cho mỗi danh mục

2. **Thêm Chi tiêu**:

   - Nhấn nút "+" trên trang chủ
   - Điền thông tin chi tiêu
   - Chọn danh mục
   - Nhấn "Lưu"
   - ⏰ Notification sẽ gửi tự động (nếu có cảnh báo)

3. **Kiểm tra Cảnh báo**:
   - Xem section "⚠️ Cảnh báo chi tiêu" trên trang Tổng quan
   - Danh mục ở gần hạn mức sẽ được highlight

## Tùy chỉnh 🎨

### Thay đổi Ngưỡng Cảnh báo:

Chỉnh sửa trong `lib/controllers/transaction_controller.dart`:

```dart
// Hiện tại: 80%
if (percentageUsed >= 80) {
  // Đổi 80 thành giá trị mong muốn
}
```

### Tùy chỉnh Biểu tượng Notification:

Chỉnh sửa `lib/services/notification_service.dart`:

- Android: Thay đổi icon sử dụng `ic_launcher` (mặc định)
- iOS/Android: Tùy chỉnh màu sắc, âm thanh, v.v.

## Ghi chú ⚠️

- Notification yêu cầu quyền trên Android 13+ và iOS 10+
- Ứng dụng sẽ tự động yêu cầu quyền khi được khởi chạy
- Dữ liệu notification được lưu local, không gửi lên máy chủ
- Cảnh báo được kiểm tra thực thời mỗi khi thêm chi tiêu mới

## Troubleshooting 🔧

**Notification không xuất hiện:**

1. Kiểm tra cài đặt thông báo trên điện thoại
2. Đảm bảo ứng dụng có quyền POST_NOTIFICATIONS
3. Kiểm tra Flutter SDK phiên bản 3.9.2+

**Cảnh báo không cập nhật:**

1. Đảm bảo category được chọn đúng
2. Kiểm tra lại hạn mức category
3. Reload ứng dụng (hot reload hoặc restart)
