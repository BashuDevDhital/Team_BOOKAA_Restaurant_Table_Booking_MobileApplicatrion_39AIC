import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/booking_models.dart';
import '../../../repository/booking_repository.dart';
import '../../../viewmodel/partner/block_tables_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Partner/tables/table_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';

class BlockTablesScreen extends StatelessWidget {
  const BlockTablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BlockTablesViewModel>(
      create: (context) => BlockTablesViewModel(
        bookingRepository: context.read<BookingRepository>(),
      ),
      child: const _BlockTablesScreenContent(),
    );
  }
}

class _BlockTablesScreenContent extends StatefulWidget {
  const _BlockTablesScreenContent();

  @override
  State<_BlockTablesScreenContent> createState() =>
      __BlockTablesScreenContentState();
}

class __BlockTablesScreenContentState
    extends State<_BlockTablesScreenContent> {
  final _otherReasonController = TextEditingController();

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDateRange(
      BuildContext context, BlockTablesViewModel vm) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
      initialDateRange: DateTimeRange(start: vm.startDate, end: vm.endDate),
    );
    if (picked != null) {
      vm.setDateRange(picked.start, picked.end);
    }
  }

  Future<void> _handleConfirmBlock(
      BuildContext context, BlockTablesViewModel vm) async {
    final conflicts = await vm.findConflictingBookings();

    if (conflicts.isNotEmpty && context.mounted) {
      // Conflict warning dialog
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Booking Conflicts Detected',
            style: AppTheme.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textCharcoal,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Blocking these tables will affect ${conflicts.length} active customer booking(s):',
                style: AppTheme.dmSans(
                  fontSize: 13,
                  color: AppColors.mutedGray,
                ),
              ),
              const SizedBox(height: 10),
              ...conflicts.take(3).map((b) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${b.id} (${b.customerName} - ${b.arrivalTimeStr})',
                    style: AppTheme.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.amberText,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 10),
              Text(
                'Are you sure you want to proceed?',
                style: AppTheme.dmSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textCharcoal,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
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
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.amberText,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'Proceed anyway',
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

      if (proceed != true) return;
    }

    if (context.mounted) {
      final ok = await vm.confirmBlock(_otherReasonController.text.trim());
      if (context.mounted && ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selected tables blocked as Unavailable!'),
            backgroundColor: AppColors.amberText,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BlockTablesViewModel>();
    final sections = TableRepository.instance.sections;
    final allTables = TableRepository.instance.tables;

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
                    'Block Tables',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const PartnerPillHeader(),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Active Blocks Section (if any)
                    if (vm.activeBlocks.isNotEmpty) ...[
                      Text(
                        'Active Table Blocks',
                        style: AppTheme.dmSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      const SizedBox(height: 8),

                      ...vm.activeBlocks.map((block) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.amberBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.amberText),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.block_rounded,
                                  color: AppColors.amberText, size: 22),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${block.tableNames.join(", ")} (${block.reason})',
                                      style: AppTheme.dmSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.amberText,
                                      ),
                                    ),
                                    Text(
                                      '${formatDate(block.start)} → ${formatDate(block.end)}',
                                      style: AppTheme.dmSans(
                                        fontSize: 12,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded,
                                    color: AppColors.errorRed),
                                onPressed: () {
                                  vm.removeActiveBlock(block);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Table block removed.'),
                                      backgroundColor: AppColors.darkCard,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 16),
                    ],

                    // Block Form Section
                    Text(
                      'Select Tables to Block',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Grouped by restaurant section. Multi-select tables below:',
                      style: AppTheme.dmSans(
                        fontSize: 13,
                        color: AppColors.mutedGray,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Multi-select tables by section
                    ...sections.map((sec) {
                      final secTables =
                          allTables.where((t) => t.sectionId == sec.id).toList();
                      if (secTables.isEmpty) return const SizedBox();

                      return PartnerCardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  sec.name,
                                  style: AppTheme.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.burntOrange,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      vm.selectAllTablesInSection(sec.id),
                                  child: Text(
                                    'Select section',
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.burntOrange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: secTables.map((t) {
                                final isSelected =
                                    vm.selectedTableIds.contains(t.id);
                                return FilterChip(
                                  selected: isSelected,
                                  showCheckmark: true,
                                  label: Text('${t.name} (${t.capacity}s)'),
                                  labelStyle: AppTheme.dmSans(
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textCharcoal,
                                  ),
                                  selectedColor: AppColors.burntOrange,
                                  backgroundColor: AppColors.softCreamCard,
                                  onSelected: (_) =>
                                      vm.toggleTableSelection(t.id),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      );
                    }),

                    const SizedBox(height: 20),

                    // Time Range & Block From Now Switch
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Block from now',
                        style: AppTheme.dmSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      subtitle: Text(
                        'Immediately set selected tables to Unavailable',
                        style: AppTheme.dmSans(
                          fontSize: 12,
                          color: AppColors.mutedGray,
                        ),
                      ),
                      value: vm.isBlockFromNow,
                      activeThumbColor: AppColors.primaryOrange,
                      onChanged: (val) => vm.setBlockFromNow(val),
                    ),

                    if (!vm.isBlockFromNow) ...[
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: () => _pickDateRange(context, vm),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.inputBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${formatDate(vm.startDate)} → ${formatDate(vm.endDate)}',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              const Icon(Icons.date_range_rounded,
                                  color: AppColors.burntOrange, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),

                    // Reason Dropdown
                    Text(
                      'Block Reason *',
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
                        child: DropdownButton<String>(
                          value: vm.reason,
                          isExpanded: true,
                          style: AppTheme.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textCharcoal,
                          ),
                          items: vm.reasonsList.map((r) {
                            return DropdownMenuItem(
                              value: r,
                              child: Text(r),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) vm.setReason(val);
                          },
                        ),
                      ),
                    ),

                    if (vm.reason == 'Other') ...[
                      const SizedBox(height: 12),
                      AppTextField(
                        label: 'Reason Note *',
                        hint: 'Type reason details...',
                        controller: _otherReasonController,
                      ),
                    ],

                    const SizedBox(height: 28),

                    PrimaryButton(
                      label: 'Confirm table block',
                      onPressed: () => _handleConfirmBlock(context, vm),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
