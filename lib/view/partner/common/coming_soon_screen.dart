import 'package:flutter/material.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';

class ComingSoonScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.construction_rounded,
  });

  @override
  Widget build(BuildContext context) {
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
                    title,
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const PartnerPillHeader(),
                ],
              ),
            ),

            // Content Body
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: AppColors.softCreamCard,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          icon,
                          size: 40,
                          color: AppColors.primaryOrange,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        title,
                        style: AppTheme.dmSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: AppTheme.dmSans(
                          fontSize: 14,
                          color: AppColors.mutedGray,
                          height: 1.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      SecondaryButton(
                        label: 'Back',
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
