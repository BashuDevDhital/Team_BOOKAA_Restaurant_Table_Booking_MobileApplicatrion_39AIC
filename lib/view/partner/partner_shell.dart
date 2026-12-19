import 'package:flutter/material.dart';
import '../../app_theme.dart';
import 'dashboard/dashboard_screen.dart';
import 'orders/orders_screen.dart';
import 'profile/profile_screen.dart';

class PartnerShell extends StatefulWidget {
  const PartnerShell({super.key});

  @override
  State<PartnerShell> createState() => _PartnerShellState();
}

class _PartnerShellState extends State<PartnerShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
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
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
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
