import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../model/partner/notification_models.dart';
import '../../Repository/partner/notification_repository.dart';
import 'orders_view_model.dart';

/// ViewModel managing notification list, filters, read status, and undo deletion.
class NotificationsViewModel extends ChangeNotifier {
  final NotificationRepository repository;

  StreamSubscription<List<AppNotification>>? _subscription;

  ViewState _state = ViewState.loading;
  ViewState get state => _state;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<AppNotification> _allNotifications = [];

  // Filter: 'all', 'unread', 'bookings', 'orders', 'payments', 'queue'
  String _selectedFilter = 'all';
  String get selectedFilter => _selectedFilter;

  AppNotification? _lastDeletedNotification;
  AppNotification? get lastDeletedNotification => _lastDeletedNotification;

  NotificationsViewModel({required this.repository}) {
    _subscribeToNotifications();
  }

  void _subscribeToNotifications() {
    _state = ViewState.loading;
    notifyListeners();

    _subscription = repository.watchNotifications().listen(
      (notifications) {
        _allNotifications = notifications;
        _state = ViewState.success;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (err) {
        _state = ViewState.error;
        _errorMessage = err.toString();
        notifyListeners();
      },
    );
  }

  int get unreadCount =>
      _allNotifications.where((n) => !n.isRead).length;

  String get unreadCountBadgeText {
    final count = unreadCount;
    if (count <= 0) return '';
    if (count > 9) return '9+';
    return '$count';
  }

  void setFilter(String filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  List<AppNotification> get filteredNotifications {
    return _allNotifications.where((n) {
      if (_selectedFilter == 'unread' && n.isRead) return false;
      if (_selectedFilter == 'bookings' &&
          n.type != NotificationType.newBooking &&
          n.type != NotificationType.bookingCancelled) {
        return false;
      }
      if (_selectedFilter == 'orders' &&
          n.type != NotificationType.newPreOrder) {
        return false;
      }
      if (_selectedFilter == 'payments' &&
          n.type != NotificationType.paymentConfirmed &&
          n.type != NotificationType.refundUpdate) {
        return false;
      }
      if (_selectedFilter == 'queue' &&
          n.type != NotificationType.queueUpdate) {
        return false;
      }
      return true;
    }).toList();
  }

  // Grouped getters
  List<AppNotification> get todayNotifications {
    final now = DateTime.now();
    return filteredNotifications.where((n) {
      return n.createdAt.year == now.year &&
          n.createdAt.month == now.month &&
          n.createdAt.day == now.day;
    }).toList();
  }

  List<AppNotification> get yesterdayNotifications {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return filteredNotifications.where((n) {
      return n.createdAt.year == yesterday.year &&
          n.createdAt.month == yesterday.month &&
          n.createdAt.day == yesterday.day;
    }).toList();
  }

  List<AppNotification> get earlierNotifications {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final startOfYesterday =
        DateTime(yesterday.year, yesterday.month, yesterday.day);
    return filteredNotifications
        .where((n) => n.createdAt.isBefore(startOfYesterday))
        .toList();
  }

  Future<void> markRead(String id) async {
    await repository.markRead(id);
  }

  Future<void> markAllRead() async {
    await repository.markAllRead();
  }

  Future<void> deleteNotification(AppNotification notification) async {
    _lastDeletedNotification = notification;
    await repository.deleteNotification(notification.id);
  }

  Future<void> undoDelete() async {
    if (_lastDeletedNotification != null) {
      await repository.restoreNotification(_lastDeletedNotification!);
      _lastDeletedNotification = null;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
