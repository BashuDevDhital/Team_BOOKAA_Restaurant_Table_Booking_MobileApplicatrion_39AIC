import 'package:flutter/material.dart';
import '../../../model/partner/booking_models.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Partner/tables/table_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';

/// Filter Sheet for Bookings Tab.
class BookingFilterSheet extends StatefulWidget {
  final BookingFilter initialFilter;
  final Function(BookingFilter filter) onApply;

  const BookingFilterSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  @override
  State<BookingFilterSheet> createState() => _BookingFilterSheetState();
}

class _BookingFilterSheetState extends State<BookingFilterSheet> {
  DateTimeRange? _dateRange;
  Set<BookingStatus> _selectedStatuses = {};
  String? _selectedTableId;

  @override
  void initState() {
    super.initState();
    _dateRange = widget.initialFilter.dateRange;
    _selectedStatuses =
        Set.from(widget.initialFilter.statuses ?? BookingStatus.values);
    _selectedTableId = widget.initialFilter.tableId;
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 60)),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      initialDateRange: _dateRange ??
          DateTimeRange(
            start: DateTime.now(),
            end: DateTime.now().add(const Duration(days: 7)),
          ),
    );
    if (picked != null) {
      setState(() {
        _dateRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final repoTables = TableRepository.instance.tables;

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
                'Filter Bookings',
                style: AppTheme.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),
              TextButton(
                onPressed: () {
                  widget.onApply(const BookingFilter());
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

          // Date Range Picker
          Text(
            'Date Range',
            style: AppTheme.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 8),

          GestureDetector(
            onTap: _pickDateRange,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _dateRange != null
                        ? '${formatDate(_dateRange!.start)}  →  ${formatDate(_dateRange!.end)}'
                        : 'Select date range',
                    style: AppTheme.dmSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const Icon(
                    Icons.date_range_rounded,
                    color: AppColors.burntOrange,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),

          // Status Multi-select Chips
          Text(
            'Booking Statuses',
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
            children: BookingStatus.values.map((status) {
              final isSelected = _selectedStatuses.contains(status);
              return FilterChip(
                selected: isSelected,
                showCheckmark: true,
                label: Text(status.label),
                labelStyle: AppTheme.dmSans(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : status.color,
                ),
                selectedColor: status.color,
                backgroundColor: status.tint,
                onSelected: (selected) {
                  setState(() {
                    if (selected) {
                      _selectedStatuses.add(status);
                    } else {
                      _selectedStatuses.remove(status);
                    }
                  });
                },
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          // Table Dropdown Filter
          Text(
            'Specific Table',
            style: AppTheme.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.inputBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: _selectedTableId,
                isExpanded: true,
                style: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textCharcoal,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('All Tables'),
                  ),
                  ...repoTables.map((t) {
                    return DropdownMenuItem<String?>(
                      value: t.id,
                      child: Text('${t.name} (${t.capacity} seats)'),
                    );
                  }),
                ],
                onChanged: (val) {
                  setState(() => _selectedTableId = val);
                },
              ),
            ),
          ),

          const SizedBox(height: 24),

          PrimaryButton(
            label: 'Apply filters',
            onPressed: () {
              final newFilter = BookingFilter(
                dateRange: _dateRange,
                statuses: _selectedStatuses.toList(),
                tableId: _selectedTableId,
              );
              widget.onApply(newFilter);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
