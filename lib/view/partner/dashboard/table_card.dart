import 'package:flutter/material.dart';
import '../../../app_theme.dart';
import '../../../model/partner/table_overview.dart';
import 'table_detail_sheet.dart';

String formatTime(DateTime dt) {
  final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
  final minute = dt.minute.toString().padLeft(2, '0');
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}

class TableCard extends StatelessWidget {
  final TableOverview overview;
  final VoidCallback? onTap;

  const TableCard({
    super.key,
    required this.overview,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isReserved = overview.isReserved;
    final accentColor = isReserved ? AppColors.burntOrange : AppColors.greenText;
    final nextRes = overview.nextReservation;

    return GestureDetector(
      onTap: onTap ??
          () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => TableDetailSheet(overview: overview),
            );
          },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.inputBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.textCharcoal.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Accent Bar
              Container(
                height: 4,
                width: double.infinity,
                color: accentColor,
              ),

              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header Row: Table number & seats + Status Pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Table ${overview.table.number}',
                                style: AppTheme.dmSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              Text(
                                '${overview.table.seats} seats',
                                style: AppTheme.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.mutedGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Status Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isReserved
                                ? AppColors.moodPeach
                                : AppColors.moodSage,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isReserved ? 'Reserved' : 'Free',
                            style: AppTheme.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isReserved
                                  ? AppColors.burntOrange
                                  : AppColors.greenText,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Body Content
                    if (isReserved && nextRes != null) ...[
                      Text(
                        nextRes.customerName,
                        style: AppTheme.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textCharcoal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${nextRes.guests} guests - ${formatTime(nextRes.time)}',
                        style: AppTheme.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.mutedGray,
                        ),
                      ),
                      if (nextRes.hasPreOrder) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.moodPeach,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Pre-order placed',
                            style: AppTheme.dmSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                        ),
                      ],
                      if (overview.laterReservationsCount > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          '+${overview.laterReservationsCount} later today',
                          style: AppTheme.dmSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ] else ...[
                      Text(
                        'Available now',
                        style: AppTheme.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.greenText,
                        ),
                      ),
                    ],

                    // Queue Indicator Row if queue exists
                    if (overview.queueCount > 0) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.amberBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.person_rounded,
                              size: 14,
                              color: AppColors.burntOrange,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Queue: ${overview.queueCount} waiting',
                                style: AppTheme.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.burntOrange,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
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
