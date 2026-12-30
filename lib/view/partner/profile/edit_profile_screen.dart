import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../model/partner/restaurant_account.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _cuisineController;
  late TextEditingController _addressController;
  late TextEditingController _contactController;
  late TextEditingController _taglineController;
  late TextEditingController _descriptionController;
  late TextEditingController _specialityController;

  late TimeOfDay _opensAt;
  late TimeOfDay _closesAt;
  late List<String> _photos;
  late String _selectedCategory;

  final ImagePicker _picker = ImagePicker();

  String? _nameError;
  String? _addressError;
  String? _contactError;
  String? _hoursError;

  @override
  void initState() {
    super.initState();
    final account = context.read<PartnerAuthViewModel>().currentAccount;
    _nameController = TextEditingController(text: account?.name ?? '');
    _selectedCategory = account?.category ?? 'Fine Dining';
    _cuisineController = TextEditingController(text: account?.cuisine ?? 'FRENCH · BISTRO');
    _addressController = TextEditingController(text: account?.address ?? '');
    _contactController = TextEditingController(text: account?.contact ?? '');
    _taglineController = TextEditingController(text: account?.tagline ?? '');
    _descriptionController = TextEditingController(text: account?.description ?? '');
    _specialityController = TextEditingController(text: account?.speciality ?? '');
    _opensAt = account?.opensAt ?? const TimeOfDay(hour: 10, minute: 0);
    _closesAt = account?.closesAt ?? const TimeOfDay(hour: 22, minute: 0);
    _photos = List<String>.from(account?.photos ?? []);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cuisineController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    _taglineController.dispose();
    _descriptionController.dispose();
    _specialityController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    try {
      final List<XFile> pickedList = await _picker.pickMultiImage();
      if (pickedList.isNotEmpty) {
        setState(() {
          for (final xfile in pickedList) {
            if (!_photos.contains(xfile.path)) {
              _photos.add(xfile.path);
            }
          }
        });
      }
    } catch (_) {
      try {
        final XFile? single = await _picker.pickImage(source: ImageSource.gallery);
        if (single != null && !_photos.contains(single.path)) {
          setState(() {
            _photos.add(single.path);
          });
        }
      } catch (_) {}
    }
  }

  void _removePhoto(int index) {
    setState(() {
      _photos.removeAt(index);
    });
  }

  Future<void> _selectOpensTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _opensAt,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryOrange,
              onPrimary: AppColors.textCharcoal,
              onSurface: AppColors.textCharcoal,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _opensAt = picked;
        _hoursError = null;
      });
    }
  }

  Future<void> _selectClosesTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _closesAt,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryOrange,
              onPrimary: AppColors.textCharcoal,
              onSurface: AppColors.textCharcoal,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _closesAt = picked;
        _hoursError = null;
      });
    }
  }

  Future<void> _handleSave() async {
    final vm = context.read<PartnerAuthViewModel>();
    vm.clearError();

    final name = _nameController.text;
    final address = _addressController.text;
    final contact = _contactController.text;

    setState(() {
      _nameError = vm.validateName(name);
      _addressError = vm.validateAddress(address);
      _contactError = vm.validateContact(contact);
      _hoursError = vm.validateOpeningHours(_opensAt, _closesAt);
    });

    if (_nameError != null ||
        _addressError != null ||
        _contactError != null ||
        _hoursError != null) {
      return;
    }

    final success = await vm.updateAccount(
      name: name,
      category: _selectedCategory,
      cuisine: _cuisineController.text.trim(),
      address: address,
      contact: contact,
      opensAt: _opensAt,
      closesAt: _closesAt,
      tagline: _taglineController.text.trim(),
      description: _descriptionController.text.trim(),
      speciality: _specialityController.text.trim(),
      photoPath: _photos.isNotEmpty ? _photos.first : null,
      photos: _photos,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PartnerAuthViewModel>();
    final isLoading = vm.loading;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.textCharcoal,
                    size: 22,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Edit Restaurant Details',
                      style: AppTheme.dmSans(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Update photos and details visible to customers on the Explore page.',
                      style: AppTheme.inter(
                        fontSize: 14,
                        color: AppColors.mutedGray,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (vm.error != null && vm.error!.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.errorRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.errorRed, width: 1),
                        ),
                        child: Text(
                          vm.error!,
                          style: AppTheme.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.errorRed,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // --- 1. Restaurant Category Selection ---
                    Text(
                      'Restaurant Category (Home Page Mood)',
                      style: AppTheme.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Select one category so customers can filter your restaurant on the Home Page.',
                      style: AppTheme.inter(
                        fontSize: 12,
                        color: AppColors.mutedGray,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 10,
                      children: restaurantCategories.map((cat) {
                        final isSelected = _selectedCategory == cat;
                        return ChoiceChip(
                          label: Text(
                            cat,
                            style: AppTheme.inter(
                              fontSize: 13,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? Colors.white : AppColors.textCharcoal,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.burntOrange,
                          backgroundColor: AppColors.white,
                          side: BorderSide(
                            color: isSelected ? AppColors.burntOrange : AppColors.inputBorder,
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedCategory = cat;
                              });
                            }
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 24),

                    // --- 2. Restaurant Gallery Photos Section ---
                    Text(
                      'Restaurant Photos (Sliding Banner)',
                      style: AppTheme.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upload 4-6 photos from gallery to display on the Customer Explore slider.',
                      style: AppTheme.inter(
                        fontSize: 12,
                        color: AppColors.mutedGray,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 110,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _photos.length + 1,
                        separatorBuilder: (context, index) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return GestureDetector(
                              onTap: _pickPhotos,
                              child: Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.burntOrange,
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.add_a_photo_rounded,
                                      color: AppColors.burntOrange,
                                      size: 26,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Add Photos',
                                      style: AppTheme.inter(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.burntOrange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          final photoIndex = index - 1;
                          final isMainCover = photoIndex == 0;
                          final photoPath = _photos[photoIndex];
                          final isNetwork = photoPath.startsWith('http://') || photoPath.startsWith('https://');
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: isNetwork
                                    ? Image.network(
                                        photoPath,
                                        width: 110,
                                        height: 110,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 110,
                                          height: 110,
                                          color: AppColors.softCreamCard,
                                          child: const Icon(Icons.restaurant, color: AppColors.burntOrange),
                                        ),
                                      )
                                    : Image.file(
                                        File(photoPath),
                                        width: 110,
                                        height: 110,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 110,
                                          height: 110,
                                          color: AppColors.softCreamCard,
                                          child: const Icon(Icons.restaurant, color: AppColors.burntOrange),
                                        ),
                                      ),
                              ),
                              Positioned(
                                bottom: 6,
                                left: 6,
                                right: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isMainCover
                                        ? AppColors.primaryOrange
                                        : Colors.black.withValues(alpha: 0.75),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    isMainCover ? 'MAIN COVER' : 'SLIDE #${photoIndex + 1}',
                                    style: AppTheme.inter(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 6,
                                right: 6,
                                child: GestureDetector(
                                  onTap: () => _removePhoto(photoIndex),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.7),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 24),

                    // --- 3. Restaurant Basic Info ---
                    AppTextField(
                      label: 'Restaurant name',
                      hint: 'e.g. The Rosemary Kitchen',
                      controller: _nameController,
                      errorText: _nameError,
                      onChanged: (_) {
                        if (_nameError != null) {
                          setState(() => _nameError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Cuisine / Tag',
                      hint: 'e.g. FRENCH · BISTRO or ITALIAN · CASUAL DINING',
                      controller: _cuisineController,
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Restaurant address',
                      hint: 'e.g. 9 Hill Street, Old Quarter',
                      controller: _addressController,
                      errorText: _addressError,
                      onChanged: (_) {
                        if (_addressError != null) {
                          setState(() => _addressError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Email or phone number',
                      hint: 'you@example.com or 98XXXXXXXX',
                      controller: _contactController,
                      keyboardType: TextInputType.emailAddress,
                      errorText: _contactError,
                      onChanged: (_) {
                        if (_contactError != null) {
                          setState(() => _contactError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 18),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Opening hours',
                          style: AppTheme.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: _selectOpensTime,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: _hoursError != null
                                          ? AppColors.errorRed
                                          : AppColors.inputBorder,
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Opens',
                                        style: AppTheme.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.mutedGray,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _opensAt.format(context),
                                            style: AppTheme.inter(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textCharcoal,
                                            ),
                                          ),
                                          const Icon(
                                            Icons.access_time_rounded,
                                            size: 18,
                                            color: AppColors.burntOrange,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: _selectClosesTime,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 14),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: _hoursError != null
                                          ? AppColors.errorRed
                                          : AppColors.inputBorder,
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Closes',
                                        style: AppTheme.inter(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.mutedGray,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _closesAt.format(context),
                                            style: AppTheme.inter(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textCharcoal,
                                            ),
                                          ),
                                          const Icon(
                                            Icons.access_time_rounded,
                                            size: 18,
                                            color: AppColors.burntOrange,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_hoursError != null) ...[
                          const SizedBox(height: 6),
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              _hoursError!,
                              style: AppTheme.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.errorRed,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 18),

                    // --- 4. Extra Details for Explore Page ---
                    AppTextField(
                      label: 'Headline / Tagline',
                      hint: 'e.g. A corner of Paris',
                      controller: _taglineController,
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'Chef\'s Speciality',
                      hint: 'e.g. Classic, slow-cooked French bistro dishes',
                      controller: _specialityController,
                    ),
                    const SizedBox(height: 18),
                    AppTextField(
                      label: 'About / Description',
                      hint: 'Candlelit tables, a short wine list and slow-cooked French classics...',
                      controller: _descriptionController,
                    ),

                    const SizedBox(height: 32),
                    PrimaryButton(
                      label: 'Save changes',
                      isLoading: isLoading,
                      onPressed: _handleSave,
                    ),
                    const SizedBox(height: 32),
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
