import 'package:flutter/material.dart';
import '../../../model/partner/order_models.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';

/// Status Chip Badge for Order Status.
class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusChip({super.key, required this.status});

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

/// Payment Status Badge Chip.
class PaymentChip extends StatelessWidget {
  final OrderPaymentStatus paymentStatus;
  final String paymentMethod;

  const PaymentChip({
    super.key,
    required this.paymentStatus,
    required this.paymentMethod,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: paymentStatus.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: paymentStatus.color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            paymentStatus == OrderPaymentStatus.successful
                ? Icons.check_circle_rounded
                : paymentStatus == OrderPaymentStatus.failed
                    ? Icons.cancel_rounded
                    : Icons.payment_rounded,
            size: 12,
            color: paymentStatus.color,
          ),
          const SizedBox(width: 4),
          Text(
            '${paymentStatus.label} ($paymentMethod)',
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

/// Single Order Summary Card Widget (Radius 20).
class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.onAccept,
    this.onReject,
  });

  String _getRelativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return formatDate(time);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = order.status == OrderStatus.newOrder;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          PartnerCardContainer(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: ID, Relative Time, Status Chip
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (isNew) const SizedBox(width: 8), // Orange bar offset
                        Text(
                          order.id,
                          style: AppTheme.dmSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '•  ${_getRelativeTime(order.createdAt)}',
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ),
                    OrderStatusChip(status: order.status),
                  ],
                ),

                const SizedBox(height: 10),

                // Customer & Table Row
                Text(
                  order.customerName,
                  style: AppTheme.dmSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textCharcoal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${order.tableName} • ${order.guests} guests • ${order.bookingId}',
                  style: AppTheme.dmSans(
                    fontSize: 13,
                    color: AppColors.mutedGray,
                  ),
                ),

                const SizedBox(height: 10),

                // Items preview (Up to 2 lines)
                ...List.generate(
                  order.items.length > 2 ? 2 : order.items.length,
                  (index) {
                    final item = order.items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        '${item.quantity}x ${item.name}${item.variant != null ? " (${item.variant})" : ""}',
                        style: AppTheme.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textCharcoal,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                ),
                if (order.items.length > 2)
                  Text(
                    '+ ${order.items.length - 2} more item${order.items.length - 2 > 1 ? "s" : ""}',
                    style: AppTheme.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.burntOrange,
                    ),
                  ),

                const SizedBox(height: 12),

                // Payment Chip & Requested Serving Time
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    PaymentChip(
                      paymentStatus: order.paymentStatus,
                      paymentMethod: order.paymentMethod,
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: AppColors.burntOrange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          order.requestedServingTimeStr ??
                              order.requestedServingType.label,
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.burntOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const Divider(height: 20, color: AppColors.inputBorder),

                // Total Price Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount',
                      style: AppTheme.dmSans(
                        fontSize: 13,
                        color: AppColors.mutedGray,
                      ),
                    ),
                    Text(
                      formatPrice(order.total),
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                  ],
                ),

                // Inline Accept & Reject buttons for New Orders
                if (isNew) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: onReject,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.errorRed),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Reject',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.errorRed,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: order.canAccept ? onAccept : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryOrange,
                            foregroundColor: AppColors.textCharcoal,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            order.canAccept
                                ? 'Accept'
                                : order.paymentStatus == OrderPaymentStatus.failed
                                    ? 'Payment failed'
                                    : 'Awaiting payment',
                            style: AppTheme.dmSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: order.canAccept
                                  ? AppColors.textCharcoal
                                  : AppColors.mutedGray,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Orange Left Bar for New Orders
          if (isNew)
            Positioned(
              top: 16,
              left: 0,
              bottom: 16,
              child: Container(
                width: 5,
                decoration: const BoxDecoration(
                  color: AppColors.primaryOrange,
                  borderRadius: BorderRadius.horizontal(
                    right: Radius.circular(3),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Order Item Detail Tile Widget.
class OrderItemTile extends StatelessWidget {
  final OrderItem item;

  const OrderItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.softCreamCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quantity Circle
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryOrange,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${item.quantity}x',
                  style: AppTheme.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textCharcoal,
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Item Name & Add-ons
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: AppTheme.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ),
                        if (item.isNowUnavailable)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.errorRed.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Now unavailable',
                              style: AppTheme.dmSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.errorRed,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (item.variant != null)
                      Text(
                        'Variant: ${item.variant}',
                        style: AppTheme.dmSans(
                          fontSize: 12,
                          color: AppColors.mutedGray,
                        ),
                      ),
                    if (item.addOns.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: item.addOns.map((addOn) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: Text(
                              '+ $addOn',
                              style: AppTheme.dmSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.burntOrange,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Price
              Text(
                formatPrice(item.totalPrice),
                style: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
            ],
          ),

          // Special Instructions Amber Note Box
          if (item.specialInstructions != null &&
              item.specialInstructions!.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.amberBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.amberText),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.note_alt_outlined,
                    size: 14,
                    color: AppColors.amberText,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Note: ${item.specialInstructions}',
                      style: AppTheme.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.amberText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Reason Selection Bottom Sheet for Rejecting / Cancelling Orders.
class ReasonSheet extends StatefulWidget {
  final String title;
  final Function(String reason) onConfirm;

  const ReasonSheet({
    super.key,
    required this.title,
    required this.onConfirm,
  });

  @override
  State<ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<ReasonSheet> {
  String _selectedReason = 'Item unavailable';
  final _noteController = TextEditingController();

  final List<String> _reasons = [
    'Item unavailable',
    'Kitchen too busy',
    'Restaurant closed',
    'Payment issue',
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
            'Select a reason for this action. The customer will be notified.',
            style: AppTheme.dmSans(
              fontSize: 13,
              color: AppColors.mutedGray,
            ),
          ),

          const SizedBox(height: 16),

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
              label: 'Specify Reason Note *',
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

/// Filter Sheet for Orders Tab.
class OrderFilterSheet extends StatefulWidget {
  final OrderFilter initialFilter;
  final Function(OrderFilter filter) onApply;

  const OrderFilterSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  @override
  State<OrderFilterSheet> createState() => _OrderFilterSheetState();
}

class _OrderFilterSheetState extends State<OrderFilterSheet> {
  late String _dateFilter;
  DateTime? _specificDate;
  late TextEditingController _bookingIdController;

  @override
  void initState() {
    super.initState();
    _dateFilter = widget.initialFilter.dateFilter;
    _specificDate = widget.initialFilter.specificDate;
    _bookingIdController =
        TextEditingController(text: widget.initialFilter.bookingId ?? '');
  }

  @override
  void dispose() {
    _bookingIdController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _specificDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        _specificDate = picked;
        _dateFilter = 'specific';
      });
    }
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

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter Orders',
                style: AppTheme.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),
              TextButton(
                onPressed: () {
                  widget.onApply(const OrderFilter(dateFilter: 'all'));
                  Navigator.pop(context);
                },
                child: Text(
                  'Clear all',
                  style: AppTheme.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.burntOrange,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Date Filter Segmented Choice
          Text(
            'Date Filter',
            style: AppTheme.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _dateChip('Today', 'today'),
              _dateChip('Tomorrow', 'tomorrow'),
              _dateChip('All Dates', 'all'),
              GestureDetector(
                onTap: _pickDate,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _dateFilter == 'specific'
                        ? AppColors.primaryOrange
                        : AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _dateFilter == 'specific'
                          ? AppColors.primaryOrange
                          : AppColors.inputBorder,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        size: 14,
                        color: _dateFilter == 'specific'
                            ? AppColors.textCharcoal
                            : AppColors.burntOrange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _specificDate != null
                            ? formatDate(_specificDate!)
                            : 'Pick date',
                        style: AppTheme.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _dateFilter == 'specific'
                              ? AppColors.textCharcoal
                              : AppColors.burntOrange,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Booking ID Field
          AppTextField(
            label: 'Filter by Booking ID',
            hint: 'e.g. BK-1029',
            controller: _bookingIdController,
          ),

          const SizedBox(height: 24),

          PrimaryButton(
            label: 'Apply filters',
            onPressed: () {
              final newFilter = OrderFilter(
                dateFilter: _dateFilter,
                specificDate: _specificDate,
                bookingId: _bookingIdController.text.trim(),
              );
              widget.onApply(newFilter);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _dateChip(String label, String value) {
    final isSelected = _dateFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _dateFilter = value;
          if (value != 'specific') _specificDate = null;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryOrange : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryOrange : AppColors.inputBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.dmSans(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.textCharcoal : AppColors.textCharcoal,
          ),
        ),
      ),
    );
  }
}
