import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../services/app_notification_service.dart';

class NotificationCenter extends StatelessWidget {
  final AppNotificationService notificationService;

  const NotificationCenter({super.key, required this.notificationService});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Thông báo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (notificationService.notificationsForCurrentUser().isNotEmpty)
            TextButton(
              onPressed: () {
                notificationService.clearAll();
                Navigator.pop(context);
              },
              child: const Text(
                'Xóa tất cả',
                style: TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
      body: notificationService.notificationsForCurrentUser().isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Không có thông báo',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notificationService
                  .notificationsForCurrentUser()
                  .length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final notification = notificationService
                    .notificationsForCurrentUser()[index];
                return _NotificationTile(
                  notification: notification,
                  onDismiss: () =>
                      notificationService.deleteNotification(notification.id),
                  onTap: () => notificationService.markAsRead(notification.id),
                );
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onDismiss;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onDismiss,
    required this.onTap,
  });

  Color _getBackgroundColor(NotificationType type) {
    switch (type) {
      case NotificationType.budgetOverLimit:
        return Colors.red.shade50;
      case NotificationType.budgetWarning:
        return Colors.orange.shade50;
      case NotificationType.transactionAdded:
        return Colors.blue.shade50;
    }
  }

  Color _getBorderColor(NotificationType type) {
    switch (type) {
      case NotificationType.budgetOverLimit:
        return Colors.red.shade300;
      case NotificationType.budgetWarning:
        return Colors.orange.shade300;
      case NotificationType.transactionAdded:
        return Colors.blue.shade300;
    }
  }

  IconData _getIcon(NotificationType type) {
    switch (type) {
      case NotificationType.budgetOverLimit:
        return Icons.error_outline;
      case NotificationType.budgetWarning:
        return Icons.warning_outlined;
      case NotificationType.transactionAdded:
        return Icons.attach_money_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeFormatter = DateFormat('HH:mm, dd/MM/yyyy', 'vi_VN');
    final timeStr = timeFormatter.format(notification.timestamp);

    return GestureDetector(
      onTap: onTap,
      child: Dismissible(
        key: Key(notification.id),
        onDismissed: (_) => onDismiss(),
        child: Container(
          decoration: BoxDecoration(
            color: _getBackgroundColor(notification.type),
            border: Border.all(
              color: _getBorderColor(notification.type),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Icon, Title, Time
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getBorderColor(
                        notification.type,
                      ).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getIcon(notification.type),
                      color: _getBorderColor(notification.type),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      notification.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!notification.isRead)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Message
              Text(
                notification.message,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),

              // Time
              Text(
                timeStr,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
