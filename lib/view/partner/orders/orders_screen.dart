import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/order_models.dart';
import '../../../repository/order_repository.dart';
import '../../../viewmodel/partner/orders_view_model.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';
import 'kitchen_screen.dart';
import 'order_detail_screen.dart';
import 'order_widgets.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<OrdersViewModel>(
      create: (context) => OrdersViewModel(
        repository: context.read<OrderRepository>(),
      ),
      child: const _OrdersScreenContent(),
    );
  }
}

class _OrdersScreenContent extends StatefulWidget {
  const _OrdersScreenContent();

  @override
  State<_OrdersScreenContent> createState() => __OrdersScreenContentState();
}

class __OrdersScreenContentState extends State<_OrdersScreenContent> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showFilterSheet(BuildContext context, OrdersViewModel vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => OrderFilterSheet(
        initialFilter: vm.filter,
        onApply: (filter) => vm.applyFilter(filter),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrdersViewModel>();

    // Check new incoming order event for floating alert banner
    final newEventOrder = vm.latestNewOrderEvent;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Top Header Row
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
                                'Orders',
                                style: AppTheme.dmSans(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                            ],
                          ),

                          // Top Right Buttons (Kitchen View + Filter)
                          Row(
                            children: [
                              // Kitchen View Button
                              IconButton(
                                icon: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.darkCard,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.soup_kitchen_rounded,
                                    color: AppColors.primaryOrange,
                                    size: 20,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const KitchenScreen(),
                                    ),
                                  );
                                },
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
                                        border: Border.all(
                                            color: AppColors.inputBorder),
                                      ),
                                      child: const Icon(
                                        Icons.tune_rounded,
                                        color: AppColors.textCharcoal,
                                        size: 20,
                                      ),
                                    ),
                                    onPressed: () =>
                                        _showFilterSheet(context, vm),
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
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Floating Banner for Live New Order Event
                      if (newEventOrder != null) ...[
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryOrange,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryOrange
                                    .withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.notifications_active_rounded,
                                color: AppColors.textCharcoal,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'NEW ORDER RECEIVED!',
                                      style: AppTheme.dmSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textCharcoal,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    Text(
                                      '${newEventOrder.id} • ${newEventOrder.customerName} (${newEventOrder.tableName})',
                                      style: AppTheme.dmSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textCharcoal,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  vm.consumeNewOrderEvent();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => OrderDetailScreen(
                                        orderId: newEventOrder.id,
                                      ),
                                    ),
                                  );
                                },
                                child: Text(
                                  'VIEW',
                                  style: AppTheme.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Summary Strip
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.softCreamCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.inputBorder),
                        ),
                        child: Text(
                          '${vm.newCount} new  •  ${vm.preparingCount} preparing  •  ${vm.readyCount} ready',
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.burntOrange,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Search Field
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
                                  hintText:
                                      'Search order ID, customer or booking',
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

                      // Status Tabs Row
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: [
                            _statusTab(vm, OrderStatus.newOrder),
                            _statusTab(vm, OrderStatus.accepted),
                            _statusTab(vm, OrderStatus.preparing),
                            _statusTab(vm, OrderStatus.ready),
                            _statusTab(vm, OrderStatus.completed),
                            _statusTab(vm, OrderStatus.cancelled),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Content Body according to ViewState
                Expanded(
                  child: _buildBody(context, vm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusTab(OrdersViewModel vm, OrderStatus tabStatus) {
    final isSelected = vm.selectedTabStatus == tabStatus;
    final count = vm.countForStatusTab(tabStatus);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => vm.setSelectedTabStatus(tabStatus),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? tabStatus.color : tabStatus.tint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? tabStatus.color : AppColors.inputBorder,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Text(
            '${tabStatus == OrderStatus.completed ? "Completed" : tabStatus.label} ($count)',
            style: AppTheme.dmSans(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: isSelected ? Colors.white : tabStatus.color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, OrdersViewModel vm) {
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
                'Failed to load orders',
                style: AppTheme.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                vm.errorMessage ?? 'An error occurred while fetching orders.',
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

    final orders = vm.filteredOrders;

    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: AppColors.mutedGray,
              ),
              const SizedBox(height: 12),
              Text(
                'No orders found',
                style: AppTheme.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'There are no orders matching the selected status or filters.',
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
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OrderCard(
              order: order,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderDetailScreen(
                      orderId: order.id,
                    ),
                  ),
                );
              },
              onAccept: () async {
                final success = await vm.acceptOrder(order.id);
                if (context.mounted && success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Order ${order.id} accepted!'),
                      backgroundColor: AppColors.availabilityGreen,
                    ),
                  );
                }
              },
              onReject: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => ReasonSheet(
                    title: 'Reject Order ${order.id}',
                    onConfirm: (reason) async {
                      final success = await vm.rejectOrder(order.id, reason);
                      if (context.mounted && success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Order ${order.id} rejected.'),
                            backgroundColor: AppColors.darkCard,
                          ),
                        );
                      }
                    },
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
