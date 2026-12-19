import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final account = context.watch<PartnerAuthViewModel>().currentAccount;
    final restaurantName = account?.name ?? 'Restaurant';

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              Text(
                'Profile',
                style: AppTheme.inter(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                restaurantName,
                style: AppTheme.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.burntOrange,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.inputBorder, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Restaurant Profile: $restaurantName',
                      style: AppTheme.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    if (account != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Address: ${account.address}',
                        style: AppTheme.inter(
                          fontSize: 14,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Contact: ${account.contact}',
                        style: AppTheme.inter(
                          fontSize: 14,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hours: ${account.opensAt.format(context)} - ${account.closesAt.format(context)}',
                        style: AppTheme.inter(
                          fontSize: 14,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
