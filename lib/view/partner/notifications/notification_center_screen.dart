import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/notification_models.dart';
import '../../../repository/notification_repository.dart';
import '../../../viewmodel/partner/notifications_view_model.dart';
import '../../../viewmodel/partner/orders_view_model.dart';
import '../../Authenciation/Partner/account_settings_screen.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';
import '../bookings/booking_detail_screen.dart';
import '../orders/order_detail_screen.dart';
import '../queue/queue_screen.dart';

class NotificationCenterScreen extends StatelessWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NotificationsViewModel>(
      create: (context) => NotificationsViewModel(
        repository: context.read<NotificationRepository>(),
      ),
      child: const _NotificationCenterContent(),
    );
  }
}

class _NotificationCenterContent extends StatelessWidget {
  const _NotificationCenterContent();

  void _handleTargetNavigation(
      BuildContext context, NotificationsViewModel vm, AppNotification n) {
    vm.markRead(n.id);

    if (n.targetType == 'booking' && n.targetId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookingDetailScreen(bookingId: n.targetId!),
        ),
      );
    } else if (n.targetType == 'order' && n.targetId != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OrderDetailScreen(orderId: n.targetId!),
        ),
      );
    } else if (n.targetType == 'queue') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const QueueScreen(),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(n.body),
          backgroundColor: AppColors.darkCard,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationsViewModel>();

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.textCharcoal,
                      size: 22,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Text(
                    'Notifications',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  TextButton(
                    onPressed: () => vm.markAllRead(),
                    child: Text(
                      'Mark all read',
                      style: AppTheme.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.burntOrange,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Filter Chips Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _filterChip(vm, 'all', 'All'),
                    _filterChip(vm, 'unread', 'Unread (${vm.unreadCount})'),
                    _filterChip(vm, 'bookings', 'Bookings'),
                    _filterChip(vm, 'orders', 'Orders'),
                    _filterChip(vm, 'payments', 'Payments'),
                    _filterChip(vm, 'queue', 'Queue'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Main Notification List grouped by Today, Yesterday, Earlier
            Expanded(
              child: _buildBody(context, vm),
            ),

            // Notification Preferences Footer Link
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AccountSettingsScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.settings_outlined,
                  size: 16,
                  color: AppColors.burntOrange,
                ),
                label: Text(
                  'Notification Preferences',
                  style: AppTheme.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.burntOrange,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(NotificationsViewModel vm, String value, String label) {
    final isSelected = vm.selectedFilter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => vm.setFilter(value),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.softCreamCard : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isSelected ? AppColors.primaryOrange : AppColors.inputBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color:
                  isSelected ? AppColors.burntOrange : AppColors.textCharcoal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, NotificationsViewModel vm) {
    if (vm.state == ViewState.loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
        ),
      );
    }

    if (vm.state == ViewState.error) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 44, color: AppColors.errorRed),
            const SizedBox(height: 8),
            Text('Failed to load notifications',
                style: AppTheme.dmSans(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Retry',
              onPressed: () => vm.setFilter(vm.selectedFilter),
            ),
          ],
        ),
      );
    }

    final today = vm.todayNotifications;
    final yesterday = vm.yesterdayNotifications;
    final earlier = vm.earlierNotifications;

    if (today.isEmpty && yesterday.isEmpty && earlier.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.notifications_off_outlined,
                size: 48, color: AppColors.mutedGray),
            const SizedBox(height: 12),
            Text(
              'No notifications found',
              style: AppTheme.dmSans(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      children: [
        if (today.isNotEmpty) ...[
          _sectionHeader('Today'),
          ...today.map((n) => _notificationItem(context, vm, n)),
        ],
        if (yesterday.isNotEmpty) ...[
          _sectionHeader('Yesterday'),
          ...yesterday.map((n) => _notificationItem(context, vm, n)),
        ],
        if (earlier.isNotEmpty) ...[
          _sectionHeader('Earlier'),
          ...earlier.map((n) => _notificationItem(context, vm, n)),
        ],
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        title,
        style: AppTheme.dmSans(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.burntOrange,
        ),
      ),
    );
  }

  Widget _notificationItem(
      BuildContext context, NotificationsViewModel vm, AppNotification n) {
    return Dismissible(
      key: Key(n.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.errorRed,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) {
        vm.deleteNotification(n);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Notification deleted.'),
            backgroundColor: AppColors.darkCard,
            action: SnackBarAction(
              label: 'Undo',
              textColor: AppColors.primaryOrange,
              onPressed: () => vm.undoDelete(),
            ),
          ),
        );
      },
      child: GestureDetector(
        onTap: () => _handleTargetNavigation(context, vm, n),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: n.isRead ? AppColors.white : AppColors.softCreamCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: n.isRead ? AppColors.inputBorder : AppColors.primaryOrange,
              width: n.isRead ? 1 : 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Type Icon Circle
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: n.type.tint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  n.type.icon,
                  color: n.type.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // Title & Body
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight:
                                  n.isRead ? FontWeight.w600 : FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ),
                        if (!n.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.primaryOrange,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      n.body,
                      style: AppTheme.dmSans(
                        fontSize: 12,
                        color: AppColors.mutedGray,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getRelativeTime(n.createdAt),
                      style: AppTheme.dmSans(
                        fontSize: 11,
                        color: AppColors.burntOrange,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRelativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return formatDate(time);
  }
}
