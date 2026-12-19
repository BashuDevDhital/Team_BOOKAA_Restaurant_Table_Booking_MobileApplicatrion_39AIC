import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app_theme.dart';
import '../../viewmodel/partner/partner_shell_view_model.dart';
import 'dashboard/dashboard_screen.dart';
import 'orders/orders_screen.dart';
import 'profile/profile_screen.dart';

class PartnerShell extends StatelessWidget {
  const PartnerShell({super.key});

  static const List<Widget> _screens = [
    DashboardScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final shellVm = context.watch<PartnerShellViewModel>();
    final currentIndex = shellVm.selectedIndex;

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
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
          currentIndex: currentIndex,
          onTap: (index) {
            context.read<PartnerShellViewModel>().selectTab(index);
          },
          backgroundColor: AppColors.white,
          elevation: 0,
          selectedItemColor: AppColors.primaryOrange,
          unselectedItemColor: AppColors.mutedGray,
          selectedLabelStyle: AppTheme.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryOrange,
          ),
          unselectedLabelStyle: AppTheme.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.mutedGray,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
