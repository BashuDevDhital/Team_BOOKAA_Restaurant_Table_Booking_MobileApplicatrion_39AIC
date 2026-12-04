import 'package:flutter/material.dart';
import '../../Widgets/app_theme.dart';
import 'add_edit_table_screen.dart';
import 'table_models.dart';

void showTableDetailSheet(BuildContext context, RestaurantTable table) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _TableDetailSheetContent(table: table),
  );
}

class _TableDetailSheetContent extends StatefulWidget {
  final RestaurantTable table;

  const _TableDetailSheetContent({required this.table});

  @override
  State<_TableDetailSheetContent> createState() =>
      __TableDetailSheetContentState();
}

class __TableDetailSheetContentState extends State<_TableDetailSheetContent> {
  late RestaurantTable _currentTable;

  @override
  void initState() {
    super.initState();
    _currentTable = widget.table;
  }

  void _attemptStatusChange(TableStatus newStatus) {
    if (_currentTable.status == newStatus) return;

    final repo = TableRepository.instance;

    // Rule 1: Occupied -> Available requires confirmation
    if (_currentTable.status == TableStatus.occupied &&
        newStatus == TableStatus.available) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Guests have left?',
            style: AppTheme.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          content: Text(
            'Confirming will mark ${_currentTable.name} as available for new guests.',
            style: AppTheme.dmSans(
              fontSize: 14,
              color: AppColors.mutedGray,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedGray,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _applyStatus(newStatus);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryOrange,
                foregroundColor: AppColors.textCharcoal,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Yes, mark available',
                style: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    // Rule 2: Conflict check with upcoming bookings within 2 hours
    final booking = repo.getUpcomingBookingForTable(_currentTable.id);
    if (booking != null &&
        (newStatus == TableStatus.unavailable ||
            newStatus == TableStatus.cleaning)) {
      showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Upcoming Booking Conflict',
            style: AppTheme.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          content: Text(
            'This table has an upcoming booking at ${booking.time} for ${booking.guestName}. Setting status to ${newStatus.label} may affect this booking.',
            style: AppTheme.dmSans(
              fontSize: 14,
              color: AppColors.mutedGray,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedGray,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _applyStatus(newStatus);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amberText,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Continue anyway',
                style: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    _applyStatus(newStatus);
  }

  void _applyStatus(TableStatus newStatus) {
    TableRepository.instance.setStatus(_currentTable.id, newStatus);
    setState(() {
      _currentTable.status = newStatus;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_currentTable.name} status updated to ${newStatus.label}'),
        backgroundColor: AppColors.darkCard,
        duration: const Duration(seconds: 2),
      ),
    );

    // TODO: Sync status with live bookings and check-ins, and restrict status changes to authorized roles.
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete ${_currentTable.name}?',
          style: AppTheme.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        content: Text(
          'Are you sure you want to permanently delete this table?',
          style: AppTheme.dmSans(
            fontSize: 14,
            color: AppColors.mutedGray,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedGray,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              TableRepository.instance.deleteTable(_currentTable.id);
              Navigator.pop(context); // Close bottom sheet
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${_currentTable.name} deleted.'),
                  backgroundColor: AppColors.darkCard,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Delete',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = TableRepository.instance;
    final section = repo.sections.firstWhere(
      (s) => s.id == _currentTable.sectionId,
      orElse: () => FloorSection(id: 'sec_1', name: 'Indoor'),
    );
    final booking = repo.getUpcomingBookingForTable(_currentTable.id);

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
          // Drag Handle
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

          // Header Row
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _currentTable.status.tint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _currentTable.shape == TableShape.round
                      ? Icons.circle_outlined
                      : _currentTable.shape == TableShape.square
                          ? Icons.crop_square_rounded
                          : Icons.rectangle_outlined,
                  color: _currentTable.status.color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentTable.name,
                      style: AppTheme.dmSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    Text(
                      'Seats ${_currentTable.capacity} • ${section.name} • ${_currentTable.type}',
                      style: AppTheme.dmSans(
                        fontSize: 13,
                        color: AppColors.mutedGray,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _currentTable.status.tint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _currentTable.status.label,
                  style: AppTheme.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _currentTable.status.color,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Upcoming Booking Warning Banner if any
          if (booking != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.amberBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.amberText),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_outlined,
                    color: AppColors.amberText,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Upcoming booking at ${booking.time} for ${booking.guestName}',
                      style: AppTheme.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.amberText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Online Booking Switch
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Can be booked online',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textCharcoal,
              ),
            ),
            subtitle: Text(
              _currentTable.bookableOnline
                  ? 'Visible for customer table reservations'
                  : 'Walk-in guests only',
              style: AppTheme.dmSans(
                fontSize: 12,
                color: AppColors.mutedGray,
              ),
            ),
            value: _currentTable.bookableOnline,
            activeThumbColor: AppColors.primaryOrange,
            onChanged: (val) {
              setState(() {
                _currentTable.bookableOnline = val;
              });
              repo.updateTable(_currentTable);
            },
          ),

          const SizedBox(height: 16),

          // Status Choices Title
          Text(
            'Change Table Status',
            style: AppTheme.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 10),

          // Status Wrap
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TableStatus.values.map((status) {
              final isSelected = _currentTable.status == status;
              return GestureDetector(
                onTap: () => _attemptStatusChange(status),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? status.color : status.tint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? status.color : AppColors.inputBorder,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isSelected ? Colors.white : status.color,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        status.label,
                        style: AppTheme.dmSans(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? Colors.white : status.color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),

          // Actions Row (Edit & Delete)
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Edit table',
                  onPressed: () async {
                    Navigator.pop(context); // Close sheet
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            AddEditTableScreen(tableToEdit: _currentTable),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: _confirmDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.errorRed,
                      size: 18,
                    ),
                    label: Text(
                      'Delete table',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.errorRed,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.errorRed),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
