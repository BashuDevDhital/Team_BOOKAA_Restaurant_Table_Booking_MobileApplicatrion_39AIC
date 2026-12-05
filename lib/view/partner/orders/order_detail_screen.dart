import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../model/partner/order_models.dart';
import '../../../repository/order_repository.dart';
import '../../../viewmodel/partner/order_detail_view_model.dart';
import '../../../viewmodel/partner/orders_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';
import 'order_widgets.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OrderDetailViewModel>(
      create: (context) => OrderDetailViewModel(
        repository: context.read<OrderRepository>(),
        orderId: orderId,
      ),
      child: const _OrderDetailContent(),
    );
  }
}

class _OrderDetailContent extends StatelessWidget {
  const _OrderDetailContent();

  void _showReasonSheet(
    BuildContext context,
    String title,
    Function(String reason) onConfirm,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReasonSheet(
        title: title,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrderDetailViewModel>();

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

    if (vm.state == ViewState.error || vm.order == null) {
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
                    'Order not found',
                    style: AppTheme.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    vm.errorMessage ?? 'Order details could not be loaded.',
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

    final order = vm.order!;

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
                    'Order ${order.id}',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  OrderStatusChip(status: order.status),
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
                    // Horizontal Status Stepper
                    if (order.status == OrderStatus.cancelled) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.errorRed.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppColors.errorRed, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.cancel_rounded,
                                    color: AppColors.errorRed, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  order.rejectedByRestaurant
                                      ? 'Order Rejected by Restaurant'
                                      : 'Order Cancelled',
                                  style: AppTheme.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.errorRed,
                                  ),
                                ),
                              ],
                            ),
                            if (order.cancelReason != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Reason: ${order.cancelReason}',
                                style: AppTheme.dmSans(
                                  fontSize: 13,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ] else ...[
                      _StatusStepper(status: order.status),
                    ],

                    const SizedBox(height: 20),

                    // Customer & Booking Details Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.customerName,
                                style: AppTheme.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textCharcoal,
                                ),
                              ),

                              // Call & SMS icons
                              Row(
                                children: [
                                  IconButton(
                                    icon: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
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
                                      final uri = Uri.parse(
                                          'tel:${order.customerPhone}');
                                      if (await canLaunchUrl(uri)) {
                                        await launchUrl(uri);
                                      } else {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Phone: ${order.customerPhone}'),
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
                                      decoration: BoxDecoration(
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
                                              'SMS sent to ${order.customerPhone}'),
                                          backgroundColor: AppColors.darkCard,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),

                          const SizedBox(height: 4),

                          // Tappable Booking Row
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Opens ${order.bookingId} in Bookings module'),
                                  backgroundColor: AppColors.darkCard,
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.softCreamCard,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.inputBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.bookmark_outline_rounded,
                                    size: 16,
                                    color: AppColors.burntOrange,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Booking: ${order.bookingId}',
                                    style: AppTheme.dmSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.burntOrange,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.chevron_right_rounded,
                                    size: 16,
                                    color: AppColors.burntOrange,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'Table: ${order.tableName}  •  Guests: ${order.guests}',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          if (order.arrivalTime != null)
                            Text(
                              'Guest Arrival Time: ${order.arrivalTime}',
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                color: AppColors.mutedGray,
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Order Items Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Ordered Items (${order.itemCount})',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 14),

                          ...order.items.map((item) => OrderItemTile(item: item)),

                          const Divider(height: 20, color: AppColors.inputBorder),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Subtotal',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  color: AppColors.mutedGray,
                                ),
                              ),
                              Text(
                                formatPrice(order.subtotal),
                                style: AppTheme.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Order Special Note Card (if present)
                    if (order.orderNote != null &&
                        order.orderNote!.trim().isNotEmpty) ...[
                      PartnerCardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.sticky_note_2_rounded,
                                    color: AppColors.burntOrange, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'Guest Order Note',
                                  style: AppTheme.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.burntOrange,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              order.orderNote!,
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                color: AppColors.textCharcoal,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Payment Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Payment Details',
                                style: AppTheme.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              PaymentChip(
                                paymentStatus: order.paymentStatus,
                                paymentMethod: order.paymentMethod,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          if (order.paymentStatus ==
                              OrderPaymentStatus.failed) ...[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.errorRed.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.errorRed),
                              ),
                              child: Text(
                                'Payment failed — this order cannot be accepted.',
                                style: AppTheme.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.errorRed,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ] else if (order.paymentStatus ==
                              OrderPaymentStatus.pending) ...[
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.amberBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.amberText),
                              ),
                              child: Text(
                                'Waiting for payment verification before order can be accepted.',
                                style: AppTheme.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.amberText,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          if (order.paymentReference != null) ...[
                            Text(
                              'Reference: ${order.paymentReference}',
                              style: AppTheme.dmSans(
                                fontSize: 13,
                                color: AppColors.mutedGray,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],

                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total Paid Amount',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              Text(
                                formatPrice(order.total),
                                style: AppTheme.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Serving Preference Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Serving Preference',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.access_time_rounded,
                                  size: 18, color: AppColors.burntOrange),
                              const SizedBox(width: 8),
                              Text(
                                order.requestedServingType.label,
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              if (order.requestedServingTimeStr != null) ...[
                                Text(
                                  ' (${order.requestedServingTimeStr})',
                                  style: AppTheme.dmSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.burntOrange,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Order History Timeline
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order History',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 14),

                          ...List.generate(order.history.length, (idx) {
                            final ev = order.history[idx];
                            final isLast = idx == order.history.length - 1;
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
                                          size: 10, color: AppColors.textCharcoal),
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
                                        'By ${ev.actor} • ${formatDate(ev.time)} at ${ev.time.hour % 12 == 0 ? 12 : ev.time.hour % 12}:${ev.time.minute.toString().padLeft(2, '0')} ${ev.time.hour >= 12 ? 'PM' : 'AM'}',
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

            // Sticky Bottom Action Bar per Status
            // TODO: Only authorized roles (Owner, Manager, Receptionist) can accept, reject or cancel; Kitchen Staff can only move orders through preparing, ready and served.
            _buildBottomActionBar(context, vm, order),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(
      BuildContext context, OrderDetailViewModel vm, Order order) {
    if (order.status == OrderStatus.completed ||
        order.status == OrderStatus.cancelled) {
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
        child: Row(
          children: [
            if (order.status == OrderStatus.newOrder) ...[
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {
                      _showReasonSheet(
                        context,
                        'Reject Order ${order.id}',
                        (reason) async {
                          final ok = await vm.rejectOrder(reason);
                          if (context.mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Order rejected'),
                                backgroundColor: AppColors.darkCard,
                              ),
                            );
                          }
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.errorRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Reject order',
                      style: AppTheme.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.errorRed,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: order.canAccept
                      ? 'Accept order'
                      : order.paymentStatus == OrderPaymentStatus.failed
                          ? 'Payment failed'
                          : 'Awaiting payment',
                  onPressed: order.canAccept
                      ? () async {
                          final ok = await vm.acceptOrder();
                          if (context.mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Order accepted!'),
                                backgroundColor: AppColors.availabilityGreen,
                              ),
                            );
                          }
                        }
                      : () {},
                ),
              ),
            ] else if (order.status == OrderStatus.accepted) ...[
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {
                      _showReasonSheet(
                        context,
                        'Cancel Order ${order.id}',
                        (reason) async {
                          final ok = await vm.cancelOrder(reason);
                          if (context.mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Order cancelled'),
                                backgroundColor: AppColors.darkCard,
                              ),
                            );
                          }
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.errorRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Cancel order',
                      style: AppTheme.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.errorRed,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Start preparing',
                  onPressed: () async {
                    final ok = await vm.startPreparing();
                    if (context.mounted && ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Kitchen notified: Preparing order'),
                          backgroundColor: AppColors.availabilityGreen,
                        ),
                      );
                    }
                  },
                ),
              ),
            ] else if (order.status == OrderStatus.preparing) ...[
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {
                      _showReasonSheet(
                        context,
                        'Cancel Order ${order.id}',
                        (reason) async {
                          final ok = await vm.cancelOrder(reason);
                          if (context.mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Order cancelled'),
                                backgroundColor: AppColors.darkCard,
                              ),
                            );
                          }
                        },
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.errorRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Cancel order',
                      style: AppTheme.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.errorRed,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Mark ready',
                  onPressed: () async {
                    final ok = await vm.markReady();
                    if (context.mounted && ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order marked ready for serving!'),
                          backgroundColor: AppColors.availabilityGreen,
                        ),
                      );
                    }
                  },
                ),
              ),
            ] else if (order.status == OrderStatus.ready) ...[
              Expanded(
                child: PrimaryButton(
                  label: 'Mark served',
                  onPressed: () async {
                    final ok = await vm.markServed();
                    if (context.mounted && ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order marked served to table'),
                          backgroundColor: AppColors.availabilityGreen,
                        ),
                      );
                    }
                  },
                ),
              ),
            ] else if (order.status == OrderStatus.served) ...[
              Expanded(
                child: PrimaryButton(
                  label: 'Mark completed',
                  onPressed: () async {
                    final ok = await vm.markCompleted();
                    if (context.mounted && ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order finalized & completed!'),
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

class _StatusStepper extends StatelessWidget {
  final OrderStatus status;

  const _StatusStepper({required this.status});

  int get _stepIndex {
    switch (status) {
      case OrderStatus.newOrder:
        return 0;
      case OrderStatus.accepted:
        return 1;
      case OrderStatus.preparing:
        return 2;
      case OrderStatus.ready:
        return 3;
      case OrderStatus.served:
        return 4;
      case OrderStatus.completed:
        return 5;
      case OrderStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = ['New', 'Accepted', 'Preparing', 'Ready', 'Served', 'Done'];
    final current = _stepIndex;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Row(
        children: List.generate(steps.length, (idx) {
          final isDone = idx <= current;
          final isCurrent = idx == current;

          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (idx > 0)
                      Expanded(
                        child: Container(
                          height: 3,
                          color: idx <= current
                              ? AppColors.primaryOrange
                              : AppColors.inputBorder,
                        ),
                      ),
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCurrent
                            ? AppColors.primaryOrange
                            : isDone
                                ? AppColors.availabilityGreen
                                : AppColors.inputBorder,
                      ),
                      child: Icon(
                        isDone ? Icons.check : Icons.circle,
                        size: 12,
                        color: isCurrent
                            ? AppColors.textCharcoal
                            : Colors.white,
                      ),
                    ),
                    if (idx < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 3,
                          color: idx < current
                              ? AppColors.primaryOrange
                              : AppColors.inputBorder,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  steps[idx],
                  style: AppTheme.dmSans(
                    fontSize: 10,
                    fontWeight:
                        isCurrent ? FontWeight.w800 : FontWeight.w500,
                    color: isCurrent
                        ? AppColors.burntOrange
                        : isDone
                            ? AppColors.textCharcoal
                            : AppColors.mutedGray,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
