import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../app_theme.dart';
import '../widgets/partner_widgets.dart';
import '../../../model/partner/partner_models.dart';
import '../dashboard/partner_shell.dart';

class BusinessDetailsScreen extends StatefulWidget {
  const BusinessDetailsScreen({super.key});

  @override
  State<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends State<BusinessDetailsScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _contactPersonController;
  late TextEditingController _addressController;

  String _category = 'Cafe';
  String _city = 'Kathmandu';
  late List<OperatingHours> _operatingHours;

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
    final account = PartnerSession.instance.currentAccount;

    _nameController = TextEditingController(text: app.name);
    _descriptionController = TextEditingController(text: app.description);
    _phoneController = TextEditingController(
        text: app.contactNumber.isNotEmpty ? app.contactNumber : (account?.phone ?? ''));
    _emailController = TextEditingController(
        text: app.businessEmail.isNotEmpty ? app.businessEmail : (account?.email ?? ''));
    _contactPersonController = TextEditingController(
        text: app.contactPerson.isNotEmpty ? app.contactPerson : (account?.fullName ?? ''));
    _addressController = TextEditingController(text: app.address);

    _category = app.category.isNotEmpty ? app.category : 'Cafe';
    _city = app.city.isNotEmpty ? app.city : 'Kathmandu';
    _operatingHours = app.operatingHours;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _contactPersonController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickTime(BuildContext context, int index, bool isOpenTime) async {
    final current = _operatingHours[index];
    final TimeOfDay initial = isOpenTime ? const TimeOfDay(hour: 10, minute: 0) : const TimeOfDay(hour: 22, minute: 0);

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );

