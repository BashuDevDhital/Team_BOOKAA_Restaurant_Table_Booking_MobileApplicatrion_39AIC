import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../repository/booking_repository.dart';
import '../../../viewmodel/partner/bookings_view_model.dart';
import '../../../viewmodel/partner/orders_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';
import 'booking_calendar_view.dart';
import 'booking_detail_screen.dart';
import 'booking_filter_sheet.dart';
import 'booking_widgets.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BookingsViewModel>(
      create: (context) => BookingsViewModel(
        repository: context.read<BookingRepository>(),
      ),
      child: const _BookingsScreenContent(),
    );
  }
}

class _BookingsScreenContent extends StatefulWidget {
  const _BookingsScreenContent();

  @override
  State<_BookingsScreenContent> createState() => __BookingsScreenContentState();
}

class __BookingsScreenContentState extends State<_BookingsScreenContent> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context, BookingsViewModel vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BookingFilterSheet(
        initialFilter: vm.filter,
        onApply: (filter) => vm.applyFilter(filter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BookingsViewModel>();

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PartnerPillHeader(),
                          const SizedBox(height: 6),
                          Text(
                            'Bookings',
                            style: AppTheme.dmSans(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ],
                      ),

                      // Filter Button with active indicator dot
                      Stack(
                        children: [
                          IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.inputBorder),
                              ),
                              child: const Icon(
                                Icons.tune_rounded,
                                color: AppColors.textCharcoal,
                                size: 20,
                              ),
                            ),
                            onPressed: () => _showFilterSheet(context, vm),
                          ),
                          if (vm.filter.isActive)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryOrange,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Segmented Control (List | Calendar)
                  Container(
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
                            onTap: () => vm.setViewMode(0),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: vm.viewMode == 0
                                    ? AppColors.softCreamCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'List',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: vm.viewMode == 0
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: vm.viewMode == 0
                                      ? AppColors.burntOrange
                                      : AppColors.mutedGray,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => vm.setViewMode(1),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: vm.viewMode == 1
                                    ? AppColors.softCreamCard
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Calendar',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: vm.viewMode == 1
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: vm.viewMode == 1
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

                  // Search Field (Only in List Mode)
                  if (vm.viewMode == 0) ...[
                    const SizedBox(height: 12),
                    Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            color: AppColors.burntOrange,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                color: AppColors.textCharcoal,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search booking ID or customer',
                                hintStyle: AppTheme.dmSans(
                                  fontSize: 13,
                                  color: AppColors.mutedGray,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                              onChanged: (val) => vm.setSearchQuery(val),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            IconButton(
                              icon: const Icon(Icons.close_rounded,
                                  size: 18, color: AppColors.mutedGray),
                              onPressed: () {
                                _searchController.clear();
                                vm.setSearchQuery('');
                              },
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // List Tabs Row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          _tabChip(vm, 0, 'Today (${vm.todayCount})'),
                          _tabChip(vm, 1, 'Upcoming (${vm.upcomingCount})'),
                          _tabChip(vm, 2, 'Completed (${vm.completedCount})'),
                          _tabChip(vm, 3, 'Cancelled (${vm.cancelledCount})'),
                          _tabChip(vm, 4, 'No-show (${vm.noShowCount})'),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Main View Content
            Expanded(
              child: vm.viewMode == 1
                  ? const BookingCalendarView()
                  : _buildListViewBody(context, vm),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabChip(BookingsViewModel vm, int index, String label) {
    final isSelected = vm.selectedListTab == index;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => vm.setSelectedListTab(index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.softCreamCard : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryOrange
                  : AppColors.inputBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? AppColors.burntOrange : AppColors.textCharcoal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListViewBody(BuildContext context, BookingsViewModel vm) {
    if (vm.state == ViewState.loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
        ),
      );
    }

    if (vm.state == ViewState.error) {
      return Center(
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
                'Failed to load bookings',
                style: AppTheme.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                vm.errorMessage ?? 'An error occurred while fetching bookings.',
                style: AppTheme.dmSans(
                  fontSize: 13,
                  color: AppColors.mutedGray,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Retry',
                onPressed: () => vm.refresh(),
              ),
            ],
          ),
        ),
      );
    }

    final bookings = vm.filteredListBookings;

    if (bookings.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 48,
                color: AppColors.mutedGray,
              ),
              const SizedBox(height: 12),
              Text(
                'No bookings found',
                style: AppTheme.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'There are no customer bookings matching the selected tab or filter.',
                style: AppTheme.dmSans(
                  fontSize: 13,
                  color: AppColors.mutedGray,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => vm.refresh(),
      color: AppColors.primaryOrange,
      backgroundColor: AppColors.white,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.only(left: 24, right: 24, top: 4, bottom: 80),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: BookingCard(
              booking: booking,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookingDetailScreen(
                      bookingId: booking.id,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
