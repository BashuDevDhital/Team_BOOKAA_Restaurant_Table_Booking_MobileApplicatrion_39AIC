import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../model/partner/table_overview.dart';
import '../../../viewmodel/partner/dashboard_view_model.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart'
    hide ViewState;
import 'add_table_sheet.dart';
import 'table_card.dart';

String formatDate(DateTime dt) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _openAddTableSheet(BuildContext context) async {
    final result = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddTableSheet(),
    );

    if (result != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Table $result added'),
          backgroundColor: AppColors.darkCard,
        ),
      );
    }
  }

  void _confirmRemoveTable(BuildContext context, TableOverview overview) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Remove Table ${overview.table.number}?',
            style: AppTheme.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          content: Text(
            'This table will no longer be available for booking.',
            style: AppTheme.inter(
              fontSize: 14,
              color: AppColors.mutedGray,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: AppTheme.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedGray,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final vm = context.read<DashboardViewModel>();
                final error = await vm.removeTable(overview.table.id);

                if (!context.mounted) return;

                if (error != null) {
                  showDialog(
                    context: context,
                    builder: (errCtx) => AlertDialog(
                      backgroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      title: Text(
                        'Cannot Remove Table',
                        style: AppTheme.dmSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      content: Text(
                        error,
                        style: AppTheme.inter(
                          fontSize: 14,
                          color: AppColors.mutedGray,
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(errCtx),
                          child: Text(
                            'OK',
                            style: AppTheme.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Table ${overview.table.number} removed'),
                      backgroundColor: AppColors.darkCard,
                    ),
                  );
                }
              },
              child: Text(
                'Remove',
                style: AppTheme.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.errorRed,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<PartnerAuthViewModel>();
    final dashVm = context.watch<DashboardViewModel>();
    final restaurantName = authVm.currentAccount?.name ?? 'Restaurant';
    final todayDate = formatDate(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddTableSheet(context),
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: AppColors.textCharcoal,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        icon: const Icon(
          Icons.add_rounded,
          size: 20,
          color: AppColors.textCharcoal,
        ),
        label: Text(
          'Add table',
          style: AppTheme.dmSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryOrange,
          backgroundColor: AppColors.white,
          onRefresh: dashVm.refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 16,
              bottom: 110,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurantName,
                  style: AppTheme.dmSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textCharcoal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  todayDate,
                  style: AppTheme.dmSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.mutedGray,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryTile(
                        label: 'Free',
                        count: dashVm.freeCount,
                        textColor: AppColors.greenText,
                        bgColor: AppColors.moodSage,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryTile(
                        label: 'Reserved',
                        count: dashVm.reservedCount,
                        textColor: AppColors.burntOrange,
                        bgColor: AppColors.moodPeach,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryTile(
                        label: 'In queue',
                        count: dashVm.queueCount,
                        textColor: AppColors.amberText,
                        bgColor: AppColors.amberBg,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                if (dashVm.state == ViewState.loading &&
                    dashVm.tables.isEmpty) ...[
                  const SizedBox(height: 60),
                  const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryOrange),
                    ),
                  ),
                ] else if (dashVm.state == ViewState.error &&
                    dashVm.tables.isEmpty) ...[
                  const SizedBox(height: 40),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dashVm.errorMessage ?? 'Failed to load tables.',
                          style: AppTheme.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.errorRed,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: dashVm.retry,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryOrange,
                            foregroundColor: AppColors.textCharcoal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Retry',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (dashVm.tables.isEmpty) ...[
                  const SizedBox(height: 40),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'You have no tables yet',
                          style: AppTheme.dmSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap Add table to create your first table',
                          style: AppTheme.dmSans(
                            fontSize: 14,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Text(
                    'Tables (${dashVm.tables.length})',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: dashVm.tables.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final tableOverview = dashVm.tables[index];
                      return TableCard(
                        overview: tableOverview,
                        onRemovePressed: (overview) =>
                            _confirmRemoveTable(context, overview),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final int count;
  final Color textColor;
  final Color bgColor;

  const _SummaryTile({
    required this.label,
    required this.count,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTheme.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$count',
              style: AppTheme.dmSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
