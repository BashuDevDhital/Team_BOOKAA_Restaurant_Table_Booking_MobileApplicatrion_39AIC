import 'package:flutter/material.dart';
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
  final _priceController = TextEditingController();

  String? _nameError;
  String? _priceError;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    setState(() {
      _nameError = null;
      _priceError = null;
    });

    final nameStr = _nameController.text.trim();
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

    final error = await context.read<ProfileViewModel>().addMenuItem(nameStr, priceStr);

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
              'Add menu item',
              style: AppTheme.dmSans(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Set food or drink item name and price.',
              style: AppTheme.inter(
                fontSize: 13,
                color: AppColors.mutedGray,
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Item name',
              hint: 'e.g. Nepali Thali',
              controller: _nameController,
              errorText: _nameError,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Price (Rs.)',
              hint: 'e.g. 450',
              controller: _priceController,
              keyboardType: TextInputType.number,
              errorText: _priceError,
              onChanged: (_) {
                if (_priceError != null) setState(() => _priceError = null);
              },
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Add item',
              isLoading: _isLoading,
              onPressed: _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
