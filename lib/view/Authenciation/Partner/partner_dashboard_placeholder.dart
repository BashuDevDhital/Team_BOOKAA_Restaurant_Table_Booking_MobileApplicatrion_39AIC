import 'package:flutter/material.dart';
import '../Dashboard/auth_screens.dart';
import '../Widgets/app_theme.dart';
import '../Widgets/partner_widgets.dart';
import 'partner_models.dart';

class PartnerDashboardPlaceholder extends StatelessWidget {
  const PartnerDashboardPlaceholder({super.key});

  void _handleLogout(BuildContext context) {
    PartnerSession.instance.resetSession();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = PartnerSession.instance.currentAccount;
    final app = PartnerSession.instance.currentApplication;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PartnerPillHeader(),
              const SizedBox(height: 16),

              Text(
                'Partner Dashboard',
                style: AppTheme.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                'Welcome, ${account?.fullName ?? app.name.ifEmpty('Partner')}!',
                style: AppTheme.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.burntOrange,
                ),
              ),

              const SizedBox(height: 32),

              // Placeholder Card
              PartnerCardContainer(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.softCreamCard,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.dashboard_customize_rounded,
                        size: 32,
                        color: AppColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Partner dashboard coming soon',
                      style: AppTheme.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You will be able to manage live table reservations, view incoming guest bookings, update your operating menu, and manage restaurant orders here.',
                      style: AppTheme.inter(
                        fontSize: 13,
                        color: AppColors.mutedGray,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Log out Button
              SecondaryButton(
                label: 'Log out',
                onPressed: () => _handleLogout(context),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String ifEmpty(String fallback) {
    return isEmpty ? fallback : this;
  }
}
