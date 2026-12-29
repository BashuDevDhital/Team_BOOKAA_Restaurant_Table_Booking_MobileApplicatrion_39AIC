import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../../../app_theme.dart';

class PreOrderItemSelection {
  final String id;
  final String name;
  final String description;
  final int price;
  final String? photoPath;

  PreOrderItemSelection({
    required this.id,
    required this.name,
    this.description = '',
    required this.price,
    this.photoPath,
  });
}

class PreOrderFoodSheet extends StatefulWidget {
  final String restaurantId;
  final String restaurantName;
  final Function(List<Map<String, dynamic>> selectedItems, double totalAmount) onConfirmBooking;

  const PreOrderFoodSheet({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
    required this.onConfirmBooking,
  });

  @override
  State<PreOrderFoodSheet> createState() => _PreOrderFoodSheetState();
}

class _PreOrderFoodSheetState extends State<PreOrderFoodSheet> {
  final Map<String, int> _quantities = {};
  List<PreOrderItemSelection> _menuItems = [];
  bool _loading = true;

  final List<PreOrderItemSelection> _defaultMenu = [
    PreOrderItemSelection(
      id: 'dm1',
      name: 'Special Thakali Thali Set',
      description: 'Local rice, mutton curry, lentil, ghee & pickles',
      price: 650,
    ),
    PreOrderItemSelection(
      id: 'dm2',
      name: 'Steamed Chicken Momo',
      description: 'Handmade dumplings with spicy tomato chutney',
      price: 250,
    ),
    PreOrderItemSelection(
      id: 'dm3',
      name: 'Chicken Sekuwa Platter',
      description: 'Charcoal grilled marinated chicken skewers',
      price: 450,
    ),
    PreOrderItemSelection(
      id: 'dm4',
      name: 'Woodfired Margherita Pizza',
      description: 'San Marzano tomatoes, fresh mozzarella & basil',
      price: 750,
    ),
    PreOrderItemSelection(
      id: 'dm5',
      name: 'Iced Coffee Latte',
      description: 'Freshly brewed espresso over cold milk & ice',
      price: 320,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fetchMenu();
  }

  Future<void> _fetchMenu() async {
    try {
      if (widget.restaurantId.isNotEmpty) {
        final snapshot = await FirebaseFirestore.instance
            .collection('restaurants')
            .doc(widget.restaurantId)
            .collection('menu')
            .get();

        if (snapshot.docs.isNotEmpty) {
          final items = snapshot.docs.map((doc) {
            final data = doc.data();
            return PreOrderItemSelection(
              id: doc.id,
              name: data['name'] as String? ?? 'Menu Item',
              description: data['description'] as String? ?? '',
              price: (data['price'] as num?)?.toInt() ?? 250,
              photoPath: data['photoPath'] as String?,
            );
          }).toList();

          if (mounted) {
            setState(() {
              _menuItems = items;
              _loading = false;
            });
            return;
          }
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _menuItems = _defaultMenu;
        _loading = false;
      });
    }
  }

  double get _totalAmount {
    double total = 0;
    for (final item in _menuItems) {
      final qty = _quantities[item.id] ?? 0;
      total += item.price * qty;
    }
    return total;
  }

  int get _totalItemsCount {
    int count = 0;
    for (final qty in _quantities.values) {
      count += qty;
    }
    return count;
  }

  List<Map<String, dynamic>> _getSelectedItemsList() {
    final List<Map<String, dynamic>> result = [];
    for (final item in _menuItems) {
      final qty = _quantities[item.id] ?? 0;
      if (qty > 0) {
        result.add({
          'id': item.id,
          'name': item.name,
          'quantity': qty,
          'unitPrice': item.price.toDouble(),
          'totalPrice': (item.price * qty).toDouble(),
        });
      }
    }
    return result;
  }

  void _confirm(bool includePreOrders) {
    Navigator.pop(context);
    if (includePreOrders) {
      widget.onConfirmBooking(_getSelectedItemsList(), _totalAmount);
    } else {
      widget.onConfirmBooking([], 0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = _totalItemsCount;
    final total = _totalAmount;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.inputBorder,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Pre-order Food',
                          style: AppTheme.dmSans(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.burntOrange.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Optional',
                            style: AppTheme.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Have your meal ready upon arrival at ${widget.restaurantName}',
                      style: AppTheme.inter(
                        fontSize: 12,
                        color: AppColors.mutedGray,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: AppColors.textCharcoal),
                  onPressed: () => _confirm(false),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.inputBorder, height: 20),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryOrange),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    itemCount: _menuItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = _menuItems[index];
                      final qty = _quantities[item.id] ?? 0;

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: qty > 0 ? AppColors.primaryOrange : AppColors.inputBorder,
                            width: qty > 0 ? 1.5 : 1.0,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: AppTheme.dmSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  if (item.description.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item.description,
                                      style: AppTheme.inter(
                                        fontSize: 12,
                                        color: AppColors.mutedGray,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                  const SizedBox(height: 6),
                                  Text(
                                    'Rs. ${item.price}',
                                    style: AppTheme.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.burntOrange,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.bgCream,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.inputBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.remove_rounded, size: 18),
                                    onPressed: qty > 0
                                        ? () {
                                            setState(() {
                                              _quantities[item.id] = qty - 1;
                                            });
                                          }
                                        : null,
                                  ),
                                  Text(
                                    '$qty',
                                    style: AppTheme.dmSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  IconButton(
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.add_rounded, size: 18, color: AppColors.burntOrange),
                                    onPressed: () {
                                      setState(() {
                                        _quantities[item.id] = qty + 1;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.inputBorder)),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selectedCount > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pre-order Total ($selectedCount items):',
                          style: AppTheme.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedGray,
                          ),
                        ),
                        Text(
                          'Rs. ${total.toInt()}',
                          style: AppTheme.dmSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.burntOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _confirm(false),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textCharcoal,
                            side: const BorderSide(color: AppColors.inputBorder),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            'Skip Pre-order',
                            style: AppTheme.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _confirm(selectedCount > 0),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryOrange,
                            foregroundColor: AppColors.textCharcoal,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            selectedCount > 0
                                ? 'Confirm Booking (${selectedCount})'
                                : 'Confirm Booking',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
