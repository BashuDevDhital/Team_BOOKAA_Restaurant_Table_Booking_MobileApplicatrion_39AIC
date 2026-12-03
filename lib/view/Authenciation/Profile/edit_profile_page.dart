import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Widgets/app_theme.dart';
import 'change_password_page.dart';
import 'delete_account_page.dart';

class EditProfileResult {
  final String name;
  final String email;
  final String phone;

  EditProfileResult({
    required this.name,
    required this.email,
    required this.phone,
  });
}

class EditProfilePage extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final File? photoFile;
  final VoidCallback onChangePhoto;
  final VoidCallback onAccountDeleted;

  const EditProfilePage({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    this.photoFile,
    required this.onChangePhoto,
    required this.onAccountDeleted,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  String? _nameError;
  String? _emailError;
  String? _phoneError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _emailController = TextEditingController(text: widget.email);
    _phoneController = TextEditingController(text: widget.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String get _initials {
    final name = _nameController.text.trim();
    final parts = name.split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'Y';
    if (parts.length == 1) {
      return parts[0].length >= 2 ? parts[0].substring(0, 2).toUpperCase() : parts[0].toUpperCase();
    }
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  bool _validate() {
    bool isValid = true;
    setState(() {
      _nameError = null;
      _emailError = null;
      _phoneError = null;

      final nameVal = _nameController.text.trim();
      if (nameVal.isEmpty) {
        _nameError = 'Full name is required';
        isValid = false;
      }

      final emailVal = _emailController.text.trim();
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (emailVal.isEmpty) {
        _emailError = 'Email address is required';
        isValid = false;
      } else if (!emailRegex.hasMatch(emailVal)) {
        _emailError = 'Please enter a valid email address';
        isValid = false;
      }

      final phoneVal = _phoneController.text.trim();
      if (phoneVal.isNotEmpty) {
        if (phoneVal.length != 10 ||
            !(phoneVal.startsWith('98') || phoneVal.startsWith('97')) ||
            int.tryParse(phoneVal) == null) {
          _phoneError = 'Enter valid 10-digit number starting with 98 or 97';
          isValid = false;
        }
      }
    });
    return isValid;
  }

  void _handleSave() {
    FocusScope.of(context).unfocus();
    if (_validate()) {
      Navigator.pop(
        context,
        EditProfileResult(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.bgCream,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // App Bar Header
                  Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'Back to profile',
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.inputBorder),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textCharcoal, size: 20),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'YOUR ACCOUNT',
                              style: AppTheme.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.burntOrange,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              'Edit Profile',
                              style: AppTheme.dmSans(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textCharcoal,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Avatar & Change Photo Button
                  Center(
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Semantics(
                              label: 'Profile photo avatar',
                              child: Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  color: AppColors.softCreamCard,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primaryOrange.withValues(alpha: 0.4),
                                    width: 2.5,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                alignment: Alignment.center,
                                child: widget.photoFile != null
                                    ? Image.file(
                                        widget.photoFile!,
                                        width: 90,
                                        height: 90,
                                        fit: BoxFit.cover,
                                      )
                                    : Text(
                                        _initials,
                                        style: AppTheme.dmSans(
                                          fontSize: 32,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.burntOrange,
                                        ),
                                      ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  widget.onChangePhoto();
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOrange,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.white, width: 2),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 16,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            widget.onChangePhoto();
                          },
                          child: Text(
                            'Change photo',
                            style: AppTheme.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Section 1: Personal Info
                  Text(
                    'PERSONAL INFO',
                    style: AppTheme.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.burntOrange,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Column(
                      children: [
                        AppTextField(
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          controller: _nameController,
                          errorText: _nameError,
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Email Address',
                          hint: 'yagyaraz@gmail.com',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          errorText: _emailError,
                          onChanged: (_) => setState(() => _emailError = null),
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Phone Number (Optional)',
                          hint: '98XXXXXXXX',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          errorText: _phoneError,
                          onChanged: (_) => setState(() => _phoneError = null),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Save Changes Button
                  PrimaryButton(
                    label: 'Save Changes',
                    onPressed: _handleSave,
                  ),
                  const SizedBox(height: 28),

                  // Section 2: Security
                  Text(
                    'SECURITY',
                    style: AppTheme.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.burntOrange,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                color: AppColors.softCreamCard,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.lock_outline_rounded, size: 20, color: AppColors.burntOrange),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Change password',
                                style: AppTheme.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: AppColors.mutedGray,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Section 3: Danger Zone
                  Text(
                    'DANGER ZONE',
                    style: AppTheme.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFD32F2F),
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFFCDD2)),
                    ),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DeleteAccountPage(onDeleted: widget.onAccountDeleted),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFEBEE),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFFD32F2F)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Delete account',
                                style: AppTheme.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFD32F2F),
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 22,
                              color: Color(0xFFD32F2F),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
