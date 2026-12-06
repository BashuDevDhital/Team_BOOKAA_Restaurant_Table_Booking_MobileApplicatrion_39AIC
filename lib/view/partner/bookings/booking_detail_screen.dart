import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../model/partner/booking_models.dart';
import '../../../repository/booking_repository.dart';
import '../../../viewmodel/partner/booking_detail_view_model.dart';
import '../../../viewmodel/partner/bookings_view_model.dart';
import '../../../viewmodel/partner/orders_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';
import 'booking_widgets.dart';

class BookingDetailScreen extends StatelessWidget {
  final String bookingId;

  const BookingDetailScreen({
    super.key,
    required this.bookingId,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BookingDetailViewModel>(
      create: (context) => BookingDetailViewModel(
        repository: context.read<BookingRepository>(),
        bookingId: bookingId,
      ),
      child: const _BookingDetailContent(),
    );
  }
}

class _BookingDetailContent extends StatelessWidget {
  const _BookingDetailContent();

  void _showCancelSheet(
    BuildContext context,
    BookingDetailViewModel vm,
    Booking booking,
  ) {
    final estimate = vm.computeCancellationRefundEstimate(true);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CancelSheet(
        title: 'Cancel Booking ${booking.id}',
        refundEstimateText: estimate,
        onConfirm: (reason) async {
          final ok = await vm.cancelBooking(reason, byPartner: true);
          if (context.mounted && ok) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Booking ${booking.id} cancelled.'),
                backgroundColor: AppColors.darkCard,
              ),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BookingDetailViewModel>();

    if (vm.state == ViewState.loading) {
      return Scaffold(
        backgroundColor: AppColors.bgCream,
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
          ),
        ),
      );
    }

