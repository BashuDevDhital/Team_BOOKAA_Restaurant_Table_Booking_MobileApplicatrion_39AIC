import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/queue_models.dart';
import '../../../repository/queue_repository.dart';
import '../../../viewmodel/partner/orders_view_model.dart';
import '../../../viewmodel/partner/queue_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Partner/tables/table_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';
import 'walk_in_screen.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<QueueViewModel>(
      create: (context) => QueueViewModel(
        repository: context.read<QueueRepository>(),
      ),
      child: const _QueueScreenContent(),
    );
  }
}

class _QueueScreenContent extends StatefulWidget {
  const _QueueScreenContent();

  @override
  State<_QueueScreenContent> createState() => __QueueScreenContentState();
}

class __QueueScreenContentState extends State<_QueueScreenContent> {
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    // Rebuild every 15s for live countdowns
    _clockTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _showQueueSettingsSheet(BuildContext context, QueueViewModel vm) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _QueueSettingsSheet(vm: vm),
    );
  }

  void _showEntryOptionsSheet(
      BuildContext context, QueueViewModel vm, QueueEntry entry) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _EntryOptionsSheet(vm: vm, entry: entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<QueueViewModel>();

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: AppColors.textCharcoal,
        elevation: 2,
        icon: const Icon(Icons.person_add_alt_1_rounded,
            color: AppColors.textCharcoal),
        label: Text(
          'Add walk-in',
          style: AppTheme.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const WalkInScreen(),
            ),
          );
        },
      ),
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
                  Expanded(
                    child: Text(
                      'Queue & Walk-ins',
                      style: AppTheme.dmSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined,
                        color: AppColors.burntOrange, size: 22),
                    onPressed: () => _showQueueSettingsSheet(context, vm),
                  ),
                ],
              ),
            ),

            // Queue Paused Banner
            if (vm.settings.isPaused)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: AppColors.amberBg,
                child: Row(
                  children: [
                    const Icon(Icons.pause_circle_filled_rounded,
                        color: AppColors.amberText, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Queue is currently paused. New online entries are blocked.',
                        style: AppTheme.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.amberText,
                        ),
                      ),
                    ),
                    Switch(
                      value: !vm.settings.isPaused,
                      activeThumbColor: AppColors.primaryOrange,
                      onChanged: (val) => vm.pauseResumeQueue(!val),
                    ),
                  ],
                ),
              ),

            // Summary Strip & Pause Switch Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softCreamCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${vm.waitingCount} waiting  •  ${vm.offeredCount} offered',
                          style: AppTheme.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.burntOrange,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              vm.settings.isPaused ? 'Paused' : 'Active',
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: vm.settings.isPaused
                                    ? AppColors.amberText
                                    : AppColors.availabilityGreen,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Switch(
                              value: !vm.settings.isPaused,
                              activeThumbColor: AppColors.primaryOrange,
                              onChanged: (val) => vm.pauseResumeQueue(!val),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Debug Mode Automation Trigger Button
                  if (kDebugMode) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => vm.simulateTableFreed(),
                        icon: const Icon(Icons.flash_on_rounded,
                            size: 16, color: AppColors.burntOrange),
                        label: Text(
                          'Simulate: Table freed (Automation Offer)',
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.burntOrange,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.burntOrange),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Queue List Body
            Expanded(
              child: _buildQueueBody(context, vm),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQueueBody(BuildContext context, QueueViewModel vm) {
    if (vm.state == ViewState.loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
        ),
      );
    }

    final queue = vm.activeQueue;

    if (queue.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.people_outline_rounded,
                  size: 48, color: AppColors.mutedGray),
              const SizedBox(height: 12),
              Text(
                'No one in queue',
                style: AppTheme.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Walk-in guests or online waiting entries will appear here.',
                style: AppTheme.dmSans(
                  fontSize: 13,
                  color: AppColors.mutedGray,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Add walk-in guest',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const WalkInScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(left: 24, right: 24, top: 4, bottom: 80),
      itemCount: queue.length,
      itemBuilder: (context, index) {
        final entry = queue[index];
        final pos = index + 1;
        final estWait = vm.computeEstimatedWaitMinutes(entry);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GestureDetector(
            onTap: () => _showEntryOptionsSheet(context, vm, entry),
            child: PartnerCardContainer(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Position Badge
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: entry.status == QueueStatus.offered
                          ? AppColors.primaryOrange
                          : AppColors.softCreamCard,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: entry.status == QueueStatus.offered
                            ? AppColors.primaryOrange
                            : AppColors.inputBorder,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '#$pos',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Entry Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry.customerName,
                              style: AppTheme.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: entry.status.tint,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                entry.status.label,
                                style: AppTheme.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: entry.status.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Party of ${entry.partySize}${entry.preferredSection != null ? " • ${entry.preferredSection}" : ""}',
                          style: AppTheme.dmSans(
                            fontSize: 13,
                            color: AppColors.mutedGray,
                          ),
                        ),
                        const SizedBox(height: 6),

                        // Waiting time & Offered table info
                        if (entry.status == QueueStatus.offered) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.softCreamCard,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.table_restaurant_rounded,
                                    size: 14, color: AppColors.burntOrange),
                                const SizedBox(width: 4),
                                Text(
                                  'Offered ${entry.offeredTableName ?? "Table"}',
                                  style: AppTheme.dmSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.burntOrange,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          Text(
                            'Waiting ${entry.waitingMinutes} min • Est. $estWait min',
                            style: AppTheme.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.burntOrange,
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
      },
    );
  }
}

class _QueueSettingsSheet extends StatefulWidget {
  final QueueViewModel vm;

  const _QueueSettingsSheet({required this.vm});

  @override
  State<_QueueSettingsSheet> createState() => _QueueSettingsSheetState();
}

class _QueueSettingsSheetState extends State<_QueueSettingsSheet> {
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = widget.vm.settings.offerTimeLimitMinutes;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(24),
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
            'Queue Settings',
            style: AppTheme.dmSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Configure automatic table offer hold duration.',
            style: AppTheme.dmSans(
              fontSize: 13,
              color: AppColors.mutedGray,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            'Offer Time Limit per Guest',
            style: AppTheme.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [3, 5, 10].map((m) {
              final isSelected = _minutes == m;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _minutes = m);
                      widget.vm.updateOfferTimeLimit(m);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryOrange
                            : AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryOrange
                              : AppColors.inputBorder,
                        ),
                      ),
                      child: Text(
                        '$m mins',
                        style: AppTheme.dmSans(
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _EntryOptionsSheet extends StatefulWidget {
  final QueueViewModel vm;
  final QueueEntry entry;

  const _EntryOptionsSheet({required this.vm, required this.entry});

  @override
  State<_EntryOptionsSheet> createState() => _EntryOptionsSheetState();
}

class _EntryOptionsSheetState extends State<_EntryOptionsSheet> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _handleRemove() {
    final reason = _reasonController.text.trim();
    if (reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please specify a reason for removal.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    widget.vm.removeEntry(widget.entry.id, reason);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.entry.customerName} removed from queue.'),
        backgroundColor: AppColors.darkCard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repoTables = TableRepository.instance.tables;
    final freeTables = repoTables
        .where((t) =>
            t.status == TableStatus.available &&
            t.capacity >= widget.entry.partySize)
        .toList();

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
            widget.entry.customerName,
            style: AppTheme.dmSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textCharcoal,
            ),
          ),
          Text(
            'Party of ${widget.entry.partySize} • Phone: ${widget.entry.phone} • Joined ${widget.entry.waitingMinutes}m ago',
            style: AppTheme.dmSans(
              fontSize: 13,
              color: AppColors.mutedGray,
            ),
          ),

          const SizedBox(height: 18),

          // Manual Table Offer Option
          Text(
            'Offer Table Manually',
            style: AppTheme.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 8),

          if (freeTables.isEmpty)
            Text(
              'No free table matching party size of ${widget.entry.partySize} available right now.',
              style: AppTheme.dmSans(
                fontSize: 12,
                color: AppColors.mutedGray,
              ),
            )
          else
            Wrap(
              spacing: 8,
              children: freeTables.map((t) {
                return ElevatedButton(
                  onPressed: () {
                    widget.vm.offerTableToEntry(widget.entry.id, t.name);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Offered ${t.name} to ${widget.entry.customerName}.'),
                        backgroundColor: AppColors.availabilityGreen,
                      ),
                    );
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
                    'Offer ${t.name} (${t.capacity}s)',
                    style: AppTheme.dmSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                );
              }).toList(),
            ),

          const SizedBox(height: 20),

          // Remove Entry
          AppTextField(
            label: 'Remove from Queue (Reason Required)',
            hint: 'e.g. Guest left, No answer, Seated manually',
            controller: _reasonController,
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: _handleRemove,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.errorRed),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Remove from Queue',
                style: AppTheme.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.errorRed,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
