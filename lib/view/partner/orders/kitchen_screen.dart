import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/order_models.dart';
import '../../../repository/order_repository.dart';
import '../../../viewmodel/partner/kitchen_view_model.dart';
import '../../../viewmodel/partner/orders_view_model.dart';
import '../../Authenciation/Widgets/app_theme.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<KitchenViewModel>(
      create: (context) => KitchenViewModel(
        repository: context.read<OrderRepository>(),
      ),
      child: const _KitchenScreenContent(),
    );
  }
}

class _KitchenScreenContent extends StatefulWidget {
  const _KitchenScreenContent();

  @override
  State<_KitchenScreenContent> createState() => __KitchenScreenContentState();
}

class __KitchenScreenContentState extends State<_KitchenScreenContent> {
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    // Rebuild every 30 seconds to update live timer counters
    _clockTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _confirmLeaveKitchen(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF2A2826),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Leave Kitchen View?',
          style: AppTheme.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        content: Text(
          'Are you sure you want to exit the Kitchen Display System board?',
          style: AppTheme.dmSans(
            fontSize: 14,
            color: const Color(0xFF9E988E),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Stay',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF9E988E),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext); // Close dialog
              Navigator.pop(context); // Leave kitchen view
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
              'Exit Board',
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
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<KitchenViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFF1F1D1A), // Dark mode background
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _confirmLeaveKitchen(context),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white, size: 18),
                    label: Text(
                      'Leave kitchen view',
                      style: AppTheme.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF423E3A)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'KITCHEN BOARD',
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textCharcoal,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Tab Switcher Row (Incoming | Preparing | Ready)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2826),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _kitchenTab(
                        vm, 0, 'Incoming (${vm.incomingCount})', AppColors.primaryOrange),
                    _kitchenTab(
                        vm, 1, 'Preparing (${vm.preparingCount})', AppColors.amberText),
                    _kitchenTab(
                        vm, 2, 'Ready (${vm.readyCount})', AppColors.availabilityGreen),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Orders Board Content
            Expanded(
              child: _buildKitchenBody(context, vm),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kitchenTab(
      KitchenViewModel vm, int index, String label, Color accentColor) {
    final isSelected = vm.selectedKitchenTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => vm.setKitchenTab(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? accentColor : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: AppTheme.dmSans(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? AppColors.textCharcoal : const Color(0xFF9E988E),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKitchenBody(BuildContext context, KitchenViewModel vm) {
    if (vm.state == ViewState.loading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryOrange),
        ),
      );
    }

    final orders = vm.activeKitchenOrders;

    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.soup_kitchen_outlined,
              size: 56,
              color: Color(0xFF423E3A),
            ),
            const SizedBox(height: 12),
            Text(
              'No orders in this station',
              style: AppTheme.dmSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Orders will appear here as soon as they are placed.',
              style: AppTheme.dmSans(
                fontSize: 13,
                color: const Color(0xFF9E988E),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _KitchenOrderCard(
            order: order,
            tabIndex: vm.selectedKitchenTab,
            onAction: () async {
              if (vm.selectedKitchenTab == 0) {
                await vm.startPreparing(order.id);
              } else if (vm.selectedKitchenTab == 1) {
                await vm.markReady(order.id);
              } else if (vm.selectedKitchenTab == 2) {
                await vm.markServed(order.id);
              }
            },
          ),
        );
      },
    );
  }
}

class _KitchenOrderCard extends StatelessWidget {
  final Order order;
  final int tabIndex;
  final VoidCallback onAction;

  const _KitchenOrderCard({
    required this.order,
    required this.tabIndex,
    required this.onAction,
  });

  String _getElapsedTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return '< 1m elapsed';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m elapsed';
    return '${diff.inHours}h ${diff.inMinutes % 60}m elapsed';
  }

  Color _getUrgencyColor() {
    // Check requested serving time urgency
    final timeStr = order.requestedServingTimeStr;
    if (timeStr != null) {
      // Mock due check: e.g. amber if due soon
      return AppColors.amberText;
    }
    return const Color(0xFF9E988E);
  }

  @override
  Widget build(BuildContext context) {
    final refTime = order.acceptedAt ?? order.createdAt;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2826), // Dark Card
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF423E3A)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Big Order ID, Table Name, Elapsed Timer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.id,
                    style: AppTheme.dmSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    '${order.tableName} • ${order.guests} guests',
                    style: AppTheme.dmSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryOrange,
                    ),
                  ),
                ],
              ),

              // Elapsed Time Timer Badge
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1D1A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF423E3A)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined,
                        size: 14, color: AppColors.amberText),
                    const SizedBox(width: 4),
                    Text(
                      _getElapsedTime(refTime),
                      style: AppTheme.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.amberText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Requested Serving Time Row
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 16, color: Colors.white70),
              const SizedBox(width: 6),
              Text(
                'Serving: ${order.requestedServingTimeStr ?? order.requestedServingType.label}',
                style: AppTheme.dmSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _getUrgencyColor(),
                ),
              ),
            ],
          ),

          const Divider(height: 24, color: Color(0xFF423E3A)),

          // Items List in LARGE fonts for Kitchen readability
          ...order.items.map((item) {
            final hasAllergyNote = item.specialInstructions != null &&
                item.specialInstructions!.toLowerCase().contains('allergy');

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${item.quantity}x',
                          style: AppTheme.dmSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: AppTheme.dmSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            if (item.variant != null)
                              Text(
                                'Variant: ${item.variant}',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  color: const Color(0xFF9E988E),
                                ),
                              ),
                            if (item.addOns.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                children: item.addOns.map((a) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1F1D1A),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: const Color(0xFF423E3A)),
                                    ),
                                    child: Text(
                                      '+ $a',
                                      style: AppTheme.dmSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryOrange,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Special Instructions / Allergy Box
                  if (item.specialInstructions != null &&
                      item.specialInstructions!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: hasAllergyNote
                            ? AppColors.errorRed.withValues(alpha: 0.2)
                            : AppColors.amberBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: hasAllergyNote
                              ? AppColors.errorRed
                              : AppColors.amberText,
                          width: hasAllergyNote ? 2 : 1,
                        ),
                      ),
                      child: Text(
                        'KITCHEN NOTE: ${item.specialInstructions}',
                        style: AppTheme.dmSans(
                          fontSize: 13,
                          fontWeight: hasAllergyNote
                              ? FontWeight.w900
                              : FontWeight.w700,
                          color: hasAllergyNote
                              ? AppColors.errorRed
                              : AppColors.amberText,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),

          const SizedBox(height: 12),

          // Primary Kitchen Action Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: tabIndex == 0
                    ? AppColors.primaryOrange
                    : tabIndex == 1
                        ? AppColors.amberText
                        : AppColors.availabilityGreen,
                foregroundColor: tabIndex == 1 ? Colors.white : AppColors.textCharcoal,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                tabIndex == 0
                    ? 'Start preparing'
                    : tabIndex == 1
                        ? 'Mark ready'
                        : 'Mark served',
                style: AppTheme.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: tabIndex == 1 ? Colors.white : AppColors.textCharcoal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
