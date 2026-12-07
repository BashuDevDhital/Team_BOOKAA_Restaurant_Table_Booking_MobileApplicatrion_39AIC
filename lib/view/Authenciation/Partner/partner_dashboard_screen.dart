import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/booking_models.dart';
import '../../../model/partner/order_models.dart';
import '../../../repository/booking_repository.dart';
import '../../../repository/order_repository.dart';
import '../../partner/notifications/notification_center_screen.dart';
import '../../partner/queue/block_tables_screen.dart';
import '../../partner/queue/queue_screen.dart';
import '../../partner/queue/walk_in_screen.dart';
import '../../../viewmodel/partner/notifications_view_model.dart';
import '../Widgets/app_theme.dart';
import '../Widgets/partner_widgets.dart';
import 'partner_models.dart';
import 'partner_onboarding_screens.dart';
import 'tables/table_models.dart';

class PartnerDashboardScreen extends StatefulWidget {
  const PartnerDashboardScreen({super.key});

  @override
  State<PartnerDashboardScreen> createState() => _PartnerDashboardScreenState();
}

class _PartnerDashboardScreenState extends State<PartnerDashboardScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate initial 600ms skeleton/loading state
    Timer(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isLoading = true;
    });
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = PartnerSession.instance.currentApplication;
    final summary = PartnerSession.instance.summary;
    final activities = PartnerSession.instance.recentActivities;
    final statusText = PartnerSession.instance.getOperatingStatusText();

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primaryOrange,
          backgroundColor: AppColors.white,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PartnerPillHeader(),
                          const SizedBox(height: 8),
                          Text(
                            app.name.isNotEmpty ? app.name : 'Cloud Cafe',
                            style: AppTheme.dmSans(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 6),
                          // Status Chip
                          _StatusChip(statusText: statusText),
                        ],
                      ),
                    ),

                    // Notification Bell with unread badge counter
                    Consumer<NotificationsViewModel>(
                      builder: (context, notifVm, child) {
                        final unreadText = notifVm.unreadCountBadgeText;

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const NotificationCenterScreen(),
                              ),
                            );
                          },
                          child: Stack(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: AppColors.inputBorder),
                                ),
                                child: const Icon(
                                  Icons.notifications_outlined,
                                  color: AppColors.textCharcoal,
                                  size: 22,
                                ),
                              ),
                              if (unreadText.isNotEmpty)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryOrange,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      unreadText,
                                      style: AppTheme.dmSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Unapproved Banner (If application is pending, rejected or needs info)
                if (app.status != ApplicationStatus.approved) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: app.status.bgColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: app.status.color, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: app.status.color,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Application Status: ${app.status.label}',
                              style: AppTheme.dmSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: app.status.color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your restaurant details are currently under verification. Complete onboarding or check review notes.',
                          style: AppTheme.dmSans(
                            fontSize: 13,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ApplicationStatusScreen(
                                  status: app.status,
                                ),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: app.status.color),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'View status details',
                            style: AppTheme.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: app.status.color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Shimmer/Skeleton loading indicator
                if (_isLoading) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryOrange,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  // Summary Grid (2 Columns, Wrap/GridView childAspectRatio safe)
                  StreamBuilder<List<Booking>>(
                    stream: context.read<BookingRepository>().watchBookings(),
                    builder: (context, snapshot) {
                      final bookings = snapshot.data ?? [];
                      final todayCount =
                          bookings.where((b) => b.isToday).length;
                      final upcomingCount =
                          bookings.where((b) => b.isUpcoming).length;
                      final activeCount = bookings
                          .where((b) =>
                              b.status == BookingStatus.confirmed ||
                              b.status == BookingStatus.arrived)
                          .length;

                      return GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.35,
                        children: [
                          _StatCard(
                            title: "Today's bookings",
                            value: '$todayCount',
                            icon: Icons.event_available_rounded,
                            iconBgColor: AppColors.softCreamCard,
                            iconColor: AppColors.burntOrange,
                          ),
                          _StatCard(
                            title: 'Upcoming bookings',
                            value: '$upcomingCount',
                            icon: Icons.calendar_month_rounded,
                            iconBgColor: const Color(0xFFE3EFFC),
                            iconColor: const Color(0xFF1E6091),
                          ),
                          _StatCard(
                            title: 'Active reservations',
                            value: '$activeCount',
                            icon: Icons.chair_rounded,
                            iconBgColor: const Color(0xFFE4EFE4),
                            iconColor: AppColors.availabilityGreen,
                          ),
                          _StatCard(
                            title: 'Tables available',
                            value:
                                '${TableRepository.instance.availableCount} / ${TableRepository.instance.totalCount}',
                            icon: Icons.table_bar_rounded,
                            iconBgColor: AppColors.softCreamCard,
                            iconColor: AppColors.burntOrange,
                          ),
                          StreamBuilder<List<Order>>(
                            stream:
                                context.read<OrderRepository>().watchOrders(),
                            builder: (context, snapshot) {
                              final newCount = snapshot.data
                                      ?.where((o) =>
                                          o.status == OrderStatus.newOrder)
                                      .length ??
                                  summary.newOrders;
                              return _StatCard(
                                title: 'New orders',
                                value: '$newCount',
                                icon: Icons.pending_actions_rounded,
                                iconBgColor: AppColors.amberBg,
                                iconColor: AppColors.amberText,
                              );
                            },
                          ),
                          _StatCard(
                            title: 'Revenue today',
                            value: formatPrice(summary.revenueToday),
                            icon: Icons.payments_rounded,
                            iconBgColor: const Color(0xFFE4EFE4),
                            iconColor: AppColors.availabilityGreen,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Wide Dark Occupancy Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.darkCard,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Table occupancy',
                              style: AppTheme.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.white,
                              ),
                            ),
                            Text(
                              '${TableRepository.instance.occupiedCount} of ${TableRepository.instance.totalCount} occupied',
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF9E988E),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Progress Bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: TableRepository.instance.occupiedCount /
                                TableRepository.instance.totalCount,
                            minHeight: 10,
                            backgroundColor: const Color(0xFF423E3A),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primaryOrange,
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Legend Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _LegendDot(
                              color: AppColors.availabilityGreen,
                              label:
                                  'Available (${TableRepository.instance.availableCount})',
                            ),
                            _LegendDot(
                              color: AppColors.primaryOrange,
                              label:
                                  'Reserved (${TableRepository.instance.reservedCount})',
                            ),
                            _LegendDot(
                              color: AppColors.mutedGray,
                              label:
                                  'Occupied (${TableRepository.instance.occupiedCount})',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Quick Actions Section
                  Text(
                    'Quick actions',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),

                  const SizedBox(height: 12),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _QuickActionButton(
                          icon: Icons.person_add_alt_1_rounded,
                          label: 'Add walk-in',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const WalkInScreen(),
                              ),
                            );
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.block_rounded,
                          label: 'Block a table',
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const BlockTablesScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.do_not_disturb_on_rounded,
                          label: 'Close temporarily',
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const BlockTablesScreen(),
                              ),
                            );
                            setState(() {});
                          },
                        ),
                        _QuickActionButton(
                          icon: Icons.queue_rounded,
                          label: 'View queue',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QueueScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Recent Activity Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent activity',
                        style: AppTheme.dmSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Full activity log coming soon!'),
                              backgroundColor: AppColors.darkCard,
                            ),
                          );
                        },
                        child: Text(
                          'See all',
                          style: AppTheme.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.burntOrange,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Recent Activity List
                  PartnerCardContainer(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: List.generate(activities.length, (index) {
                        final item = activities[index];
                        return Column(
                          children: [
                            ListTile(
                              dense: true,
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: item.iconColor.withValues(alpha: 0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  item.icon,
                                  color: item.iconColor,
                                  size: 18,
                                ),
                              ),
                              title: Text(
                                item.message,
                                style: AppTheme.dmSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              subtitle: Text(
                                item.relativeTime,
                                style: AppTheme.dmSans(
                                  fontSize: 11,
                                  color: AppColors.mutedGray,
                                ),
                              ),
                            ),
                            if (index < activities.length - 1)
                              const Divider(
                                height: 1,
                                color: AppColors.inputBorder,
                              ),
                          ],
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String statusText;

  const _StatusChip({required this.statusText});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;

    if (statusText == 'Open now') {
      bg = const Color(0xFFE4EFE4);
      fg = AppColors.availabilityGreen;
    } else if (statusText.contains('temporary')) {
      bg = AppColors.amberBg;
      fg = AppColors.amberText;
    } else {
      bg = const Color(0xFFEDEDF0);
      fg = AppColors.mutedGray;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            statusText,
            style: AppTheme.dmSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.inputBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 20,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: AppTheme.dmSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textCharcoal,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: AppTheme.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedGray,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTheme.dmSans(
            fontSize: 11,
            color: const Color(0xFF9E988E),
          ),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.inputBorder, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: AppColors.burntOrange,
                size: 24,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: 76,
              child: Text(
                label,
                style: AppTheme.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textCharcoal,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
