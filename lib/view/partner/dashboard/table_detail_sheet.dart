import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../model/partner/table_overview.dart';
import '../../../viewmodel/partner/partner_shell_view_model.dart';
import 'table_card.dart';

class TableDetailSheet extends StatefulWidget {
  final TableOverview overview;

  const TableDetailSheet({
    super.key,
    required this.overview,
  });

  @override
  State<TableDetailSheet> createState() => _TableDetailSheetState();
}

class _TableDetailSheetState extends State<TableDetailSheet> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatWaitingMinutes(DateTime joinedAt) {
    final diff = DateTime.now().difference(joinedAt).inMinutes;
    final mins = diff < 0 ? 0 : diff;
    return 'waiting $mins min';
  }

  @override
  Widget build(BuildContext context) {
    final overview = widget.overview;
    final table = overview.table;
    final isReserved = overview.isReserved;
    final nextRes = overview.nextReservation;
    final laterResList =
        overview.reservations.length > 1 ? overview.reservations.sublist(1) : [];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle Bar
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Header Row: Table Number & Seats + Status Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Table ${table.number}',
                    style: AppTheme.dmSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  Text(
                    '${table.seats} Seats Capacity',
                    style: AppTheme.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.mutedGray,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color:
                      isReserved ? AppColors.moodPeach : AppColors.moodSage,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isReserved ? 'Reserved' : 'Free',
                  style: AppTheme.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isReserved
                        ? AppColors.burntOrange
                        : AppColors.greenText,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Flexible Scrollable Body
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- RESERVATION SECTION ---
                  if (isReserved && nextRes != null) ...[
                    Text(
                      'Current Reservation',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(18),
                        border:
                            Border.all(color: AppColors.inputBorder, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                nextRes.customerName,
                                style: AppTheme.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              Text(
                                formatTime(nextRes.time),
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${nextRes.guests} Guests',
                            style: AppTheme.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.mutedGray,
                            ),
                          ),
                          if (nextRes.hasPreOrder) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.moodPeach,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.restaurant_menu_rounded,
                                        size: 16,
                                        color: AppColors.burntOrange,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Pre-order placed',
                                        style: AppTheme.dmSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.burntOrange,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Pre-order details are shown in the Orders tab',
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                        context
                                            .read<PartnerShellViewModel>()
                                            .selectTab(1);
                                      },
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: AppColors.white,
                                        foregroundColor: AppColors.textCharcoal,
                                        side: const BorderSide(
                                            color: AppColors.burntOrange,
                                            width: 1),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                      child: Text(
                                        'Open Orders',
                                        style: AppTheme.dmSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.burntOrange,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // --- LATER TODAY RESERVATIONS SECTION ---
                  if (laterResList.isNotEmpty) ...[
                    Text(
                      'Later Today (${laterResList.length})',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...laterResList.map((res) {
                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppColors.inputBorder, width: 1),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  res.customerName,
                                  style: AppTheme.dmSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                                Text(
                                  '${res.guests} Guests',
                                  style: AppTheme.dmSans(
                                    fontSize: 12,
                                    color: AppColors.mutedGray,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              formatTime(res.time),
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                  ],

                  // --- QUEUE SECTION ---
                  if (overview.queueCount > 0) ...[
                    Text(
                      'Queue (${overview.queueCount} waiting)',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...overview.queue.asMap().entries.map((entry) {
                      final index = entry.key + 1;
                      final item = entry.value;

                      return Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppColors.inputBorder, width: 1),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: AppColors.amberBg,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$index',
                                  style: AppTheme.dmSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.burntOrange,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.customerName,
                                    style: AppTheme.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  Text(
                                    'Party of ${item.partySize}',
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      color: AppColors.mutedGray,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _formatWaitingMinutes(item.joinedAt),
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.burntOrange,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
