import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../Widgets/app_theme.dart';
import '../Widgets/partner_widgets.dart';
import 'account_settings_screen.dart';
import 'opening_hours_screen.dart';
import 'partner_auth_screens.dart';
import 'partner_dashboard_screen.dart';
import 'partner_models.dart';
import 'restaurant_profile_screen.dart';
import 'tables/tables_screen.dart';
import '../../partner/bookings/bookings_screen.dart';
import '../../partner/common/coming_soon_screen.dart';
import '../../partner/orders/orders_screen.dart';
import '../../../viewmodel/partner/partner_profile_view_model.dart';

class PartnerShell extends StatefulWidget {
  const PartnerShell({super.key});

  @override
  State<PartnerShell> createState() => _PartnerShellState();
}

class _PartnerShellState extends State<PartnerShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            const PartnerDashboardScreen(),
            const BookingsScreen(),
            const TablesScreen(),
            const OrdersScreen(),
            _buildMoreTab(context),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(
            top: BorderSide(
              color: AppColors.inputBorder,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: AppColors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primaryOrange,
          unselectedItemColor: AppColors.mutedGray,
          selectedLabelStyle: AppTheme.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: AppTheme.dmSans(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today_rounded),
              label: 'Bookings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.table_restaurant_outlined),
              activeIcon: Icon(Icons.table_restaurant_rounded),
              label: 'Tables',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long_rounded),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_rounded),
              activeIcon: Icon(Icons.menu_open_rounded),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }

  /// Placeholder tab builder for modules built in later sprints.
  Widget _buildPlaceholderTab({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.softCreamCard,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 36,
                color: AppColors.primaryOrange,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: AppTheme.dmSans(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: AppTheme.dmSans(
                fontSize: 14,
                color: AppColors.mutedGray,
                height: 1.35,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.softCreamCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Text(
                'Module Coming Soon',
                style: AppTheme.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.burntOrange,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the 'More' management tab listing profile, hours, settings, and upcoming modules.
  Widget _buildMoreTab(BuildContext context) {
    final account = PartnerSession.instance.currentAccount;
    final app = PartnerSession.instance.currentApplication;
    final profileVm = context.watch<PartnerProfileViewModel>();
    final photoPath = profileVm.partnerPhotoPath;
    final partnerName = account?.fullName ?? 'Bishal Nepal';

    String getInitials(String name) {
      final parts = name.trim().split(' ');
      if (parts.isEmpty || parts[0].isEmpty) return 'BN';
      if (parts.length == 1) {
        return parts[0].length >= 2
            ? parts[0].substring(0, 2).toUpperCase()
            : parts[0].toUpperCase();
      }
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PartnerPillHeader(),
          const SizedBox(height: 16),

          // Restaurant & Account Summary Header Card
          PartnerCardContainer(
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.darkCard,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: photoPath != null && File(photoPath).existsSync()
                      ? Image.file(
                          File(photoPath),
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Text(
                            getInitials(partnerName),
                            style: AppTheme.dmSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                        )
                      : Text(
                          getInitials(partnerName),
                          style: AppTheme.dmSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.name.isNotEmpty ? app.name : 'Cloud Cafe',
                        style: AppTheme.dmSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        partnerName,
                        style: AppTheme.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.burntOrange,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: app.status.bgColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          app.status.label,
                          style: AppTheme.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: app.status.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section 1: Restaurant
          Text(
            'Restaurant',
            style: AppTheme.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 12),

          PartnerCardContainer(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _MoreOptionRow(
                  icon: Icons.storefront_rounded,
                  title: 'Restaurant profile',
                  subtitle: 'View and edit photos, details, & contact info',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const RestaurantProfileScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.inputBorder),
                _MoreOptionRow(
                  icon: Icons.access_time_rounded,
                  title: 'Opening hours and closures',
                  subtitle: 'Weekly schedule, holidays, and temporary closures',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OpeningHoursScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.inputBorder),
                _MoreOptionRow(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  subtitle: 'Live order alerts and guest booking changes',
                  badgeCount: 3,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ComingSoonScreen(
                          title: 'Notifications',
                          description:
                              'Stay updated with live order alerts and guest booking changes.',
                          icon: Icons.notifications_none_rounded,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.inputBorder),
                _MoreOptionRow(
                  icon: Icons.settings_rounded,
                  title: 'Account settings',
                  subtitle: 'Password, notifications, and security',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AccountSettingsScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.inputBorder),
                _MoreOptionRow(
                  icon: Icons.help_outline_rounded,
                  title: 'Help and support',
                  subtitle: 'Contact partner support & FAQ',
                  onTap: () async {
                    final Uri mailUri = Uri(
                      scheme: 'mailto',
                      path: 'support@bookaa.com.np',
                      query: 'subject=Partner App Inquiry',
                    );
                    if (await canLaunchUrl(mailUri)) {
                      await launchUrl(mailUri);
                    } else {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Support Email: support@bookaa.com.np'),
                            backgroundColor: AppColors.darkCard,
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section 2: Operations
          Text(
            'Operations',
            style: AppTheme.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 12),

          PartnerCardContainer(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _MoreOptionRow(
                  icon: Icons.restaurant_menu_rounded,
                  title: 'Menu management',
                  subtitle: 'Food categories, pricing, and availability',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ComingSoonScreen(
                          title: 'Menu Management',
                          description:
                              'Create food categories, update prices, and mark items sold out.',
                          icon: Icons.restaurant_menu_rounded,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.inputBorder),
                _MoreOptionRow(
                  icon: Icons.people_outline_rounded,
                  title: 'Queue & Walk-ins',
                  subtitle: 'Live digital waiting list & wait-times',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ComingSoonScreen(
                          title: 'Queue & Walk-ins',
                          description:
                              'Manage live digital waiting lists and guest walk-in entry.',
                          icon: Icons.people_outline_rounded,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, color: AppColors.inputBorder),
                _MoreOptionRow(
                  icon: Icons.star_outline_rounded,
                  title: 'Reviews & Promotions',
                  subtitle: 'Guest reviews and special discount campaigns',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ComingSoonScreen(
                          title: 'Reviews & Promotions',
                          description:
                              'Engage with customer reviews and launch discount offers.',
                          icon: Icons.star_outline_rounded,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section 3: Coming Soon
          Text(
            'Coming Soon',
            style: AppTheme.dmSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 12),

          PartnerCardContainer(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                _MoreOptionRow(
                  icon: Icons.policy_outlined,
                  title: 'Deposit & Policies',
                  subtitle: 'Deposit rules, hold limits, and cancellation deadlines',
                  isSoon: true,
                  onTap: () =>
                      _showSoonSnackBar(context, 'Deposit and policies settings'),
                ),
                const Divider(height: 1, color: AppColors.inputBorder),
                _MoreOptionRow(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'Earnings & Payouts',
                  subtitle: 'Bank settlement history and revenue statements',
                  isSoon: true,
                  onTap: () =>
                      _showSoonSnackBar(context, 'Earnings and bank settlement'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Red Log out row
          PartnerCardContainer(
            padding: EdgeInsets.zero,
            child: ListTile(
              onTap: () => _confirmLogout(context),
              leading: const Icon(
                Icons.logout_rounded,
                color: AppColors.errorRed,
                size: 22,
              ),
              title: Text(
                'Log out',
                style: AppTheme.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.errorRed,
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.errorRed,
                size: 20,
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _showSoonSnackBar(BuildContext context, String moduleName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$moduleName coming soon!'),
        backgroundColor: AppColors.darkCard,
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Log out from Partner App?',
          style: AppTheme.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        content: Text(
          'Are you sure you want to end your current partner session?',
          style: AppTheme.dmSans(
            fontSize: 14,
            color: AppColors.mutedGray,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedGray,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              PartnerSession.instance.resetSession();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const PartnerLoginScreen(),
                ),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Log out',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoreOptionRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSoon;
  final int? badgeCount;
  final VoidCallback onTap;

  const _MoreOptionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isSoon = false,
    this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.softCreamCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: AppColors.burntOrange,
          size: 20,
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTheme.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (badgeCount != null && badgeCount! > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primaryOrange,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$badgeCount',
                style: AppTheme.dmSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),
            ),
          ],
          if (isSoon) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.softCreamCard,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Text(
                'Soon',
                style: AppTheme.dmSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.burntOrange,
                ),
              ),
            ),
          ],
        ],
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.dmSans(
          fontSize: 12,
          color: AppColors.mutedGray,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.mutedGray,
        size: 20,
      ),
    );
  }
}