    if (picked != null) {
      final formatted = picked.format(context);
      setState(() {
        if (isOpenTime) {
          current.openTime = formatted;
        } else {
          current.closeTime = formatted;
        }
      });
    }
  }

  void _handleSaveAndContinue() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your restaurant name.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your full address.'),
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
    app.contactPerson = _contactPersonController.text.trim();
    app.address = _addressController.text.trim();
    app.city = _city;
    app.operatingHours = _operatingHours;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const DocumentsScreen(),
      ),
    );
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PartnerStepHeader(
                        currentStep: 1,
                        title: 'Business Details',
                      ),
                      const SizedBox(height: 24),

                      PartnerCardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'General Information',
                              style: AppTheme.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            const SizedBox(height: 16),

                            AppTextField(
                              label: 'Restaurant Name *',
                              hint: 'e.g. Bao Basera',
                              controller: _nameController,
                            ),

                            const SizedBox(height: 16),

                            Text(
                              'Category *',
                              style: AppTheme.inter(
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
                                border: Border.all(
                                    color: AppColors.inputBorder, width: 1),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _category,
                                  isExpanded: true,
                                  icon: const Icon(Icons.arrow_drop_down,
                                      color: AppColors.burntOrange),
                                  style: AppTheme.inter(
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
                              'Restaurant Description',
                              style: AppTheme.inter(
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
                                border: Border.all(
                                    color: AppColors.inputBorder, width: 1),
                              ),
                              child: TextField(
                                controller: _descriptionController,
                                maxLength: 300,
                                maxLines: 3,
                                style: AppTheme.inter(
                                  fontSize: 15,
                                  color: AppColors.textCharcoal,
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Describe your restaurant ambiance, specialties, and vibes...',
                                  hintStyle: AppTheme.inter(
                                    fontSize: 14,
                                    color: AppColors.mutedGray,
                                  ),
                                  contentPadding: const EdgeInsets.all(16),
                                  border: InputBorder.none,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),

                            const SizedBox(height: 16),

                            AppTextField(
                              label: 'Contact Number',
                              hint: 'e.g. 01-42XXXXX or 98XXXXXXXX',
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                            ),

                            const SizedBox(height: 16),

                            AppTextField(
                              label: 'Business Email',
                              hint: 'contact@restaurant.com',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                            ),

                            const SizedBox(height: 16),

                            AppTextField(
                              label: 'Contact Person Name',
                              hint: 'e.g. Manager / Owner Name',
                              controller: _contactPersonController,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      PartnerCardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Location & Address',
                              style: AppTheme.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            const SizedBox(height: 16),

                            AppTextField(
                              label: 'Full Street Address *',
                              hint: 'e.g. Jhamsikhet Road, Ward No. 3',
                              controller: _addressController,
                            ),

                            const SizedBox(height: 16),

                            Text(
                              'City *',
                              style: AppTheme.inter(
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
                                border: Border.all(
                                    color: AppColors.inputBorder, width: 1),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _city,
                                  isExpanded: true,
                                  icon: const Icon(Icons.arrow_drop_down,
                                      color: AppColors.burntOrange),
                                  style: AppTheme.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textCharcoal,
                                  ),
                                  items: _cities.map((c) {
                                    return DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _city = val);
                                    }
                                  },
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.softCreamCard,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: AppColors.inputBorder, width: 1),
                              ),
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    size: 38,
                                    color: AppColors.burntOrange,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Map Pin Location',
                                    style: AppTheme.inter(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Pin your exact location for customer directions.',
                                    style: AppTheme.inter(
                                      fontSize: 12,
                                      color: AppColors.mutedGray,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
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
                                      style: AppTheme.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.burntOrange,
                                      ),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: AppColors.burntOrange),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      PartnerCardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Operating Hours',
                              style: AppTheme.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Set open/close times for each day of the week.',
                              style: AppTheme.inter(
                                fontSize: 13,
                                color: AppColors.mutedGray,
                              ),
                            ),
                            const SizedBox(height: 16),

                            ...List.generate(_operatingHours.length, (index) {
                              final item = _operatingHours[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 80,
                                      child: Text(
                                        item.dayName,
                                        style: AppTheme.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: item.isOpen
                                              ? AppColors.textCharcoal
                                              : AppColors.mutedGray,
                                        ),
                                      ),
                                    ),
                                    Switch(
                                      value: item.isOpen,
                                      activeThumbColor: AppColors.primaryOrange,
                                      onChanged: (val) {
                                        setState(() {
                                          item.isOpen = val;
                                        });
                                      },
                                    ),
                                    const Spacer(),
                                    if (item.isOpen) ...[
                                      GestureDetector(
                                        onTap: () =>
                                            _pickTime(context, index, true),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: AppColors.softCreamCard,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                                color: AppColors.inputBorder),
                                          ),
                                          child: Text(
                                            item.openTime,
                                            style: AppTheme.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textCharcoal,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        child: Text(
                                          '-',
                                          style: AppTheme.inter(
                                            color: AppColors.mutedGray,
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () =>
                                            _pickTime(context, index, false),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: AppColors.softCreamCard,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                                color: AppColors.inputBorder),
                                          ),
                                          child: Text(
                                            item.closeTime,
                                            style: AppTheme.inter(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textCharcoal,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ] else ...[
                                      Text(
                                        'Closed',
                                        style: AppTheme.inter(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.mutedGray,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      PrimaryButton(
                        label: 'Save and continue',
                        onPressed: _handleSaveAndContinue,
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final ImagePicker _picker = ImagePicker();

  String? _businessRegName;
  String? _panVatName;
  bool _isPanOnly = false;
  String? _ownerIdName;
  List<String> _photos = [];

  @override
  void initState() {
    super.initState();
    final app = PartnerSession.instance.currentApplication;
    _businessRegName = app.businessRegistrationFile;
    _panVatName = app.panVatFile;
    _isPanOnly = app.isPanOnly;
    _ownerIdName = app.ownerIdFile;
    _photos = List.from(app.restaurantPhotos);
  }

  Future<void> _pickDocument(Function(String) onPicked) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );

    if (result != null && result.files.isNotEmpty) {
      final name = result.files.first.name;
      setState(() {
        onPicked(name);
      });
    }
  }

  Future<void> _pickPhotos() async {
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

  bool get _canSubmit {
    return _businessRegName != null &&
        _panVatName != null &&
        _ownerIdName != null &&
        _photos.length >= 3;
  }

  void _handleSubmit() async {
    if (!_canSubmit) return;

    final app = PartnerSession.instance.currentApplication;
    app.businessRegistrationFile = _businessRegName;
    app.panVatFile = _panVatName;
    app.isPanOnly = _isPanOnly;
    app.ownerIdFile = _ownerIdName;
    app.restaurantPhotos = _photos;
    app.status = ApplicationStatus.pending;
    app.submittedAt = DateTime.now();

    try {
      final docId = FirebaseAuth.instance.currentUser?.uid ?? FirebaseFirestore.instance.collection('restaurants').doc().id;
      await FirebaseFirestore.instance.collection('restaurants').doc(docId).set({
        'id': docId,
        'name': app.name.isNotEmpty ? app.name : 'New Restaurant',
        'cuisine': app.category.isNotEmpty ? app.category : 'Dining',
        'location': app.city.isNotEmpty ? app.city : 'Kathmandu',
        'address': app.address,
        'description': app.description,
        'rating': 4.8,
        'reviewCount': 1,
        'imagePath': app.restaurantPhotos.isNotEmpty ? app.restaurantPhotos.first : 'assets/images/restaurant_1.jpg',
        'price': 'Approx. Rs. 1,000/person',
        'numericPrice': 1000,
        'matchReason': app.description.isNotEmpty ? app.description : 'Great local dining spot',
        'tags': [app.category, app.city, 'Top Rated'],
        'availableTables': 5,
        'email': app.businessEmail,
        'phone': app.contactNumber,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error saving partner restaurant to Firestore: $e");
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const ApplicationStatusScreen(
          status: ApplicationStatus.pending,
        ),
      ),
    );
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
                    const PartnerStepHeader(
                      currentStep: 2,
                      title: 'Business Documents',
                    ),
                    const SizedBox(height: 8),

                    Text(
                      'Upload official documents for verification and compliance.',
                      style: AppTheme.inter(
                        fontSize: 14,
                        color: AppColors.mutedGray,
                      ),
                    ),

                    const SizedBox(height: 24),

                    _DocumentUploadTile(
                      title: 'Business Registration Certificate *',
                      helperText: 'PDF or clear image of company registration',
                      fileName: _businessRegName,
                      onUpload: () => _pickDocument((name) {
                        _businessRegName = name;
                      }),
                      onRemove: () => setState(() => _businessRegName = null),
                    ),

                    const SizedBox(height: 16),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DocumentUploadTile(
                          title: _isPanOnly
                              ? 'PAN Certificate *'
                              : 'PAN / VAT Certificate *',
                          helperText: 'Government issued tax certificate',
                          fileName: _panVatName,
                          onUpload: () => _pickDocument((name) {
                            _panVatName = name;
                          }),
                          onRemove: () => setState(() => _panVatName = null),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Checkbox(
                              value: _isPanOnly,
                              activeColor: AppColors.primaryOrange,
                              onChanged: (val) {
                                setState(() {
                                  _isPanOnly = val ?? false;
                                });
                              },
                            ),
                            Text(
                              'Not VAT registered, PAN only',
                              style: AppTheme.inter(
                                fontSize: 13,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    _DocumentUploadTile(
                      title: 'Owner / Representative ID *',
                      helperText: 'Citizenship, Passport, or Driving License',
                      fileName: _ownerIdName,
                      onUpload: () => _pickDocument((name) {
                        _ownerIdName = name;
                      }),
                      onRemove: () => setState(() => _ownerIdName = null),
                    ),

                    const SizedBox(height: 20),

                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Restaurant Photos *',
                            style: AppTheme.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Upload at least 3 photos of your restaurant ambiance, seating, and food (Max 8).',
                            style: AppTheme.inter(
                              fontSize: 13,
                              color: AppColors.mutedGray,
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (_photos.isNotEmpty) ...[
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
                                            color: AppColors.inputBorder),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.restaurant,
                                        size: 28,
                                        color: AppColors.primaryOrange,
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
                          ],

                          if (_photos.length < 8)
                            OutlinedButton.icon(
                              onPressed: _pickPhotos,
                              icon: const Icon(Icons.add_a_photo_rounded,
                                  size: 18, color: AppColors.burntOrange),
                              label: Text(
                                '+ Add photo (${_photos.length}/8)',
                                style: AppTheme.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: AppColors.burntOrange),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    PrimaryButton(
                      label: 'Submit for review',
                      onPressed: _canSubmit ? _handleSubmit : () {},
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

class _DocumentUploadTile extends StatelessWidget {
  final String title;
  final String helperText;
  final String? fileName;
  final VoidCallback onUpload;
  final VoidCallback onRemove;

  const _DocumentUploadTile({
    required this.title,
    required this.helperText,
    required this.fileName,
    required this.onUpload,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isUploaded = fileName != null;

    return PartnerCardContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            helperText,
            style: AppTheme.inter(
              fontSize: 12,
              color: AppColors.mutedGray,
            ),
          ),
          const SizedBox(height: 12),
          if (isUploaded)
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.availabilityGreen,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    fileName!,
                    style: AppTheme.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textCharcoal,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.errorRed,
                    size: 20,
                  ),
                  onPressed: onRemove,
                ),
              ],
            )
          else
            OutlinedButton.icon(
              onPressed: onUpload,
              icon: const Icon(Icons.upload_file_rounded,
                  size: 18, color: AppColors.burntOrange),
              label: Text(
                'Upload document',
                style: AppTheme.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.burntOrange,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.inputBorder),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ApplicationStatusScreen extends StatefulWidget {
  final ApplicationStatus? status;
  final String? adminMessage;

  const ApplicationStatusScreen({
    super.key,
    this.status,
    this.adminMessage,
  });

  @override
  State<ApplicationStatusScreen> createState() =>
      _ApplicationStatusScreenState();
}

class _ApplicationStatusScreenState extends State<ApplicationStatusScreen> {
  late ApplicationStatus _activeStatus;

  @override
  void initState() {
    super.initState();
    _activeStatus = widget.status ??
        PartnerSession.instance.currentApplication.status;
  }

  @override
  Widget build(BuildContext context) {
    final app = PartnerSession.instance.currentApplication;
    final submittedDate = app.submittedAt ?? DateTime.now();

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

            if (kDebugMode)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Row(
                    children: [
                      _debugTab('Pending', ApplicationStatus.pending),
                      _debugTab('Approved', ApplicationStatus.approved),
                      _debugTab('Rejected', ApplicationStatus.rejected),
                      _debugTab('More Info', ApplicationStatus.moreInfoRequired),
                    ],
                  ),
                ),
              ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Column(
                  children: [
                    const PartnerPillHeader(),
                    const SizedBox(height: 20),

                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _activeStatus.bgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getIconForStatus(_activeStatus),
                        size: 40,
                        color: _activeStatus.color,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _activeStatus.bgColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _activeStatus.label,
                        style: AppTheme.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _activeStatus.color,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      _getTitleForStatus(_activeStatus),
                      style: AppTheme.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      _getExplanationForStatus(_activeStatus),
                      style: AppTheme.inter(
                        fontSize: 14,
                        color: AppColors.mutedGray,
                        height: 1.35,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 24),

                    if (_activeStatus == ApplicationStatus.rejected ||
                        _activeStatus == ApplicationStatus.moreInfoRequired)
                      PartnerCardContainer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Note from Admin Team:',
                              style: AppTheme.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _activeStatus.color,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.adminMessage ??
                                  app.adminMessage ??
                                  (_activeStatus == ApplicationStatus.rejected
                                      ? 'Company registration certificate scan was unclear or incomplete.'
                                      : 'Please upload a clearer copy of your PAN certificate.'),
                              style: AppTheme.inter(
                                fontSize: 14,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    _buildActionButtonForStatus(context, _activeStatus),

                    const SizedBox(height: 28),

                    PartnerCardContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Application Timeline',
                            style: AppTheme.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 16),

                          _TimelineRow(
                            title: 'Submitted',
                            subtitle:
                                '${submittedDate.day} ${_getMonthName(submittedDate.month)} ${submittedDate.year}',
                            isDone: true,
                          ),
                          _TimelineRow(
                            title: 'Under Review',
                            subtitle: _activeStatus == ApplicationStatus.pending
                                ? 'In progress'
                                : 'Completed',
                            isDone: _activeStatus != ApplicationStatus.pending,
                            isCurrent: _activeStatus == ApplicationStatus.pending,
                          ),
                          _TimelineRow(
                            title: 'Decision',
                            subtitle: _activeStatus.label,
                            isDone: _activeStatus == ApplicationStatus.approved,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    GestureDetector(
                      onTap: () async {
                        final Uri emailUri = Uri(
                          scheme: 'mailto',
                          path: 'support@bookaa.com.np',
                          query: 'subject=Partner Application Support',
                        );
                        if (await canLaunchUrl(emailUri)) {
                          await launchUrl(emailUri);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Support email: support@bookaa.com.np'),
                              backgroundColor: AppColors.darkCard,
                            ),
                          );
                        }
                      },
                      child: Text(
                        'Need help? Contact partner support',
                        style: AppTheme.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.burntOrange,
                        ),
                      ),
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

  Widget _debugTab(String label, ApplicationStatus status) {
    final isSelected = _activeStatus == status;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeStatus = status),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.softCreamCard : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: AppTheme.inter(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.burntOrange : AppColors.mutedGray,
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconForStatus(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.pending:
        return Icons.hourglass_top_rounded;
      case ApplicationStatus.approved:
        return Icons.check_circle_rounded;
      case ApplicationStatus.rejected:
        return Icons.cancel_rounded;
      case ApplicationStatus.moreInfoRequired:
        return Icons.info_rounded;
    }
  }

  String _getTitleForStatus(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.pending:
        return 'We are reviewing your application';
      case ApplicationStatus.approved:
        return 'You\'re approved!';
      case ApplicationStatus.rejected:
        return 'Application Not Approved';
      case ApplicationStatus.moreInfoRequired:
        return 'Additional Info Needed';
    }
  }

  String _getExplanationForStatus(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.pending:
        return 'Our verification team is reviewing your business details and documents. This typically takes 24–48 hours.';
      case ApplicationStatus.approved:
        return 'Welcome to Boo-KAA! Your restaurant listing is active and ready to accept table reservations.';
      case ApplicationStatus.rejected:
        return 'Unfortunately, we could not approve your application at this time. Please review the admin notes below and resubmit.';
      case ApplicationStatus.moreInfoRequired:
        return 'Our review team requires additional information or document updates before approving your application.';
    }
  }

  Widget _buildActionButtonForStatus(
      BuildContext context, ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.approved:
        return PrimaryButton(
          label: 'Open dashboard',
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const PartnerShell(),
              ),
            );
          },
        );
      case ApplicationStatus.rejected:
        return PrimaryButton(
          label: 'Resubmit application',
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const BusinessDetailsScreen(),
              ),
            );
          },
        );
      case ApplicationStatus.moreInfoRequired:
        return PrimaryButton(
          label: 'Upload requested documents',
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const DocumentsScreen(),
              ),
            );
          },
        );
      case ApplicationStatus.pending:
        return Column(
          children: [
            PrimaryButton(
              label: 'Simulate Admin Approval (Open Dashboard)',
              onPressed: () {
                setState(() {
                  _activeStatus = ApplicationStatus.approved;
                  PartnerSession.instance.currentApplication.status = ApplicationStatus.approved;
                });
              },
            ),
            const SizedBox(height: 12),
            SecondaryButton(
              label: 'Check status again',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Status refreshed: Still under review.'),
                    backgroundColor: AppColors.darkCard,
                  ),
                );
              },
            ),
          ],
        );
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }
}

class _TimelineRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isDone;
  final bool isCurrent;
  final bool isLast;

  const _TimelineRow({
    required this.title,
    required this.subtitle,
    this.isDone = false,
    this.isCurrent = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? AppColors.availabilityGreen
                    : isCurrent
                        ? AppColors.amberText
                        : AppColors.inputBorder,
              ),
              child: Icon(
                isDone ? Icons.check : Icons.circle,
                size: 12,
                color: Colors.white,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 32,
                color: isDone ? AppColors.availabilityGreen : AppColors.inputBorder,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTheme.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTheme.inter(
                fontSize: 12,
                color: AppColors.mutedGray,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
