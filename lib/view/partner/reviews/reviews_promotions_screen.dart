import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/review_models.dart';
import '../../../repository/promotion_repository.dart';
import '../../../repository/review_repository.dart';
import '../../../viewmodel/partner/orders_view_model.dart';
import '../../../viewmodel/partner/promotions_view_model.dart';
import '../../../viewmodel/partner/reviews_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';
import 'add_edit_promotion_screen.dart';

class ReviewsPromotionsScreen extends StatefulWidget {
  final int initialTab;

  const ReviewsPromotionsScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<ReviewsPromotionsScreen> createState() =>
      _ReviewsPromotionsScreenState();
}

class _ReviewsPromotionsScreenState extends State<ReviewsPromotionsScreen> {
  late int _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ReviewsViewModel>(
          create: (context) => ReviewsViewModel(
            repository: context.read<ReviewRepository>(),
          ),
        ),
        ChangeNotifierProvider<PromotionsViewModel>(
          create: (context) => PromotionsViewModel(
            repository: context.read<PromotionRepository>(),
          ),
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bgCream,
        body: SafeArea(
          child: Column(
            children: [
              // Top Header Bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                      'Reviews & Promotions',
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

              // Segmented Control: Reviews | Promotions
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _activeTab = 0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _activeTab == 0
                                  ? AppColors.softCreamCard
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Reviews',
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                fontWeight: _activeTab == 0
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _activeTab == 0
                                    ? AppColors.burntOrange
                                    : AppColors.mutedGray,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _activeTab = 1),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _activeTab == 1
                                  ? AppColors.softCreamCard
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Promotions',
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                fontWeight: _activeTab == 1
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _activeTab == 1
                                    ? AppColors.burntOrange
                                    : AppColors.mutedGray,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Main Tab Content Area
              Expanded(
                child: _activeTab == 0
                    ? const _ReviewsTabBody()
                    : const _PromotionsTabBody(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- REVIEWS TAB BODY ---
class _ReviewsTabBody extends StatelessWidget {
  const _ReviewsTabBody();

  void _showReplySheet(BuildContext context, ReviewsViewModel vm, Review r) {
    final controller = TextEditingController(text: r.partnerReply ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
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
              'Reply to ${r.customerName}',
              style: AppTheme.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your response will be publicly visible under this guest review.',
              style: AppTheme.dmSans(
                fontSize: 12,
                color: AppColors.mutedGray,
              ),
            ),

            const SizedBox(height: 16),

            AppTextField(
              label: 'Partner Response (Max 300 chars)',
              hint: 'Type response...',
              controller: controller,
            ),

            const SizedBox(height: 20),

            PrimaryButton(
              label: 'Send response',
              onPressed: () async {
                final text = controller.text.trim();
                if (text.isEmpty) return;
                final ok = await vm.replyToReview(r.id, text);
                if (context.mounted && ok) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Response posted successfully!'),
                      backgroundColor: AppColors.availabilityGreen,
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showReportSheet(BuildContext context, ReviewsViewModel vm, Review r) {
    String selectedReason = 'Offensive language';
    final List<String> reasons = [
      'Offensive language',
      'Fake review',
      'Not about this restaurant',
      'Other',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (dialogContext, setState) => Container(
          decoration: const BoxDecoration(
            color: AppColors.bgCream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Report Review',
                style: AppTheme.dmSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 12),

              ...reasons.map((res) {
                return RadioListTile<String>(
                  dense: true,
                  value: res,
                  groupValue: selectedReason,
                  activeColor: AppColors.burntOrange,
                  title: Text(
                    res,
                    style: AppTheme.dmSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedReason = val);
                  },
                );
              }),

              const SizedBox(height: 16),

              PrimaryButton(
                label: 'Submit report',
                onPressed: () async {
                  final ok = await vm.reportReview(r.id, selectedReason);
                  if (context.mounted && ok) {
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Review reported for moderation review.'),
                        backgroundColor: AppColors.darkCard,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReviewsViewModel>();

    if (vm.state == ViewState.loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
        ),
      );
    }

    final summary = vm.summary;
    final reviews = vm.filteredReviews;

    return RefreshIndicator(
      onRefresh: () => vm.loadReviews(),
      color: AppColors.primaryOrange,
      backgroundColor: AppColors.white,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        children: [
          // Rating Summary Card
          if (summary != null)
            PartnerCardContainer(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Large Score
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        summary.average.toStringAsFixed(1),
                        style: AppTheme.dmSans(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                      Row(
                        children: List.generate(
                          5,
                          (_) => const Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: AppColors.primaryOrange,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${summary.totalCount} ratings',
                        style: AppTheme.dmSans(
                          fontSize: 11,
                          color: AppColors.mutedGray,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(width: 20),

                  // 5 Star Distribution Bars
                  Expanded(
                    child: Column(
                      children: [5, 4, 3, 2, 1].map((star) {
                        final count = summary.starCounts[star] ?? 0;
                        final ratio = summary.totalCount > 0
                            ? count / summary.totalCount
                            : 0.0;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Row(
                            children: [
                              Text(
                                '$star★',
                                style: AppTheme.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.mutedGray,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 6,
                                    backgroundColor: AppColors.inputBorder,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      AppColors.primaryOrange,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _chip(vm, 'all', 'All (${reviews.length})'),
                _chip(vm, 'needs_reply', 'Needs Reply'),
                _chip(vm, '5', '5★'),
                _chip(vm, '4', '4★'),
                _chip(vm, '3', '3★'),
                _chip(vm, '2', '2★'),
                _chip(vm, '1', '1★'),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Reviews List
          if (reviews.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  'No reviews found for this filter.',
                  style: AppTheme.dmSans(
                    fontSize: 14,
                    color: AppColors.mutedGray,
                  ),
                ),
              ),
            )
          else
            ...reviews.map((r) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PartnerCardContainer(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Avatar, Name, Stars, Date
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.darkCard,
                            child: Text(
                              r.customerName.isNotEmpty
                                  ? r.customerName[0].toUpperCase()
                                  : 'G',
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      r.customerName,
                                      style: AppTheme.dmSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                    if (r.isReported) ...[
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.errorRed
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Reported',
                                          style: AppTheme.dmSans(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.errorRed,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                Row(
                                  children: [
                                    Row(
                                      children: List.generate(
                                        5,
                                        (i) => Icon(
                                          Icons.star_rounded,
                                          size: 12,
                                          color: i < r.rating
                                              ? AppColors.primaryOrange
                                              : AppColors.inputBorder,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${r.bookingId} • ${formatDate(r.createdAt)}',
                                      style: AppTheme.dmSans(
                                        fontSize: 11,
                                        color: AppColors.mutedGray,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      // Comment Text
                      Text(
                        r.comment,
                        style: AppTheme.dmSans(
                          fontSize: 13,
                          color: AppColors.textCharcoal,
                          height: 1.35,
                        ),
                      ),

                      // Partner Reply Box if present
                      if (r.partnerReply != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.softCreamCard,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.inputBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cloud Cafe Response:',
                                style: AppTheme.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                r.partnerReply!,
                                style: AppTheme.dmSans(
                                  fontSize: 12,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 8),

                      // Actions Row (Reply & Report)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => _showReportSheet(context, vm, r),
                            child: Text(
                              'Report',
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.errorRed,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _showReplySheet(context, vm, r),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.softCreamCard,
                              foregroundColor: AppColors.burntOrange,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                                side: const BorderSide(
                                    color: AppColors.inputBorder),
                              ),
                            ),
                            child: Text(
                              r.partnerReply == null ? 'Reply' : 'Edit reply',
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.burntOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _chip(ReviewsViewModel vm, String val, String label) {
    final isSel = vm.selectedFilter == val;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => vm.setFilter(val),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSel ? AppColors.softCreamCard : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSel ? AppColors.primaryOrange : AppColors.inputBorder,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 12,
              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
              color: isSel ? AppColors.burntOrange : AppColors.textCharcoal,
            ),
          ),
        ),
      ),
    );
  }
}

// --- PROMOTIONS TAB BODY ---
class _PromotionsTabBody extends StatelessWidget {
  const _PromotionsTabBody();

  void _confirmDelete(
      BuildContext context, PromotionsViewModel vm, Promotion p) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Delete Promotion?',
          style: AppTheme.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${p.title}"?',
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
              vm.deletePromotion(p.id);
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
    final vm = context.watch<PromotionsViewModel>();

    if (vm.state == ViewState.loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
        ),
      );
    }

    final promotions = vm.filteredPromotions;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: AppColors.textCharcoal,
        elevation: 2,
        icon: const Icon(Icons.add_rounded, color: AppColors.textCharcoal),
        label: Text(
          'Create offer',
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
              builder: (context) => const AddEditPromotionScreen(),
            ),
          );
        },
      ),
      body: Column(
        children: [
          // Sub-tabs: Active | Scheduled | Expired
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                _subTab(vm, 0, 'Active'),
                const SizedBox(width: 8),
                _subTab(vm, 1, 'Scheduled'),
                const SizedBox(width: 8),
                _subTab(vm, 2, 'Expired / Paused'),
              ],
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: promotions.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.local_offer_outlined,
                              size: 48, color: AppColors.mutedGray),
                          const SizedBox(height: 12),
                          Text(
                            'No promotions found',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(
                        left: 24, right: 24, top: 4, bottom: 80),
                    itemCount: promotions.length,
                    itemBuilder: (context, idx) {
                      final p = promotions[idx];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PartnerCardContainer(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryOrange,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      p.discountLabel,
                                      style: AppTheme.dmSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                  ),
                                  Switch(
                                    value: p.isActive,
                                    activeThumbColor: AppColors.primaryOrange,
                                    onChanged: (val) =>
                                        vm.toggleActive(p.id, val),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 8),

                              Text(
                                p.title,
                                style: AppTheme.dmSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                p.description,
                                style: AppTheme.dmSans(
                                  fontSize: 12,
                                  color: AppColors.mutedGray,
                                ),
                              ),

                              const SizedBox(height: 10),

                              // Conditions & Usage
                              Text(
                                'Valid: ${formatDate(p.startDate)} → ${formatDate(p.endDate)}${p.timeWindow != null ? " (${p.timeWindow})" : ""}',
                                style: AppTheme.dmSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                              if (p.minSpend != null || p.minGuests != null)
                                Text(
                                  'Conditions: ${p.minSpend != null ? "Min spend Rs. ${p.minSpend}" : ""}${p.minGuests != null ? " • Min guests ${p.minGuests}" : ""}',
                                  style: AppTheme.dmSans(
                                    fontSize: 11,
                                    color: AppColors.mutedGray,
                                  ),
                                ),

                              const SizedBox(height: 8),

                              // Usage Counter
                              Text(
                                'Usage: ${p.usedCount}${p.usageLimit != null ? " / ${p.usageLimit}" : ""} redeemed',
                                style: AppTheme.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textCharcoal,
                                ),
                              ),

                              const Divider(
                                  height: 16, color: AppColors.inputBorder),

                              // Actions (Edit & Delete)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit_rounded,
                                      color: AppColors.burntOrange,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              AddEditPromotionScreen(
                                            promotionToEdit: p,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.errorRed,
                                      size: 18,
                                    ),
                                    onPressed: () =>
                                        _confirmDelete(context, vm, p),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _subTab(PromotionsViewModel vm, int idx, String label) {
    final isSel = vm.selectedTab == idx;
    return Expanded(
      child: GestureDetector(
        onTap: () => vm.setSelectedTab(idx),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSel ? AppColors.softCreamCard : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSel ? AppColors.primaryOrange : AppColors.inputBorder,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 12,
              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
              color: isSel ? AppColors.burntOrange : AppColors.textCharcoal,
            ),
          ),
        ),
      ),
    );
  }
}
