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
  final void Function(TableOverview overview)? onRemovePressed;

  const TableCard({
    super.key,
    required this.overview,
    this.onTap,
    this.onRemovePressed,
  });

  @override
  Widget build(BuildContext context) {
    final isReserved = overview.isReserved;
    final accentColor =
        isReserved ? AppColors.burntOrange : AppColors.greenText;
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
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.inputBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.textCharcoal.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 5,
                color: accentColor,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14.0, vertical: 12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Table ${overview.table.number}',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${overview.table.seats} seats',
                            style: AppTheme.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.mutedGray,
                            ),
                          ),
                          const Spacer(),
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
                          PopupMenuButton<String>(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.more_vert_rounded,
                              size: 20,
                              color: AppColors.mutedGray,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (value) {
                              if (value == 'remove' &&
                                  onRemovePressed != null) {
                                onRemovePressed!(overview);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem<String>(
                                value: 'remove',
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 18,
                                      color: AppColors.errorRed,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Remove table',
                                      style: AppTheme.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.errorRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (isReserved && nextRes != null) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    nextRes.customerName,
                                    style: AppTheme.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  Text(
                                    '${nextRes.guests} guests - ${formatTime(nextRes.time)}',
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.mutedGray,
                                    ),
                                  ),
                                  if (nextRes.hasPreOrder)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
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
                                  if (overview.laterReservationsCount > 0)
                                    Text(
                                      '+${overview.laterReservationsCount} later today',
                                      style: AppTheme.dmSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.mutedGray,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
                      if (overview.queueCount > 0) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.amberBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.person_rounded,
                                size: 14,
                                color: AppColors.burntOrange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Queue: ${overview.queueCount} waiting',
                                style: AppTheme.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
