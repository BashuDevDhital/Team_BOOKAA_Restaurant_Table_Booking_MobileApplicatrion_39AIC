import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../model/partner/menu_models.dart';
import '../../../repository/menu_repository.dart';
import '../../../viewmodel/partner/menu_view_model.dart';
import '../../Authenciation/Partner/partner_models.dart';
import '../../Authenciation/Widgets/app_theme.dart';
import '../../Authenciation/Widgets/partner_widgets.dart';

class AddEditItemScreen extends StatefulWidget {
  final MenuItem? itemToEdit;

  const AddEditItemScreen({super.key, this.itemToEdit});

  @override
  State<AddEditItemScreen> createState() => _AddEditItemScreenState();
}

class _AddEditItemScreenState extends State<AddEditItemScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _prepTimeController;

  String? _imagePath;
  late String _categoryId;
  ItemAvailability _availability = ItemAvailability.available;
  String? _scheduleWindow;

  final List<MenuItemVariant> _variants = [];
  final List<MenuItemAddOn> _addOns = [];

  final ImagePicker _picker = ImagePicker();
  final List<String> _scheduleWindows = ['All Day', 'Breakfast', 'Lunch', 'Dinner'];

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;

    _nameController = TextEditingController(text: item?.name ?? '');
    _descController = TextEditingController(text: item?.description ?? '');
    _priceController =
        TextEditingController(text: item != null ? item.price.toString() : '250');
    _prepTimeController = TextEditingController(
        text: item != null ? item.prepTimeMinutes.toString() : '15');

    _imagePath = item?.imagePath;
    _availability = item?.availability ?? ItemAvailability.available;
    _scheduleWindow = item?.scheduleWindow ?? 'All Day';

    if (item != null) {
      _variants.addAll(item.variants);
      _addOns.addAll(item.addOns);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _prepTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (file != null) {
      setState(() {
        _imagePath = file.path;
      });
    }
  }

  void _addVariant() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Variant Option',
            style: AppTheme.dmSans(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: 'Variant Name',
              hint: 'e.g. Large / Jhol',
              controller: nameCtrl,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Price Delta (Rs.)',
              hint: 'e.g. 50',
              controller: priceCtrl,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: AppTheme.dmSans(color: AppColors.mutedGray)),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isNotEmpty) {
                setState(() {
                  _variants.add(MenuItemVariant(
                    name: name,
                    priceDelta: int.tryParse(priceCtrl.text.trim()) ?? 0,
                  ));
                });
              }
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: AppColors.textCharcoal,
            ),
            child: Text('Add', style: AppTheme.dmSans(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _addAddOn() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '50');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add Add-On Option',
            style: AppTheme.dmSans(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(
              label: 'Add-On Name',
              hint: 'e.g. Extra Cheese / Extra Shot',
              controller: nameCtrl,
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Add-On Price (Rs.)',
              hint: 'e.g. 60',
              controller: priceCtrl,
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel', style: AppTheme.dmSans(color: AppColors.mutedGray)),
          ),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isNotEmpty) {
                setState(() {
                  _addOns.add(MenuItemAddOn(
                    name: name,
                    price: int.tryParse(priceCtrl.text.trim()) ?? 0,
                  ));
                });
              }
              Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: AppColors.textCharcoal,
            ),
            child: Text('Add', style: AppTheme.dmSans(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _handleSave(MenuRepository repo) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Item name is required.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final price = int.tryParse(_priceController.text.trim()) ?? 0;
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Price must be greater than Rs. 0.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final newItem = MenuItem(
      id: widget.itemToEdit?.id ??
          'ITEM-${DateTime.now().millisecondsSinceEpoch}',
      categoryId: _categoryId,
      name: name,
      description: _descController.text.trim(),
      price: price,
      imagePath: _imagePath,
      prepTimeMinutes: int.tryParse(_prepTimeController.text.trim()) ?? 15,
      availability: _availability,
      variants: _variants,
      addOns: _addOns,
      scheduleWindow: _scheduleWindow == 'All Day' ? null : _scheduleWindow,
    );

    if (widget.itemToEdit != null) {
      await repo.updateItem(newItem);
    } else {
      await repo.addItem(newItem);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Menu item saved successfully!'),
          backgroundColor: AppColors.availabilityGreen,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<MenuRepository>();
    final categories = context.watch<MenuViewModel>().categories;

    if (categories.isNotEmpty && widget.itemToEdit == null) {
      _categoryId = categories.first.id;
    } else if (widget.itemToEdit != null) {
      _categoryId = widget.itemToEdit!.categoryId;
    }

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
                    widget.itemToEdit != null ? 'Edit Menu Item' : 'Add Item',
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
                    // Image Picker Box
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Center(
                        child: Container(
                          width: double.infinity,
                          height: 140,
                          decoration: BoxDecoration(
                            color: AppColors.softCreamCard,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.inputBorder),
                          ),
                          alignment: Alignment.center,
                          child: _imagePath != null &&
                                  File(_imagePath!).existsSync()
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.file(
                                    File(_imagePath!),
                                    width: double.infinity,
                                    height: 140,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 32,
                                      color: AppColors.burntOrange,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Upload Food Photo',
                                      style: AppTheme.dmSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.burntOrange,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    AppTextField(
                      label: 'Item Name *',
                      hint: 'e.g. Woodfired Margherita Pizza',
                      controller: _nameController,
                    ),

                    const SizedBox(height: 16),

                    AppTextField(
                      label: 'Description',
                      hint: 'Ingredients or taste description',
                      controller: _descController,
                    ),

                    const SizedBox(height: 16),

                    // Category Dropdown
                    Text(
                      'Category *',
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
                          value: _categoryId,
                          isExpanded: true,
                          style: AppTheme.dmSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textCharcoal,
                          ),
                          items: categories.map((cat) {
                            return DropdownMenuItem(
                              value: cat.id,
                              child: Text(cat.name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _categoryId = val);
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Price (Rs.) *',
                            hint: 'e.g. 750',
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Prep Time (Mins)',
                            hint: 'e.g. 15',
                            controller: _prepTimeController,
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Availability Segmented Choice
                    Text(
                      'Availability Status *',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Row(
                        children: ItemAvailability.values.map((state) {
                          final isSel = _availability == state;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _availability = state),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSel ? state.tint : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  state.label,
                                  style: AppTheme.dmSans(
                                    fontSize: 12,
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

                    const SizedBox(height: 20),

                    // Variants Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Variants Options',
                          style: AppTheme.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _addVariant,
                          icon: const Icon(Icons.add_circle_outline_rounded,
                              size: 16, color: AppColors.burntOrange),
                          label: Text(
                            'Add variant',
                            style: AppTheme.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                        ),
                      ],
                    ),

                    ..._variants.map((v) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.inputBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${v.name} (+Rs. ${v.priceDelta})',
                                  style: AppTheme.dmSans(
                                      fontWeight: FontWeight.w600)),
                              IconButton(
                                icon: const Icon(Icons.close_rounded,
                                    size: 16, color: AppColors.errorRed),
                                onPressed: () =>
                                    setState(() => _variants.remove(v)),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 16),

                    // Add-ons Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Add-on Options',
                          style: AppTheme.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _addAddOn,
                          icon: const Icon(Icons.add_circle_outline_rounded,
                              size: 16, color: AppColors.burntOrange),
                          label: Text(
                            'Add add-on',
                            style: AppTheme.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                        ),
                      ],
                    ),

                    ..._addOns.map((a) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.inputBorder),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${a.name} (+Rs. ${a.price})',
                                  style: AppTheme.dmSans(
                                      fontWeight: FontWeight.w600)),
                              IconButton(
                                icon: const Icon(Icons.close_rounded,
                                    size: 16, color: AppColors.errorRed),
                                onPressed: () =>
                                    setState(() => _addOns.remove(a)),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 18),

                    // Schedule Window
                    Text(
                      'Serving Schedule Window (Optional)',
                      style: AppTheme.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Wrap(
                      spacing: 8,
                      children: _scheduleWindows.map((sw) {
                        final isSel = _scheduleWindow == sw;
                        return ChoiceChip(
                          selected: isSel,
                          label: Text(sw),
                          labelStyle: AppTheme.dmSans(
                            fontSize: 12,
                            fontWeight:
                                isSel ? FontWeight.w700 : FontWeight.w500,
                            color: isSel
                                ? AppColors.textCharcoal
                                : AppColors.textCharcoal,
                          ),
                          selectedColor: AppColors.primaryOrange,
                          backgroundColor: AppColors.white,
                          onSelected: (_) => setState(() => _scheduleWindow = sw),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 32),

                    PrimaryButton(
                      label: 'Save menu item',
                      onPressed: () => _handleSave(repo),
                    ),

                    if (widget.itemToEdit != null) ...[
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton.icon(
                          onPressed: () async {
                            await repo.deleteItem(widget.itemToEdit!.id);
                            if (mounted) Navigator.pop(context);
                          },
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: AppColors.errorRed, size: 18),
                          label: Text(
                            'Delete item',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.errorRed,
                            ),
                          ),
                        ),
                      ),
                    ],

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
