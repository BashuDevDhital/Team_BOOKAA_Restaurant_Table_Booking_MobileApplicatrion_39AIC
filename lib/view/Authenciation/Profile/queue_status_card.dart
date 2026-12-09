import 'package:flutter/material.dart';
import '../Widgets/app_theme.dart';
import 'queue_service.dart';

class QueueStatusCard extends StatelessWidget {
  const QueueStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<QueueEntry?>(
      valueListenable: QueueService.instance.current,
      builder: (context, entry, child) {
        if (entry == null) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 28),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.inputBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColors.textCharcoal.withValues(alpha: 0.04),
                blurRadius: 12,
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
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.softCreamCard,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.format_list_numbered_rounded,
                          color: AppColors.burntOrange,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Live Queue Status',
                        style: AppTheme.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: entry.status == QueueStatus.waiting
                          ? AppColors.softCreamCard
                          : AppColors.moodSage,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      entry.status == QueueStatus.waiting ? 'Waiting' : 'Table Ready',
                      style: AppTheme.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: entry.status == QueueStatus.waiting
                            ? AppColors.burntOrange
                            : AppColors.availabilityGreen,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                entry.restaurantName,
                style: AppTheme.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),
              Text(
                entry.location,
                style: AppTheme.inter(
                  fontSize: 13,
                  color: AppColors.mutedGray,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'POSITION IN QUEUE',
                        style: AppTheme.inter(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.mutedGray),
                      ),
                      Text(
                        '#${entry.position}',
                        style: AppTheme.dmSans(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.burntOrange,
                        ),
                      ),
                    ],
                  ),
                  OutlinedButton(
                    onPressed: () => QueueService.instance.leaveQueue(),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFFCDD2)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      'Leave Queue',
                      style: AppTheme.inter(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFFD32F2F)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
