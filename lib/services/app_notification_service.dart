import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppNotification {
  final String id;
  final String userId; // Thêm userId để phân biệt người dùng
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  bool isRead;
  final Map<String, dynamic>? data; // Có thể chứa categoryId, amount, etc.

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.data,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'message': message,
    'type': type.toString(),
    'timestamp': timestamp.toIso8601String(),
    'isRead': isRead,
    'data': data,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      userId: json['userId'] as String? ?? '',
      title: json['title'] as String,
      message: json['message'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => NotificationType.transactionAdded,
      ),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isRead: json['isRead'] as bool? ?? false,
      data: json['data'] as Map<String, dynamic>?,
    );
  }
}

enum NotificationType {
  budgetOverLimit, // Vượt hạn mức
  budgetWarning, // Cảnh báo gần hạn mức
  transactionAdded, // Giao dịch mới được thêm
}

class AppNotificationService extends ChangeNotifier {
  final List<AppNotification> _notifications = [];
  bool _isDisposed = false;
  late SharedPreferences _prefs;
  static const String _storageKey = 'app_notifications';

  AppNotificationService() {
    initPrefs();
  }

  Future<void> initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    try {
      final jsonString = _prefs.getString(_storageKey);
      if (jsonString != null) {
        final List<dynamic> jsonList = jsonDecode(jsonString);
        _notifications.clear();
        for (var item in jsonList) {
          _notifications.add(AppNotification.fromJson(item));
        }
        _safeNotifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading notifications: $e');
    }
  }

  Future<void> _saveNotifications() async {
    try {
      final jsonList = _notifications.map((n) => n.toJson()).toList();
      await _prefs.setString(_storageKey, jsonEncode(jsonList));
    } catch (e) {
      debugPrint('Error saving notifications: $e');
    }
  }

  List<AppNotification> get notifications => _notifications;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Lấy notification của user hiện tại
  List<AppNotification> notificationsForCurrentUser() {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    return _notifications.where((n) => n.userId == userId).toList();
  }

  /// Lấy unread count của user hiện tại
  int get unreadCountForCurrentUser {
    return notificationsForCurrentUser().where((n) => !n.isRead).length;
  }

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
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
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
    _saveNotifications();
    _safeNotifyListeners();
  }

  /// Thêm notification cảnh báo gần hạn mức
  void addBudgetWarningNotification({
    required String categoryName,
    required num totalSpent,
    required num limitAmount,
    required double percentageUsed,
  }) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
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
    _saveNotifications();
    _safeNotifyListeners();
  }

  /// Thêm notification giao dịch mới
  void addTransactionNotification({
    required String type, // 'chi' hoặc 'thu'
    required String categoryName,
    required num amount,
    required num currentBalance,
  }) {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final icon = type == 'chi' ? '💸' : '💰';
    final actionText = type == 'chi' ? 'Chi tiêu' : 'Thu nhập';

    final notification = AppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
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
    _saveNotifications();
    _safeNotifyListeners();
  }

  /// Đánh dấu notification là đã đọc
  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index].isRead = true;
      _saveNotifications();
      _safeNotifyListeners();
    }
  }

  /// Đánh dấu tất cả là đã đọc
  void markAllAsRead() {
    for (var notification in _notifications) {
      notification.isRead = true;
    }
    _saveNotifications();
    _safeNotifyListeners();
  }

  /// Xóa notification
  void deleteNotification(String notificationId) {
    _notifications.removeWhere((n) => n.id == notificationId);
    _saveNotifications();
    _safeNotifyListeners();
  }

  /// Xóa tất cả notification
  void clearAll() {
    _notifications.clear();
    _saveNotifications();
    _safeNotifyListeners();
  }

  /// Xóa notification theo loại
  void clearByType(NotificationType type) {
    _notifications.removeWhere((n) => n.type == type);
    _saveNotifications();
    _safeNotifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
