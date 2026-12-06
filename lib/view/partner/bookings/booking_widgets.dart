import 'dart:async';
import 'package:flutter/material.dart';
import '../../../model/partner/booking_models.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';

/// Booking Status Chip Badge.
class BookingStatusChip extends StatelessWidget {
  final BookingStatus status;

  const BookingStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.tint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.label,
        style: AppTheme.dmSans(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: status.color,
        ),
      ),
    );
  }
}

/// Payment Status Chip Badge.
class BookingPaymentChip extends StatelessWidget {
  final PaymentStatus paymentStatus;

  const BookingPaymentChip({super.key, required this.paymentStatus});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: paymentStatus.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: paymentStatus.color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            paymentStatus == PaymentStatus.successful
                ? Icons.check_circle_rounded
                : paymentStatus == PaymentStatus.pending
                    ? Icons.timer_outlined
                    : Icons.payment_rounded,
            size: 12,
            color: paymentStatus.color,
          ),
          const SizedBox(width: 4),
          Text(
            paymentStatus.label,
            style: AppTheme.dmSans(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: paymentStatus.color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Primary Booking Card (Radius 20, colored left accent bar).
class BookingCard extends StatefulWidget {
  final Booking booking;
  final VoidCallback onTap;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  @override
  State<BookingCard> createState() => _BookingCardState();
}

class _BookingCardState extends State<BookingCard> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    if (widget.booking.status == BookingStatus.awaitingPayment &&
        widget.booking.holdExpiresAt != null) {
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String _getHoldCountdownText() {
    final exp = widget.booking.holdExpiresAt;
    if (exp == null) return 'Hold active';
    final diff = exp.difference(DateTime.now());
    if (diff.isNegative) return 'Hold expired';
    final m = diff.inMinutes.toString().padLeft(2, '0');
    final s = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return 'Hold ends in $m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;

    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        children: [
          PartnerCardContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Big Arrival Time & Date, Status Chip
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          b.arrivalTimeStr,
                          style: AppTheme.dmSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        Text(
                          formatDate(b.date),
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.burntOrange,
                          ),
                        ),
                      ],
                    ),
                    BookingStatusChip(status: b.status),
                  ],
                ),

                const SizedBox(height: 12),

                // Customer & Table Row
                Text(
                  b.customerName,
                  style: AppTheme.dmSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textCharcoal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${b.guests} guests  •  ${b.tableName} (${b.sectionName})  •  ${b.id}',
                  style: AppTheme.dmSans(
                    fontSize: 13,
                    color: AppColors.mutedGray,
                  ),
                ),

                const SizedBox(height: 12),

                // Payment Chip & Pre-order Badge Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BookingPaymentChip(paymentStatus: b.paymentStatus),
                    if (b.hasPreOrder)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.softCreamCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.inputBorder),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.restaurant_menu_rounded,
                              size: 12,
                              color: AppColors.burntOrange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Pre-order',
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
                ),

                // Awaiting Payment Live Countdown Banner
                if (b.status == BookingStatus.awaitingPayment) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.amberBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.amberText),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.timer_outlined,
                          size: 14,
                          color: AppColors.amberText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _getHoldCountdownText(),
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.amberText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Colored Left Accent Bar
          Positioned(
            top: 16,
            left: 0,
            bottom: 16,
            child: Container(
              width: 5,
              decoration: BoxDecoration(
                color: b.status.color,
                borderRadius:
                    const BorderRadius.horizontal(right: Radius.circular(3)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Cancellation Reason & Policy Outcome Bottom Sheet.
class CancelSheet extends StatefulWidget {
  final String title;
  final String refundEstimateText;
  final Function(String reason) onConfirm;

  const CancelSheet({
    super.key,
    required this.title,
    required this.refundEstimateText,
    required this.onConfirm,
  });

  @override
  State<CancelSheet> createState() => _CancelSheetState();
}

class _CancelSheetState extends State<CancelSheet> {
  String _selectedReason = 'Customer requested';
  final _noteController = TextEditingController();

  final List<String> _reasons = [
    'Customer requested',
    'Restaurant closed',
    'Table unavailable',
    'No-show / Exceeded grace period',
    'Other',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _handleConfirm() {
    String finalReason = _selectedReason;
    if (_selectedReason == 'Other') {
      final note = _noteController.text.trim();
      if (note.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please specify a reason note.'),
            backgroundColor: AppColors.errorRed,
          ),
        );
        return;
      }
      finalReason = 'Other: $note';
    }

    widget.onConfirm(finalReason);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            widget.title,
            style: AppTheme.dmSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Select cancellation reason:',
            style: AppTheme.dmSans(
              fontSize: 13,
              color: AppColors.mutedGray,
            ),
          ),

          const SizedBox(height: 12),

          // Policy Refund Estimate Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.softCreamCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppColors.burntOrange, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.refundEstimateText,
                    style: AppTheme.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.burntOrange,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Reason Options
          ..._reasons.map((r) {
            final isSelected = _selectedReason == r;
            return RadioListTile<String>(
              dense: true,
              value: r,
              groupValue: _selectedReason,
              activeColor: AppColors.burntOrange,
              title: Text(
                r,
                style: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.textCharcoal,
                ),
              ),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedReason = val);
                }
              },
            );
          }),

          if (_selectedReason == 'Other') ...[
            const SizedBox(height: 8),
            AppTextField(
              label: 'Reason Note *',
              hint: 'Type reason details...',
              controller: _noteController,
            ),
          ],

          const SizedBox(height: 24),

          PrimaryButton(
            label: 'Confirm Cancellation',
            onPressed: _handleConfirm,
          ),
        ],
      ),
    );
  }
}
