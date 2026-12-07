import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/menu_models.dart';
import '../../../repository/menu_repository.dart';
import '../../../viewmodel/partner/menu_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';
import 'add_edit_item_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MenuViewModel>(
      create: (context) => MenuViewModel(
        repository: context.read<MenuRepository>(),
      ),
      child: const _MenuScreenContent(),
    );
  }
}

class _MenuScreenContent extends StatefulWidget {
  const _MenuScreenContent();

  @override
  State<_MenuScreenContent> createState() => __MenuScreenContentState();
}

class __MenuScreenContentState extends State<_MenuScreenContent> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCategoryManagementSheet(BuildContext context, MenuViewModel vm) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategoryManagementSheet(vm: vm),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MenuViewModel>();

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: AppColors.textCharcoal,
        elevation: 2,
        icon: const Icon(Icons.add_rounded, color: AppColors.textCharcoal),
        label: Text(
          'Add item',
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
              builder: (context) => const AddEditItemScreen(),
            ),
          );
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar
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
                    'Menu Management',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.grid_view_rounded,
                            color: AppColors.burntOrange, size: 20),
                        onPressed: () => _showCategoryManagementSheet(context, vm),
                      ),
                      const PartnerPillHeader(),
                    ],
                  ),
                ],
              ),
            ),

            // Search Bar & Categories Scroll
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                children: [
                  // Search Input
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
                              hintText: 'Search menu item',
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

                  // Horizontal Category Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: [
                        _categoryChip(vm, 'all', 'All (${vm.countForCategory('all')})'),
                        ...vm.categories.map((cat) {
                          final count = vm.countForCategory(cat.id);
                          return _categoryChip(vm, cat.id, '${cat.name} ($count)');
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // Main Menu List View
            Expanded(
              child: _buildItemList(context, vm),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(MenuViewModel vm, String val, String label) {
    final isSel = vm.selectedCategoryId == val;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: () => vm.setSelectedCategory(val),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSel ? AppColors.softCreamCard : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSel ? AppColors.primaryOrange : AppColors.inputBorder,
              width: isSel ? 1.5 : 1,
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

  Widget _buildItemList(BuildContext context, MenuViewModel vm) {
    final items = vm.filteredItems;

    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.restaurant_menu_outlined,
                  size: 48, color: AppColors.mutedGray),
              const SizedBox(height: 12),
              Text(
                'No menu items found',
                style: AppTheme.dmSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(left: 24, right: 24, top: 4, bottom: 80),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PartnerCardContainer(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Item Photo / Icon Placeholder
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.softCreamCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      clipBehavior: Clip.antiAlias,
                      alignment: Alignment.center,
                      child: item.imagePath != null &&
                              File(item.imagePath!).existsSync()
                          ? Image.file(
                              File(item.imagePath!),
                              width: 54,
                              height: 54,
                              fit: BoxFit.cover,
                            )
                          : const Icon(
                              Icons.fastfood_rounded,
                              color: AppColors.burntOrange,
                              size: 24,
                            ),
                    ),

                    const SizedBox(width: 12),

                    // Item Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: AppTheme.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.edit_outlined,
                                    size: 18, color: AppColors.burntOrange),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddEditItemScreen(
                                        itemToEdit: item,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          Text(
                            formatPrice(item.price),
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.prepTimeMinutes} mins prep${item.scheduleWindow != null ? " • ${item.scheduleWindow}" : ""}',
                            style: AppTheme.dmSans(
                              fontSize: 11,
                              color: AppColors.mutedGray,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // One-tap Segmented Availability Control
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: AppColors.bgCream,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Row(
                    children: ItemAvailability.values.map((state) {
                      final isSel = item.availability == state;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => vm.setAvailability(item.id, state),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSel ? state.tint : Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              state.label,
                              style: AppTheme.dmSans(
                                fontSize: 11,
                                fontWeight: isSel
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: isSel
                                    ? state.color
                                    : AppColors.textCharcoal,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CategoryManagementSheet extends StatefulWidget {
  final MenuViewModel vm;

  const _CategoryManagementSheet({required this.vm});

  @override
  State<_CategoryManagementSheet> createState() =>
      __CategoryManagementSheetState();
}

class __CategoryManagementSheetState extends State<_CategoryManagementSheet> {
  final _addCategoryController = TextEditingController();

  @override
  void dispose() {
    _addCategoryController.dispose();
    super.dispose();
  }

  void _handleAddCategory() {
    final name = _addCategoryController.text.trim();
    if (name.isEmpty) return;

    widget.vm.addCategory(name);
    _addCategoryController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.vm.categories;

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
            'Manage Menu Categories',
            style: AppTheme.dmSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 16),

          ...categories.map((cat) {
            final itemCount = widget.vm.countForCategory(cat.id);

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.drag_indicator_rounded,
                      color: AppColors.mutedGray, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cat.name,
                          style: AppTheme.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        Text(
                          '$itemCount item${itemCount == 1 ? "" : "s"}',
                          style: AppTheme.dmSans(
                            fontSize: 12,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: AppColors.errorRed, size: 20),
                    onPressed: () {
                      if (itemCount > 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Cannot delete "${cat.name}" while it contains $itemCount item(s). Move or delete items first.'),
                            backgroundColor: AppColors.errorRed,
                          ),
                        );
                      } else {
                        widget.vm.deleteCategory(cat.id);
                      }
                    },
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'Add Category',
                  hint: 'Category name',
                  controller: _addCategoryController,
                ),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(top: 26),
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _handleAddCategory,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryOrange,
                      foregroundColor: AppColors.textCharcoal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Add',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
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
