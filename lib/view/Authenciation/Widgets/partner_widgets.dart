import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Small "Restaurant Partner" pill badge shown near the top of every partner screen.
class PartnerPillHeader extends StatelessWidget {
  const PartnerPillHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.softCreamCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.storefront_rounded,
            size: 14,
            color: AppColors.burntOrange,
          ),
          const SizedBox(width: 6),
          Text(
            'Restaurant Partner',
            style: AppTheme.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.burntOrange,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Step Progress Header for Partner Onboarding (Steps 1, 2, 3).
class PartnerStepHeader extends StatelessWidget {
  final int currentStep; // 1, 2, or 3
  final String title;

  const PartnerStepHeader({
    super.key,
    required this.currentStep,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PartnerPillHeader(),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTheme.inter(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.textCharcoal,
              ),
            ),
            Text(
              'Step $currentStep of 3',
              style: AppTheme.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.burntOrange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Segmented Progress Bar (3 segments)
        Row(
          children: List.generate(3, (index) {
            final isCompletedOrCurrent = index < currentStep;
            return Expanded(
              child: Container(
                height: 5,
                margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                decoration: BoxDecoration(
                  color: isCompletedOrCurrent
                      ? AppColors.primaryOrange
                      : AppColors.inputBorder,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Card Container with soft styling for onboarding form sections.
class PartnerCardContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const PartnerCardContainer({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.inputBorder, width: 1),
      ),
      child: child,
    );
  }
}
