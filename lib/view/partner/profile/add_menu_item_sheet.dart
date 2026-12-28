import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../viewmodel/partner/profile_view_model.dart';

class AddMenuItemSheet extends StatefulWidget {
  const AddMenuItemSheet({super.key});

  @override
  State<AddMenuItemSheet> createState() => _AddMenuItemSheetState();
}

class _AddMenuItemSheetState extends State<AddMenuItemSheet> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  final ImagePicker _picker = ImagePicker();
  String? _photoPath;
  bool _isChefSpecial = true;

  String? _nameError;
  String? _priceError;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickDishPhoto() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        setState(() {
          _photoPath = image.path;
        });
      }
    } catch (_) {}
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _nameError = null;
      _priceError = null;
    });

    final nameStr = _nameController.text.trim();
    final descriptionStr = _descriptionController.text.trim();
    final priceStr = _priceController.text.trim();

    if (nameStr.isEmpty) {
      setState(() => _nameError = 'Item name is required');
      return;
    }

    if (priceStr.isEmpty) {
      setState(() => _priceError = 'Price is required');
      return;
    }
    final priceVal = int.tryParse(priceStr);
    if (priceVal == null || priceVal <= 0) {
      setState(() => _priceError = 'Enter a valid price greater than Rs. 0');
      return;
    }

    setState(() => _isLoading = true);

    final error = await context.read<ProfileViewModel>().addMenuItem(
          nameStr,
          priceStr,
          descriptionStr: descriptionStr,
          photoPath: _photoPath,
          isChefSpecial: _isChefSpecial,
        );

    if (!mounted) return;

    if (error != null) {
      setState(() {
        _isLoading = false;
        if (error.contains('Price')) {
          _priceError = error;
        } else {
          _nameError = error;
        }
      });
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.inputBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Add Menu & Special Dish',
              style: AppTheme.dmSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add item photo, name, description and mark as Chef Special.',
              style: AppTheme.inter(
                fontSize: 13,
                color: AppColors.mutedGray,
              ),
            ),
            const SizedBox(height: 20),

            // --- Dish Photo Picker ---
            Text(
              'Dish Photo (Chef Special)',
              style: AppTheme.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDishPhoto,
              child: Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.burntOrange,
                    width: 1.5,
                  ),
                ),
                child: _photoPath != null && _photoPath!.isNotEmpty
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: _photoPath!.startsWith('http')
                                ? Image.network(_photoPath!, fit: BoxFit.cover)
                                : Image.file(File(_photoPath!), fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_photo_alternate_rounded,
                            color: AppColors.burntOrange,
                            size: 32,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Upload Dish Photo from Gallery',
                            style: AppTheme.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 18),
            AppTextField(
              label: 'Dish / Item name',
              hint: 'e.g. Special Truffle Tagliatelle',
              controller: _nameController,
              errorText: _nameError,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Description / Ingredients',
              hint: 'e.g. Handmade pasta, fresh black truffle & parmesan',
              controller: _descriptionController,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Price (Rs.)',
              hint: 'e.g. 650',
              controller: _priceController,
              keyboardType: TextInputType.number,
              errorText: _priceError,
              onChanged: (_) {
                if (_priceError != null) setState(() => _priceError = null);
              },
            ),
            const SizedBox(height: 16),

            // --- Chef's Special Toggle ---
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                title: Text(
                  'Mark as Chef\'s Special',
                  style: AppTheme.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textCharcoal,
                  ),
                ),
                subtitle: Text(
                  'Displays dish photo card in "Chef\'s specials" section on Explore Page',
                  style: AppTheme.inter(
                    fontSize: 12,
                    color: AppColors.mutedGray,
                  ),
                ),
                activeColor: AppColors.burntOrange,
                value: _isChefSpecial,
                onChanged: (val) {
                  setState(() {
                    _isChefSpecial = val;
                  });
                },
              ),
            ),

            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Add Special Item',
              isLoading: _isLoading,
              onPressed: _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
