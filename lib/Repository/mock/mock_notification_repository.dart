import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/notification_models.dart';
import '../notification_repository.dart';

/// Mock implementation of NotificationRepository with 14 notifications spread over Today, Yesterday, and Earlier.
class MockNotificationRepository implements NotificationRepository {
  final List<AppNotification> _notifications = [];
  final StreamController<List<AppNotification>> _controller =
      StreamController<List<AppNotification>>.broadcast();

  bool _hasStartedLiveDemo = false;

  MockNotificationRepository() {
    _seedNotifications();
  }

  void _seedNotifications() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final earlier = today.subtract(const Duration(days: 3));

    _notifications.addAll([
      // TODAY (5 items, 3 unread)
      AppNotification(
        id: 'NOTIF-101',
        type: NotificationType.newBooking,
        title: 'New Booking Request',
        body: 'Aayush Shrestha booked Table 3 for 4 guests today at 7:30 PM.',
        createdAt: now.subtract(const Duration(minutes: 5)),
        isRead: false,
        targetType: 'booking',
        targetId: 'BK-1029',
      ),
      AppNotification(
        id: 'NOTIF-102',
        type: NotificationType.paymentConfirmed,
        title: 'Payment Confirmed',
        body: 'Deposit of Rs. 1,000 received via eSewa for booking BK-1029.',
        createdAt: now.subtract(const Duration(minutes: 12)),
        isRead: false,
        targetType: 'booking',
        targetId: 'BK-1029',
      ),
      AppNotification(
        id: 'NOTIF-103',
        type: NotificationType.newPreOrder,
        title: 'Pre-Order Received',
        body: 'Pre-order of 2x Woodfired Pizza (Rs. 1,940) received for BK-1029.',
        createdAt: now.subtract(const Duration(minutes: 25)),
        isRead: false,
        targetType: 'order',
        targetId: 'OD-2041',
      ),
      AppNotification(
        id: 'NOTIF-104',
        type: NotificationType.queueUpdate,
        title: 'Walk-in Party Joined Queue',
        body: 'Party of 4 (Priyanka Karki) joined digital queue (#2 in line).',
        createdAt: now.subtract(const Duration(hours: 1)),
        isRead: true,
        targetType: 'queue',
        targetId: 'QE-102',
      ),
      AppNotification(
        id: 'NOTIF-105',
        type: NotificationType.bookingCancelled,
        title: 'Booking Cancelled by Guest',
        body: 'Rohan Karki cancelled booking BK-0941 for Table 7.',
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: true,
        targetType: 'booking',
        targetId: 'BK-0941',
      ),

      // YESTERDAY (5 items)
      AppNotification(
        id: 'NOTIF-106',
        type: NotificationType.newBooking,
        title: 'New Booking Confirmed',
        body: 'Sita Gurung booked Table 4 for 4 guests.',
        createdAt: yesterday.add(const Duration(hours: 18)),
        isRead: true,
        targetType: 'booking',
        targetId: 'BK-1025',
      ),
      AppNotification(
        id: 'NOTIF-107',
        type: NotificationType.paymentConfirmed,
        title: 'Payment Received',
        body: 'Deposit of Rs. 1,000 confirmed via Khalti.',
        createdAt: yesterday.add(const Duration(hours: 17)),
        isRead: true,
        targetType: 'booking',
        targetId: 'BK-1025',
      ),
      AppNotification(
        id: 'NOTIF-108',
        type: NotificationType.refundUpdate,
        title: 'Refund Processed',
        body: 'Rs. 1,000 deposit refund completed for cancelled booking BK-0995.',
        createdAt: yesterday.add(const Duration(hours: 14)),
        isRead: true,
        targetType: 'booking',
        targetId: 'BK-0995',
      ),
      AppNotification(
        id: 'NOTIF-109',
        type: NotificationType.queueUpdate,
        title: 'Queue Table Offered',
        body: 'Table 1 offered to Aashish Gurung (Party of 2).',
        createdAt: yesterday.add(const Duration(hours: 12)),
        isRead: true,
        targetType: 'queue',
        targetId: 'QE-101',
      ),
      AppNotification(
        id: 'NOTIF-110',
        type: NotificationType.system,
        title: 'Weekly Operating Hours Saved',
        body: 'Your weekly operating hours schedule was updated.',
        createdAt: yesterday.add(const Duration(hours: 8)),
        isRead: true,
      ),

      // EARLIER (4 items)
      AppNotification(
        id: 'NOTIF-111',
        type: NotificationType.system,
        title: 'Partner Application Approved',
        body: 'Welcome to Boo-KAA Partner! Your restaurant Cloud Cafe is live.',
        createdAt: earlier,
        isRead: true,
      ),
      AppNotification(
        id: 'NOTIF-112',
        type: NotificationType.newBooking,
        title: 'New Booking Received',
        body: 'Pradeep Maharjan booked Table 10.',
        createdAt: earlier.add(const Duration(hours: 2)),
        isRead: true,
        targetType: 'booking',
        targetId: 'BK-1002',
      ),
      AppNotification(
        id: 'NOTIF-113',
        type: NotificationType.paymentConfirmed,
        title: 'Deposit Received',
        body: 'Rs. 1,000 deposit confirmed for BK-1002.',
        createdAt: earlier.add(const Duration(hours: 3)),
        isRead: true,
        targetType: 'booking',
        targetId: 'BK-1002',
      ),
      AppNotification(
        id: 'NOTIF-114',
        type: NotificationType.system,
        title: 'Holiday Schedule Added',
        body: 'Staff Training Day special hours were added for Dec 4, 2026.',
        createdAt: earlier.add(const Duration(hours: 5)),
        isRead: true,
      ),
    ]);
  }

  void _notifyListeners() {
    if (!_controller.isClosed) {
      _controller.add(List.unmodifiable(_notifications));
    }
  }

  @override
  Stream<List<AppNotification>> watchNotifications() {
    if (kDebugMode && !_hasStartedLiveDemo) {
      _hasStartedLiveDemo = true;
      Timer(const Duration(seconds: 30), () {
        final now = DateTime.now();
        final liveNotif = AppNotification(
          id: 'NOTIF-LIVE-${now.millisecondsSinceEpoch}',
          type: NotificationType.newBooking,
          title: 'Live Booking Alert',
          body: 'Sunil Gurung booked Table 4 for 2 guests.',
          createdAt: now,
          isRead: false,
          targetType: 'booking',
          targetId: 'BK-1088',
        );
        _notifications.insert(0, liveNotif);
        _notifyListeners();
      });
    }

    Future.microtask(() => _notifyListeners());
    return _controller.stream;
  }

  @override
  Future<List<AppNotification>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_notifications);
  }

  @override
  Future<void> markRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
      _notifyListeners();
    }
  }

  @override
  Future<void> markAllRead() async {
    await Future.delayed(const Duration(milliseconds: 300));
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    _notifyListeners();
  }

  @override
  Future<void> deleteNotification(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _notifications.removeWhere((n) => n.id == id);
    _notifyListeners();
  }

  @override
  Future<void> restoreNotification(AppNotification notification) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _notifications.add(notification);
    _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _notifyListeners();
  }

  // TODO: Replace mock notification repository implementation with ApiNotificationRepository for Flask REST API.
}
