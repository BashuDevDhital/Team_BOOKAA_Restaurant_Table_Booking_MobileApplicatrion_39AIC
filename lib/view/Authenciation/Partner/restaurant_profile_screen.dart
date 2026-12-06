import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../partner/settings/partner_photo_sheet.dart';
import '../../../viewmodel/partner/partner_profile_view_model.dart';
import '../Widgets/app_theme.dart';
import '../Widgets/partner_widgets.dart';
import 'partner_models.dart';

// =============================================================================
// 1. RESTAURANT PROFILE SCREEN (READ-ONLY VIEW)
// =============================================================================
class RestaurantProfileScreen extends StatefulWidget {
  const RestaurantProfileScreen({super.key});

  @override
  State<RestaurantProfileScreen> createState() =>
      _RestaurantProfileScreenState();
}

class _RestaurantProfileScreenState extends State<RestaurantProfileScreen> {
  int _currentPhotoIndex = 0;

  @override
  Widget build(BuildContext context) {
    final app = PartnerSession.instance.currentApplication;
    final photos = app.restaurantPhotos.isNotEmpty
        ? app.restaurantPhotos
        : ['assets/images/restaurant_1.jpg'];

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
                  const PartnerPillHeader(),
                  const SizedBox(width: 48), // Balance spacing
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Cover Image Carousel
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: AppColors.softCreamCard,
                      ),
                      child: Stack(
                        children: [
                          PageView.builder(
                            itemCount: photos.length,
                            onPageChanged: (idx) {
                              setState(() => _currentPhotoIndex = idx);
                            },
                            itemBuilder: (context, index) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Image.asset(
                                  photos[index],
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) {
                                    return Container(
                                      color: AppColors.darkCard,
                                      alignment: Alignment.center,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.restaurant_rounded,
                                            size: 44,
                                            color: AppColors.primaryOrange,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            app.name,
                                            style: AppTheme.dmSans(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),

                          // Top-right Edit button
                          Positioned(
                            top: 12,
                            right: 12,
                            child: GestureDetector(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const EditRestaurantProfileScreen(),
                                  ),
                                );
                                setState(() {});
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.edit_rounded,
                                      size: 16,
                                      color: AppColors.burntOrange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Edit',
                                      style: AppTheme.dmSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.burntOrange,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Bottom Dots Indicator
                          if (photos.length > 1)
                            Positioned(
                              bottom: 12,
                              left: 0,
                              right: 0,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(photos.length, (idx) {
                                  return Container(
                                    width: _currentPhotoIndex == idx ? 16 : 6,
                                    height: 6,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    decoration: BoxDecoration(
                                      color: _currentPhotoIndex == idx
                                          ? AppColors.primaryOrange
                                          : Colors.white.withValues(alpha: 0.6),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  );
                                }),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Restaurant Name & Status Chips Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            app.name.isNotEmpty ? app.name : 'Cloud Cafe',
                            style: AppTheme.dmSans(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.softCreamCard,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.inputBorder),
                          ),
                          child: Text(
                            app.category,
                            style: AppTheme.dmSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Status Badge
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: app.status.bgColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            app.status.label,
                            style: AppTheme.dmSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: app.status.color,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Description Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'About Restaurant',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            app.description.isNotEmpty
                                ? app.description
                                : 'No description provided.',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              color: AppColors.mutedGray,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Contact Details Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Contact Details',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _DetailRow(
                            icon: Icons.phone_rounded,
                            label: 'Contact Number',
                            value: app.contactNumber.isNotEmpty
                                ? app.contactNumber
                                : 'Not set',
                          ),
                          const Divider(height: 16, color: AppColors.inputBorder),
                          _DetailRow(
                            icon: Icons.email_rounded,
                            label: 'Business Email',
                            value: app.businessEmail.isNotEmpty
                                ? app.businessEmail
                                : 'Not set',
                          ),
                          const Divider(height: 16, color: AppColors.inputBorder),
                          _DetailRow(
                            icon: Icons.person_rounded,
                            label: 'Contact Person',
                            value: app.contactPerson.isNotEmpty
                                ? app.contactPerson
                                : 'Not set',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Address Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Location',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${app.address}, ${app.city}',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 100,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.softCreamCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.burntOrange,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Kathmandu Map Location Set',
                                  style: AppTheme.dmSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Submitted Documents Card (Read-only)
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Submitted Business Documents',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _DocStatusRow(
                            title: 'Business Registration',
                            fileName: app.businessRegistrationFile,
                          ),
                          const Divider(height: 12, color: AppColors.inputBorder),
                          _DocStatusRow(
                            title: app.isPanOnly ? 'PAN Certificate' : 'PAN/VAT Certificate',
                            fileName: app.panVatFile,
                          ),
                          const Divider(height: 12, color: AppColors.inputBorder),
                          _DocStatusRow(
                            title: 'Owner Citizenship/ID',
                            fileName: app.ownerIdFile,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    PrimaryButton(
                      label: 'Edit restaurant profile',
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const EditRestaurantProfileScreen(),
                          ),
                        );
                        setState(() {});
                      },
                    ),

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

// =============================================================================
// 2. EDIT RESTAURANT PROFILE SCREEN
// =============================================================================
class EditRestaurantProfileScreen extends StatefulWidget {
  const EditRestaurantProfileScreen({super.key});

  @override
  State<EditRestaurantProfileScreen> createState() =>
      _EditRestaurantProfileScreenState();
}

class _EditRestaurantProfileScreenState
    extends State<EditRestaurantProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;

  String _category = 'Cafe & Lounge';
  String _city = 'Kathmandu';
  late List<String> _photos;

  final List<String> _categories = [
    'Cafe',
    'Family Dining',
    'Fine Dining',
    'Fast Food',
    'Bar & Lounge',
    'Bakery',
    'Cafe & Lounge',
  ];

  final List<String> _cities = [
    'Kathmandu',
    'Lalitpur',
    'Bhaktapur',
    'Pokhara',
  ];

  @override
  void initState() {
    super.initState();
    final app = PartnerSession.instance.currentApplication;

    _nameController = TextEditingController(text: app.name);
    _descriptionController = TextEditingController(text: app.description);
    _phoneController = TextEditingController(text: app.contactNumber);
    _emailController = TextEditingController(text: app.businessEmail);
    _addressController = TextEditingController(text: app.address);

    _category = _categories.contains(app.category) ? app.category : 'Cafe & Lounge';
    _city = _cities.contains(app.city) ? app.city : 'Kathmandu';
    _photos = List.from(app.restaurantPhotos);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _addPhotos() async {
    if (_photos.length >= 8) return;

    final picked = await _picker.pickMultiImage();
    if (picked.isNotEmpty) {
      setState(() {
        for (var file in picked) {
          if (_photos.length < 8) {
            _photos.add(file.path);
          }
        }
      });
    }
  }

  void _handleSaveChanges() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restaurant name cannot be empty.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final app = PartnerSession.instance.currentApplication;
    app.name = _nameController.text.trim();
    app.category = _category;
    app.description = _descriptionController.text.trim();
    app.contactNumber = _phoneController.text.trim();
    app.businessEmail = _emailController.text.trim();
    app.address = _addressController.text.trim();
    app.city = _city;
    app.restaurantPhotos = _photos;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Restaurant profile updated successfully!'),
        backgroundColor: AppColors.availabilityGreen,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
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
                    'Edit Profile',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const SizedBox(width: 48),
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
                    // Restaurant Logo Picker Card
                    Consumer<PartnerProfileViewModel>(
                      builder: (context, profileVm, child) {
                        final logoPath = profileVm.restaurantLogoPath;

                        return PartnerCardContainer(
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  showPartnerPhotoSheet(
                                    context: context,
                                    title: 'Restaurant Logo',
                                    isLogo: true,
                                    currentPhotoPath: logoPath,
                                  );
                                },
                                child: Stack(
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: const BoxDecoration(
                                        color: AppColors.darkCard,
                                        shape: BoxShape.circle,
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      alignment: Alignment.center,
                                      child: logoPath != null &&
                                              File(logoPath).existsSync()
                                          ? Image.file(
                                              File(logoPath),
                                              width: 64,
                                              height: 64,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(
                                                Icons.storefront_rounded,
                                                color: Colors.white,
                                                size: 28,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.storefront_rounded,
                                              color: Colors.white,
                                              size: 28,
                                            ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: AppColors.primaryOrange,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_rounded,
                                          size: 14,
                                          color: AppColors.textCharcoal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Restaurant Logo',
                                      style: AppTheme.dmSans(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textCharcoal,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Customers see this logo.',
                                      style: AppTheme.dmSans(
                                        fontSize: 12,
                                        color: AppColors.mutedGray,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // Photos Grid Manager
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Restaurant Photos',
                            style: AppTheme.dmSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'First photo is used as cover image. (Max 8 photos)',
                            style: AppTheme.dmSans(
                              fontSize: 12,
                              color: AppColors.mutedGray,
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (_photos.isNotEmpty)
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              itemCount: _photos.length,
                              itemBuilder: (context, index) {
                                return Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: AppColors.softCreamCard,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: index == 0
                                              ? AppColors.primaryOrange
                                              : AppColors.inputBorder,
                                          width: index == 0 ? 2 : 1,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.restaurant,
                                        size: 28,
                                        color: AppColors.primaryOrange,
                                      ),
                                    ),
                                    if (index == 0)
                                      Positioned(
                                        bottom: 4,
                                        left: 4,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryOrange,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'Cover',
                                            style: AppTheme.dmSans(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textCharcoal,
                                            ),
                                          ),
                                        ),
                                      ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            _photos.removeAt(index);
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(2),
                                          decoration: const BoxDecoration(
                                            color: AppColors.errorRed,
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

                          const SizedBox(height: 12),

                          if (_photos.length < 8)
                            OutlinedButton.icon(
                              onPressed: _addPhotos,
                              icon: const Icon(Icons.add_a_photo_rounded,
                                  size: 18, color: AppColors.burntOrange),
                              label: Text(
                                '+ Add photo (${_photos.length}/8)',
                                style: AppTheme.dmSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: AppColors.burntOrange),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Editable Fields Card
                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTextField(
                            label: 'Restaurant Name *',
                            hint: 'Enter restaurant name',
                            controller: _nameController,
                          ),

                          const SizedBox(height: 16),

                          Text(
                            'Category *',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _category,
                                isExpanded: true,
                                style: AppTheme.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textCharcoal,
                                ),
                                items: _categories.map((c) {
                                  return DropdownMenuItem(
                                    value: c,
                                    child: Text(c),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _category = val);
                                  }
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Text(
                            'Description',
                            style: AppTheme.dmSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: AppColors.inputBorder),
                            ),
                            child: TextField(
                              controller: _descriptionController,
                              maxLength: 300,
                              maxLines: 3,
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                color: AppColors.textCharcoal,
                              ),
                              decoration: const InputDecoration(
                                contentPadding: EdgeInsets.all(16),
                                border: InputBorder.none,
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                          ),

                          const SizedBox(height: 16),

                          AppTextField(
                            label: 'Contact Number',
                            hint: 'Phone number',
                            controller: _phoneController,
                            keyboardType: TextInputType.phone,
                          ),

                          const SizedBox(height: 16),

                          AppTextField(
                            label: 'Business Email',
                            hint: 'Business email',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                          ),

                          const SizedBox(height: 16),

                          AppTextField(
                            label: 'Street Address',
                            hint: 'Full street address',
                            controller: _addressController,
                          ),

                          const SizedBox(height: 16),

                          OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Google Maps location picker coming soon!'),
                                  backgroundColor: AppColors.darkCard,
                                ),
                              );
                            },
                            icon: const Icon(Icons.my_location_rounded,
                                size: 18, color: AppColors.burntOrange),
                            label: Text(
                              'Set pin on map',
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.burntOrange,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Admin Review Notice
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softCreamCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.burntOrange,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Some profile changes (e.g. restaurant name or address) may be reviewed by the Boo-KAA team.',
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                color: AppColors.burntOrange,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    PrimaryButton(
                      label: 'Save changes',
                      onPressed: _handleSaveChanges,
                    ),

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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.burntOrange),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTheme.dmSans(
                fontSize: 11,
                color: AppColors.mutedGray,
              ),
            ),
            Text(
              value,
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textCharcoal,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DocStatusRow extends StatelessWidget {
  final String title;
  final String? fileName;

  const _DocStatusRow({required this.title, required this.fileName});

  @override
  Widget build(BuildContext context) {
    final isUploaded = fileName != null && fileName!.isNotEmpty;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTheme.dmSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textCharcoal,
              ),
            ),
            if (isUploaded)
              Text(
                fileName!,
                style: AppTheme.dmSans(
                  fontSize: 11,
                  color: AppColors.mutedGray,
                ),
              ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isUploaded
                  ? Icons.check_circle_rounded
                  : Icons.pending_outlined,
              size: 16,
              color: isUploaded
                  ? AppColors.availabilityGreen
                  : AppColors.amberText,
            ),
            const SizedBox(width: 4),
            Text(
              isUploaded ? 'Uploaded' : 'Pending',
              style: AppTheme.dmSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isUploaded
                    ? AppColors.availabilityGreen
                    : AppColors.amberText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
