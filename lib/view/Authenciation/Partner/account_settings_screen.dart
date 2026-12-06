import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../partner/settings/partner_photo_sheet.dart';
import '../../../viewmodel/partner/partner_profile_view_model.dart';
import '../Dashboard/auth_screens.dart';
import '../Widgets/app_theme.dart';
import '../Widgets/partner_widgets.dart';
import 'partner_models.dart';

// =============================================================================
// 1. ACCOUNT SETTINGS SCREEN
// =============================================================================
class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final account = PartnerSession.instance.currentAccount;
    final session = PartnerSession.instance;

    String getInitials(String name) {
      final parts = name.trim().split(' ');
      if (parts.isEmpty || parts[0].isEmpty) return 'BK';
      if (parts.length == 1) {
        return parts[0].length >= 2
            ? parts[0].substring(0, 2).toUpperCase()
            : parts[0].toUpperCase();
      }
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }

    final profileVm = context.watch<PartnerProfileViewModel>();
    final photoPath = profileVm.partnerPhotoPath;
    final partnerName = account?.fullName ?? 'Bishal Nepal';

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
                    'Account Settings',
                    style: AppTheme.dmSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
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
                    // Profile Header Card with Tappable Photo Picker
                    GestureDetector(
                      onTap: () {
                        showPartnerPhotoSheet(
                          context: context,
                          title: 'Profile Photo',
                          isLogo: false,
                          currentPhotoPath: photoPath,
                        );
                      },
                      child: PartnerCardContainer(
                        child: Row(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: const BoxDecoration(
                                    color: AppColors.darkCard,
                                    shape: BoxShape.circle,
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  alignment: Alignment.center,
                                  child: photoPath != null &&
                                          File(photoPath).existsSync()
                                      ? Image.file(
                                          File(photoPath),
                                          width: 60,
                                          height: 60,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => Text(
                                            getInitials(partnerName),
                                            style: AppTheme.dmSans(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        )
                                      : Text(
                                          getInitials(partnerName),
                                          style: AppTheme.dmSans(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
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
                                      size: 12,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    partnerName,
                                    style: AppTheme.dmSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textCharcoal,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    account?.email ?? 'cloud@cafe.com',
                                    style: AppTheme.dmSans(
                                      fontSize: 13,
                                      color: AppColors.mutedGray,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '+977 ${account?.phone ?? '9801234567'}',
                                    style: AppTheme.dmSans(
                                      fontSize: 12,
                                      color: AppColors.burntOrange,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        'Your photo identifies you in Boo-KAA Partner.',
                        style: AppTheme.dmSans(
                          fontSize: 12,
                          color: AppColors.mutedGray,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Security Group
                    Text(
                      'Security & Credentials',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 10),

                    PartnerCardContainer(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.burntOrange,
                              size: 20,
                            ),
                            title: Text(
                              'Change password',
                              style: AppTheme.dmSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.mutedGray,
                              size: 20,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ChangePasswordScreen(),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 1, color: AppColors.inputBorder),
                          SwitchListTile(
                            secondary: const Icon(
                              Icons.security_rounded,
                              color: AppColors.burntOrange,
                              size: 20,
                            ),
                            title: Text(
                              'Two-step login',
                              style: AppTheme.dmSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            subtitle: Text(
                              'Require SMS code when signing in from new device',
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                color: AppColors.mutedGray,
                              ),
                            ),
                            value: session.isTwoFactorEnabled,
                            activeThumbColor: AppColors.primaryOrange,
                            onChanged: (val) {
                              setState(() {
                                session.isTwoFactorEnabled = val;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Notifications Group
                    Text(
                      'Notification Preferences',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 10),

                    PartnerCardContainer(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: Text(
                              'Booking alerts',
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            subtitle: Text(
                              'Instant alerts for new table bookings & cancellations',
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                color: AppColors.mutedGray,
                              ),
                            ),
                            value: session.notifyBookings,
                            activeThumbColor: AppColors.primaryOrange,
                            onChanged: (val) {
                              setState(() {
                                session.notifyBookings = val;
                              });
                            },
                          ),
                          const Divider(height: 1, color: AppColors.inputBorder),
                          SwitchListTile(
                            title: Text(
                              'Order notifications',
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            subtitle: Text(
                              'Live alerts for incoming food pre-orders',
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                color: AppColors.mutedGray,
                              ),
                            ),
                            value: session.notifyOrders,
                            activeThumbColor: AppColors.primaryOrange,
                            onChanged: (val) {
                              setState(() {
                                session.notifyOrders = val;
                              });
                            },
                          ),
                          const Divider(height: 1, color: AppColors.inputBorder),
                          SwitchListTile(
                            title: Text(
                              'Payment receipts',
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textCharcoal,
                              ),
                            ),
                            subtitle: Text(
                              'Daily summary of settled table revenue',
                              style: AppTheme.dmSans(
                                fontSize: 12,
                                color: AppColors.mutedGray,
                              ),
                            ),
                            value: session.notifyPayments,
                            activeThumbColor: AppColors.primaryOrange,
                            onChanged: (val) {
                              setState(() {
                                session.notifyPayments = val;
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Language Selector
                    Text(
                      'App Language',
                      style: AppTheme.dmSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textCharcoal,
                      ),
                    ),
                    const SizedBox(height: 10),

                    PartnerCardContainer(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.language_rounded,
                                color: AppColors.burntOrange,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Display Language',
                                style: AppTheme.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                            ],
                          ),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: session.selectedLanguage,
                              style: AppTheme.dmSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.burntOrange,
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'English',
                                  child: Text('English'),
                                ),
                                DropdownMenuItem(
                                  value: 'नेपाली',
                                  child: Text('नेपाली'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    session.selectedLanguage = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Sign Out Button
                    PartnerCardContainer(
                      padding: EdgeInsets.zero,
                      child: ListTile(
                        onTap: () => _confirmSignOut(context),
                        leading: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.errorRed,
                          size: 22,
                        ),
                        title: Text(
                          'Sign out from partner account',
                          style: AppTheme.dmSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.errorRed,
                          ),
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

  void _confirmSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Sign out?',
          style: AppTheme.dmSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textCharcoal,
          ),
        ),
        content: Text(
          'You will be signed out of your partner dashboard.',
          style: AppTheme.dmSans(
            fontSize: 14,
            color: AppColors.mutedGray,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedGray,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              PartnerSession.instance.resetSession();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => const WelcomeScreen(),
                ),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Sign out',
              style: AppTheme.dmSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// 2. CHANGE PASSWORD SCREEN
// =============================================================================
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  String? _currentError;
  String? _newError;
  String? _confirmError;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleChangePassword() {
    setState(() {
      _currentError = null;
      _newError = null;
      _confirmError = null;
    });

    final currentPass = _currentPasswordController.text;
    final newPass = _newPasswordController.text;
    final confirmPass = _confirmPasswordController.text;

    bool isValid = true;

    if (currentPass.isEmpty) {
      _currentError = 'Current password is required';
      isValid = false;
    }

    final passwordRegExp = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{8,}$');
    if (!passwordRegExp.hasMatch(newPass)) {
      _newError =
          'Password must be at least 8 characters with a letter and a number';
      isValid = false;
    }

    if (confirmPass != newPass) {
      _confirmError = 'Passwords do not match';
      isValid = false;
    }

    if (isValid) {
      setState(() {
        _isLoading = true;
      });

      // TODO: Call Flask API to update partner password (POST /api/partner/change-password)
      Future.delayed(const Duration(milliseconds: 600), () {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password updated successfully!'),
            backgroundColor: AppColors.availabilityGreen,
          ),
        );

        Navigator.pop(context);
      });
    }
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
                    'Change Password',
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
                    AppTextField(
                      label: 'Current password',
                      hint: 'Enter current password',
                      controller: _currentPasswordController,
                      obscureText: _obscureCurrent,
                      errorText: _currentError,
                      onChanged: (_) {
                        if (_currentError != null) {
                          setState(() => _currentError = null);
                        }
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureCurrent
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.mutedGray,
                          size: 22,
                        ),
                        onPressed: () =>
                            setState(() => _obscureCurrent = !_obscureCurrent),
                      ),
                    ),

                    const SizedBox(height: 18),

                    AppTextField(
                      label: 'New password',
                      hint: 'Create new password',
                      controller: _newPasswordController,
                      obscureText: _obscureNew,
                      errorText: _newError,
                      helperText: _newError == null
                          ? 'Use at least 8 characters with a letter and a number.'
                          : null,
                      onChanged: (_) {
                        if (_newError != null) setState(() => _newError = null);
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureNew
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.mutedGray,
                          size: 22,
                        ),
                        onPressed: () =>
                            setState(() => _obscureNew = !_obscureNew),
                      ),
                    ),

                    const SizedBox(height: 18),

                    AppTextField(
                      label: 'Confirm new password',
                      hint: 'Confirm new password',
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      errorText: _confirmError,
                      onChanged: (_) {
                        if (_confirmError != null) {
                          setState(() => _confirmError = null);
                        }
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.mutedGray,
                          size: 22,
                        ),
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                    ),

                    const SizedBox(height: 32),

                    PrimaryButton(
                      label: 'Update password',
                      isLoading: _isLoading,
                      onPressed: _handleChangePassword,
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
