import '../../model/partner/notification_models.dart';

/// Abstract interface for NotificationRepository.
abstract class NotificationRepository {
  /// Stream of notifications list for live updates.
  Stream<List<AppNotification>> watchNotifications();

  /// Get current notifications.
  Future<List<AppNotification>> getNotifications();

  /// Mark notification as read.
  Future<void> markRead(String id);

  /// Mark all notifications as read.
  Future<void> markAllRead();

  /// Delete notification by ID.
  Future<void> deleteNotification(String id);

  /// Restore deleted notification (undo).
  Future<void> restoreNotification(AppNotification notification);
}
