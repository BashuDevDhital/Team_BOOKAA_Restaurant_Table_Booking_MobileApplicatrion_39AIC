import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Widgets/app_theme.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  bool _logoutOtherDevices = false;
  bool _isLoading = false;

  String? _currentError;
  String? _newError;
  String? _confirmError;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // Password Requirement Checks
  bool get _hasMinLength => _newPasswordController.text.length >= 8;
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_newPasswordController.text);
  bool get _hasNumber => RegExp(r'[0-9]').hasMatch(_newPasswordController.text);
  bool get _hasSpecialChar => RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(_newPasswordController.text);

  int get _passwordScore {
    int score = 0;
    if (_hasMinLength) score++;
    if (_hasUppercase) score++;
    if (_hasNumber) score++;
    if (_hasSpecialChar) score++;
    return score;
  }

  String get _strengthText {
    final score = _passwordScore;
    if (_newPasswordController.text.isEmpty) return 'Enter a password';
    if (score <= 1) return 'Weak';
    if (score == 2) return 'Fair';
    if (score == 3) return 'Good';
    return 'Strong';
  }

  Color get _strengthColor {
    final score = _passwordScore;
    if (_newPasswordController.text.isEmpty) return AppColors.inputBorder;
    if (score <= 1) return const Color(0xFFD32F2F); // Red
    if (score == 2) return const Color(0xFFFF9800); // Orange
    if (score == 3) return const Color(0xFF8BC34A); // Yellow-Green
    return AppColors.availabilityGreen; // Green
  }

  bool get _isFormValid {
    final current = _currentPasswordController.text.trim();
    final newPass = _newPasswordController.text;
    final confirm = _confirmPasswordController.text;

    return current.isNotEmpty &&
        current.toLowerCase() != 'wrong' &&
        _passwordScore == 4 &&
        newPass != current &&
        confirm == newPass;
  }

  void _handleSubmit() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _currentError = null;
      _newError = null;
      _confirmError = null;
    });

    final current = _currentPasswordController.text.trim();
    final newPass = _newPasswordController.text;
    final confirm = _confirmPasswordController.text;

    bool valid = true;

    if (current.isEmpty) {
      setState(() => _currentError = 'Current password is required');
      valid = false;
    } else if (current.toLowerCase() == 'wrong') {
      setState(() => _currentError = 'Current password is incorrect');
      valid = false;
    }

    if (newPass.isEmpty) {
      setState(() => _newError = 'New password is required');
      valid = false;
    } else if (_passwordScore < 4) {
      setState(() => _newError = 'Please meet all password requirements');
      valid = false;
    } else if (newPass == current) {
      setState(() => _newError = 'New password must differ from current password');
      valid = false;
    }

    if (confirm.isEmpty) {
      setState(() => _confirmError = 'Please confirm your new password');
      valid = false;
    } else if (confirm != newPass) {
      setState(() => _confirmError = 'Passwords do not match');
      valid = false;
    }

    if (!valid) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;
    setState(() => _isLoading = false);

    // Clear sensitive text controllers immediately
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();

    _showSuccessDialog();
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.availabilityGreen, size: 28),
            const SizedBox(width: 10),
            Text(
              'Password Updated',
              style: AppTheme.dmSans(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          'Your Boo-KAA account password has been changed successfully.',
          style: AppTheme.inter(fontSize: 14, color: AppColors.textCharcoal),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx); // Close dialog
              Navigator.pop(context); // Return to profile
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Password changed successfully',
                    style: AppTheme.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                  backgroundColor: AppColors.textCharcoal,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  duration: const Duration(seconds: 3),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: AppColors.textCharcoal,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text('Done', style: AppTheme.inter(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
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
                  // App Bar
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
                              'ACCOUNT SECURITY',
                              style: AppTheme.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.burntOrange,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              'Change password',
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
                  const SizedBox(height: 12),

                  Text(
                    'Choose a strong password you don\'t use anywhere else.',
                    style: AppTheme.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedGray,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 1. Current Password
                  AppTextField(
                    label: 'Current Password',
                    hint: 'Enter current password',
                    controller: _currentPasswordController,
                    obscureText: _obscureCurrent,
                    errorText: _currentError,
                    onChanged: (_) => setState(() => _currentError = null),
                    suffixIcon: Semantics(
                      label: _obscureCurrent ? 'Show current password' : 'Hide current password',
                      child: IconButton(
                        icon: Icon(
                          _obscureCurrent ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: AppColors.mutedGray,
                          size: 20,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _obscureCurrent = !_obscureCurrent);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 2. New Password
                  AppTextField(
                    label: 'New Password',
                    hint: 'Enter new password',
                    controller: _newPasswordController,
                    obscureText: _obscureNew,
                    errorText: _newError,
                    onChanged: (_) => setState(() => _newError = null),
                    suffixIcon: Semantics(
                      label: _obscureNew ? 'Show new password' : 'Hide new password',
                      child: IconButton(
                        icon: Icon(
                          _obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: AppColors.mutedGray,
                          size: 20,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _obscureNew = !_obscureNew);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Strength Meter Bar & Label
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Password strength:',
                            style: AppTheme.inter(fontSize: 12, color: AppColors.mutedGray),
                          ),
                          Text(
                            _strengthText,
                            style: AppTheme.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _strengthColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: List.generate(4, (index) {
                          final isActive = index < _passwordScore;
                          return Expanded(
                            child: Container(
                              height: 5,
                              margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                              decoration: BoxDecoration(
                                color: isActive ? _strengthColor : AppColors.inputBorder,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Requirements Checklist Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Password must contain:',
                          style: AppTheme.inter(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        _buildRequirementRow('At least 8 characters', _hasMinLength),
                        const SizedBox(height: 6),
                        _buildRequirementRow('One uppercase letter', _hasUppercase),
                        const SizedBox(height: 6),
                        _buildRequirementRow('One number', _hasNumber),
                        const SizedBox(height: 6),
                        _buildRequirementRow('One special character (!@#\$%...)', _hasSpecialChar),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 3. Confirm New Password
                  AppTextField(
                    label: 'Confirm New Password',
                    hint: 'Re-enter new password',
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirm,
                    errorText: _confirmError,
                    onChanged: (_) => setState(() => _confirmError = null),
                    suffixIcon: Semantics(
                      label: _obscureConfirm ? 'Show confirm password' : 'Hide confirm password',
                      child: IconButton(
                        icon: Icon(
                          _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: AppColors.mutedGray,
                          size: 20,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          setState(() => _obscureConfirm = !_obscureConfirm);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Switch: Log out from other devices
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Log out from other devices',
                            style: AppTheme.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ),
                        Switch(
                          value: _logoutOtherDevices,
                          activeThumbColor: AppColors.white,
                          activeTrackColor: AppColors.primaryOrange,
                          inactiveThumbColor: AppColors.mutedGray,
                          inactiveTrackColor: AppColors.inputBorder,
                          onChanged: (val) {
                            HapticFeedback.selectionClick();
                            setState(() => _logoutOtherDevices = val);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  PrimaryButton(
                    label: 'Update Password',
                    isLoading: _isLoading,
                    onPressed: _isFormValid ? _handleSubmit : () => _handleSubmit(),
                  ),
                  const SizedBox(height: 20),

                  // Hint Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.softCreamCard,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.key_outlined, color: AppColors.burntOrange, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Forgot your current password? Use Forgot password on the login screen.',
                            style: AppTheme.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementRow(String label, bool isMet) {
    return Row(
      children: [
        Icon(
          isMet ? Icons.check_circle_rounded : Icons.cancel_outlined,
          size: 16,
          color: isMet ? AppColors.availabilityGreen : AppColors.mutedGray,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTheme.inter(
            fontSize: 13,
            color: isMet ? AppColors.textCharcoal : AppColors.mutedGray,
            fontWeight: isMet ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
