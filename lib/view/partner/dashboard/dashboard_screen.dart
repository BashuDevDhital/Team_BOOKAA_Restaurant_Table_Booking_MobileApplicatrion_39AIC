import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../viewmodel/partner/dashboard_view_model.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart' hide ViewState;
import '../../../viewmodel/partner/partner_shell_view_model.dart';
import 'table_card.dart';

String formatDate(DateTime dt) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<PartnerAuthViewModel>();
    final dashVm = context.watch<DashboardViewModel>();
    final restaurantName = authVm.currentAccount?.name ?? 'Restaurant';
    final todayDate = formatDate(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.bgCream,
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
              bottom: 100,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Restaurant Name & Today's Date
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

                // Summary Row (3 compact tiles: Free, Reserved, In queue)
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

                // Main Body: Loading / Error / Empty / Table Cards
                if (dashVm.state == ViewState.loading && dashVm.tables.isEmpty) ...[
                  const SizedBox(height: 60),
                  const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
                    ),
                  ),
                ] else if (dashVm.state == ViewState.error && dashVm.tables.isEmpty) ...[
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
                          'Add your tables in your Profile',
                          style: AppTheme.dmSans(
                            fontSize: 14,
                            color: AppColors.mutedGray,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            context.read<PartnerShellViewModel>().selectTab(2);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryOrange,
                            foregroundColor: AppColors.textCharcoal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            'Go to Profile',
                            style: AppTheme.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Section Title "Tables (count)"
                  Text(
                    'Tables (${dashVm.tables.length})',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textCharcoal,
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 2-Column Layout built with Wrap
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth = (constraints.maxWidth - 12) / 2;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: dashVm.tables.map((tableOverview) {
                          return SizedBox(
                            width: cardWidth,
                            child: TableCard(overview: tableOverview),
                          );
                        }).toList(),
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