    if (vm.state == ViewState.error || vm.booking == null) {
      return Scaffold(
        backgroundColor: AppColors.bgCream,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppColors.errorRed,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Booking not found',
                    style: AppTheme.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    vm.errorMessage ?? 'Booking details could not be loaded.',
                    style: AppTheme.dmSans(
                      fontSize: 13,
                      color: AppColors.mutedGray,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SecondaryButton(
                    label: 'Back',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final booking = vm.booking!;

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
                    'Booking ${booking.id}',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  BookingStatusChip(status: booking.status),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Info Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    booking.customerName,
                                    style: AppTheme.dmSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  Text(
                                    booking.email,
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      color: AppColors.mutedGray,
                                    ),
                                  ),
                                ],
                              ),

                              // Call & SMS buttons
                              Row(
                                children: [
                                  IconButton(
                                    icon: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        color: AppColors.softCreamCard,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.phone_rounded,
                                        color: AppColors.burntOrange,
                                        size: 18,
                                      ),
                                    ),
                                    onPressed: () async {
                                      final uri =
                                          Uri.parse('tel:${booking.phone}');
                                      if (await canLaunchUrl(uri)) {
                                        await launchUrl(uri);
                                      } else {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Phone: ${booking.phone}'),
                                              backgroundColor:
                                                  AppColors.darkCard,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                        color: AppColors.softCreamCard,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.chat_bubble_outline_rounded,
                                        color: AppColors.burntOrange,
                                        size: 18,
                                      ),
                                    ),
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'SMS sent to ${booking.phone}'),
                                          backgroundColor: AppColors.darkCard,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Reservation Details Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reservation Details',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 12),

                          _infoRow('Date', formatDate(booking.date)),
                          _infoRow('Arrival Time', booking.arrivalTimeStr),
                          _infoRow('Party Size', '${booking.guests} guests'),
                          _infoRow('Duration', '${booking.durationMinutes} mins'),
                          _infoRow('Assigned Table',
                              '${booking.tableName} (${booking.sectionName})'),
                          _infoRow('Booking Source', 'Boo-KAA Online App'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Deposit & Payment Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Deposit & Payment',
                                style: AppTheme.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              BookingPaymentChip(
                                paymentStatus: booking.paymentStatus,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          _infoRow('Deposit Amount',
                              formatPrice(booking.depositAmount)),
                          if (booking.paymentReference != null)
                            _infoRow(
                                'Transaction Ref', booking.paymentReference!),

                          const SizedBox(height: 8),

                          // Policy note
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.softCreamCard,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: Text(
                              'Policy: Free cancellation up to ${vm.policy.cancellationDeadlineHours} hours before arrival. Deposit non-refundable thereafter.',
                              style: AppTheme.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.burntOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Special Requests Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Special Requests',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            booking.specialRequests != null &&
                                    booking.specialRequests!.trim().isNotEmpty
                                ? booking.specialRequests!
                                : 'None specified by guest.',
                            style: AppTheme.dmSans(
                              fontSize: 13,
                              color: booking.specialRequests != null
                                  ? AppColors.textCharcoal
                                  : AppColors.mutedGray,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Pre-Order Row Card (if present)
                    if (booking.hasPreOrder) ...[
                      GestureDetector(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Opens pre-order in Orders module'),
                              backgroundColor: AppColors.darkCard,
                            ),
                          );
                        },
                        child: PartnerCardContainer(
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.softCreamCard,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.restaurant_menu_rounded,
                                  color: AppColors.burntOrange,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Pre-Ordered Food & Drinks',
                                      style: AppTheme.dmSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                    Text(
                                      booking.preOrderSummary ??
                                          'Pre-order items attached',
                                      style: AppTheme.dmSans(
                                        fontSize: 12,
                                        color: AppColors.burntOrange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded,
                                  color: AppColors.burntOrange),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Booking History Timeline Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Booking History',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 14),

                          ...List.generate(booking.history.length, (idx) {
                            final ev = booking.history[idx];
                            final isLast = idx == booking.history.length - 1;
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.primaryOrange,
                                      ),
                                      child: const Icon(Icons.check,
                                          size: 10,
                                          color: AppColors.textCharcoal),
                                    ),
                                    if (!isLast)
                                      Container(
                                        width: 2,
                                        height: 28,
                                        color: AppColors.inputBorder,
                                      ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ev.text,
                                        style: AppTheme.dmSans(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textCharcoal,
                                        ),
                                      ),
                                      Text(
                                        'By ${ev.actor} • ${formatDate(ev.time)}',
                                        style: AppTheme.dmSans(
                                          fontSize: 11,
                                          color: AppColors.mutedGray,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Action Bar
            // TODO: Only Owner, Manager and Receptionist roles can cancel or mark no-show.
            _buildBottomActionBar(context, vm, booking),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 13,
              color: AppColors.mutedGray,
            ),
          ),
          Text(
            value,
            style: AppTheme.dmSans(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(
      BuildContext context, BookingDetailViewModel vm, Booking booking) {
    if (booking.status == BookingStatus.completed ||
        booking.status == BookingStatus.cancelled ||
        booking.status == BookingStatus.noShow) {
      return const SizedBox(); // Read-only
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (booking.status == BookingStatus.awaitingPayment) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.amberBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Confirmed only after the deposit payment is verified.',
                  style: AppTheme.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.amberText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => _showCancelSheet(context, vm, booking),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.errorRed),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    'Cancel booking',
                    style: AppTheme.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.errorRed,
                    ),
                  ),
                ),
              ),
            ] else if (booking.status == BookingStatus.confirmed) ...[
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => _showCancelSheet(context, vm, booking),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.errorRed),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: AppTheme.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.errorRed,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Mark No-Show Button
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: OutlinedButton(
                        onPressed: booking.canMarkNoShow(
                                graceMinutes: vm.policy.graceMinutes)
                            ? () async {
                                final ok = await vm.markNoShow();
                                if (context.mounted && ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Marked as No-Show'),
                                      backgroundColor: AppColors.darkCard,
                                    ),
                                  );
                                }
                              }
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'No-show action available after ${booking.noShowAvailableTimeStr()} (arrival + ${vm.policy.graceMinutes}m grace).'),
                                    backgroundColor: AppColors.darkCard,
                                  ),
                                );
                              },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: booking.canMarkNoShow(
                                    graceMinutes: vm.policy.graceMinutes)
                                ? AppColors.amberText
                                : AppColors.inputBorder,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Mark no-show',
                          style: AppTheme.dmSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: booking.canMarkNoShow(
                                    graceMinutes: vm.policy.graceMinutes)
                                ? AppColors.amberText
                                : AppColors.mutedGray,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Primary Check-In Button
                  Expanded(
                    child: PrimaryButton(
                      label: 'Check in',
                      onPressed: () async {
                        final ok = await vm.checkIn();
                        if (context.mounted && ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  '${booking.customerName} checked in! Table ${booking.tableName} marked Occupied.'),
                              backgroundColor: AppColors.availabilityGreen,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ] else if (booking.status == BookingStatus.arrived) ...[
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: 'Mark completed',
                  onPressed: () async {
                    final ok = await vm.completeBooking();
                    if (context.mounted && ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Booking ${booking.id} completed! Table ${booking.tableName} set to Cleaning.'),
                          backgroundColor: AppColors.availabilityGreen,
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
