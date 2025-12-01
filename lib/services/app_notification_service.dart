import 'package:flutter/foundation.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  bool isRead;
  final Map<String, dynamic>? data; // Có thể chứa categoryId, amount, etc.

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.data,
  });
}

enum NotificationType {
  budgetOverLimit, // Vượt hạn mức
  budgetWarning, // Cảnh báo gần hạn mức
  transactionAdded, // Giao dịch mới được thêm
}

class AppNotificationService extends ChangeNotifier {
  final List<AppNotification> _notifications = [];
  bool _isDisposed = false;

  List<AppNotification> get notifications => _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  List<AppNotification> get budgetNotifications => _notifications
      .where(
        (n) =>
            n.type == NotificationType.budgetOverLimit ||
            n.type == NotificationType.budgetWarning,
      )
      .toList();

  List<AppNotification> get transactionNotifications => _notifications
      .where((n) => n.type == NotificationType.transactionAdded)
      .toList();

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      try {
        notifyListeners();
      } catch (e) {
        // Bỏ qua lỗi nếu object đã dispose
      }
    }
  }

  /// Thêm notification vượt hạn mức
  void addBudgetOverLimitNotification({
    required String categoryName,
    required num totalSpent,
    required num limitAmount,
    required num exceedAmount,
  }) {
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '⚠️ Vượt hạn mức - $categoryName',
      message:
          'Bạn đã chi ${totalSpent.toStringAsFixed(0)} đ / ${limitAmount.toStringAsFixed(0)} đ (Vượt ${exceedAmount.toStringAsFixed(0)} đ)',
      type: NotificationType.budgetOverLimit,
      timestamp: DateTime.now(),
      data: {
        'categoryName': categoryName,
        'totalSpent': totalSpent,
        'limitAmount': limitAmount,
        'exceedAmount': exceedAmount,
      },
    );
    _notifications.insert(0, notification);
    _safeNotifyListeners();
  }

  /// Thêm notification cảnh báo gần hạn mức
  void addBudgetWarningNotification({
    required String categoryName,
    required num totalSpent,
    required num limitAmount,
    required double percentageUsed,
  }) {
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '📊 Chi tiêu gần mức - $categoryName',
      message:
          'Bạn đã dùng ${percentageUsed.toStringAsFixed(0)}% hạn mức (${totalSpent.toStringAsFixed(0)} / ${limitAmount.toStringAsFixed(0)} đ)',
      type: NotificationType.budgetWarning,
      timestamp: DateTime.now(),
      data: {
        'categoryName': categoryName,
        'totalSpent': totalSpent,
        'limitAmount': limitAmount,
        'percentageUsed': percentageUsed,
      },
    );
    _notifications.insert(0, notification);
    _safeNotifyListeners();
  }

  /// Thêm notification giao dịch mới
  void addTransactionNotification({
    required String type, // 'chi' hoặc 'thu'
    required String categoryName,
    required num amount,
    required num currentBalance,
  }) {
    final icon = type == 'chi' ? '💸' : '💰';
    final actionText = type == 'chi' ? 'Chi tiêu' : 'Thu nhập';

    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '$icon $actionText: $categoryName',
      message:
          '${amount.toStringAsFixed(0)} đ | Số dư: ${currentBalance.toStringAsFixed(0)} đ',
      type: NotificationType.transactionAdded,
      timestamp: DateTime.now(),
      data: {
        'categoryName': categoryName,
        'amount': amount,
        'currentBalance': currentBalance,
        'transactionType': type,
      },
    );
    _notifications.insert(0, notification);
    _safeNotifyListeners();
  }

  /// Đánh dấu notification là đã đọc
  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index].isRead = true;
      _safeNotifyListeners();
    }
  }

  /// Đánh dấu tất cả là đã đọc
  void markAllAsRead() {
    for (var notification in _notifications) {
      notification.isRead = true;
    }
    _safeNotifyListeners();
  }

  /// Xóa notification
  void deleteNotification(String notificationId) {
    _notifications.removeWhere((n) => n.id == notificationId);
    _safeNotifyListeners();
  }

  /// Xóa tất cả notification
  void clearAll() {
    _notifications.clear();
    _safeNotifyListeners();
  }

  /// Xóa notification theo loại
  void clearByType(NotificationType type) {
    _notifications.removeWhere((n) => n.type == type);
    _safeNotifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
