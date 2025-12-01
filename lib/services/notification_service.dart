import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  late FlutterLocalNotificationsPlugin _plugin;
  bool _isInitialized = false;

  NotificationService._internal() {
    _plugin = FlutterLocalNotificationsPlugin();
  }

  factory NotificationService() {
    return _instance;
  }

  /// Khởi tạo notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Cấu hình cho Android
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // Cấu hình cho iOS
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initSettings);

    // Yêu cầu quyền cho iOS
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    _isInitialized = true;
  }

  /// Gửi notification cảnh báo chi tiêu vượt mức
  Future<void> showBudgetOverLimitWarning({
    required String categoryName,
    required num totalSpent,
    required num limitAmount,
    required num exceedAmount,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'budget_warning',
      'Chi tiêu vượt mức',
      channelDescription: 'Thông báo khi chi tiêu vượt quá hạn mức',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final title = '⚠️ Chi tiêu vượt mức - $categoryName';
    final body =
        'Bạn đã chi $totalSpent đ / $limitAmount đ (Vượt ${exceedAmount.toStringAsFixed(0)} đ)';

    await _plugin.show(0, title, body, platformDetails);
  }

  /// Gửi notification cảnh báo chi tiêu gần mức (80% hạn mức)
  Future<void> showBudgetWarning({
    required String categoryName,
    required num totalSpent,
    required num limitAmount,
    required double percentageUsed,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'budget_alert',
      'Chi tiêu gần mức',
      channelDescription: 'Thông báo khi chi tiêu gần đạt hạn mức',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final title = '📊 Chi tiêu gần mức - $categoryName';
    final body =
        'Bạn đã dùng ${percentageUsed.toStringAsFixed(0)}% hạn mức ($totalSpent / $limitAmount đ)';

    await _plugin.show(1, title, body, platformDetails);
  }

  /// Gửi notification thông báo chi tiêu thành công
  Future<void> showExpenseAdded({
    required String categoryName,
    required num amount,
  }) async {
    if (!_isInitialized) await initialize();

    const androidDetails = AndroidNotificationDetails(
      'expense_added',
      'Chi tiêu được thêm',
      channelDescription: 'Thông báo chi tiêu được thêm thành công',
      importance: Importance.low,
      priority: Priority.low,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: false,
      presentSound: false,
    );

    const platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final title = '✅ Chi tiêu được thêm';
    final body = '$categoryName: ${amount.toStringAsFixed(0)} đ';

    await _plugin.show(2, title, body, platformDetails);
  }
}
