import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart';
import '../../widgets/partner_widgets.dart';
import '../../partner/partner_shell.dart';
import 'partner_login_screen.dart';

class PartnerSignupScreen extends StatefulWidget {
  const PartnerSignupScreen({super.key});

  @override
  State<PartnerSignupScreen> createState() => _PartnerSignupScreenState();
}

class _PartnerSignupScreenState extends State<PartnerSignupScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();

  TimeOfDay _opensAt = const TimeOfDay(hour: 10, minute: 0);
  TimeOfDay _closesAt = const TimeOfDay(hour: 22, minute: 0);
  bool _obscurePassword = true;

  String? _nameError;
  String? _addressError;
  String? _contactError;
  String? _hoursError;
  String? _passwordError;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    _passwordController.dispose();
    super.dispose();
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

  Future<void> _handleSignUp() async {
    final vm = context.read<PartnerAuthViewModel>();
    vm.clearError();

    final name = _nameController.text;
    final address = _addressController.text;
    final contact = _contactController.text;
    final password = _passwordController.text;

    setState(() {
      _nameError = vm.validateName(name);
      _addressError = vm.validateAddress(address);
      _contactError = vm.validateContact(contact);
      _hoursError = vm.validateOpeningHours(_opensAt, _closesAt);
      _passwordError = vm.validatePassword(password);
    });

    if (_nameError != null ||
        _addressError != null ||
        _contactError != null ||
        _hoursError != null ||
        _passwordError != null) {
      return;
    }

    final success = await vm.signUp(
      name: name,
      address: address,
      contact: contact,
      opensAt: _opensAt,
      closesAt: _closesAt,
      password: password,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const PartnerShell()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PartnerAuthViewModel>();
    final isLoading = vm.state == ViewState.loading;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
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

                    // Partner Pill
                    const PartnerPillHeader(),

                    const SizedBox(height: 12),

                    // Headline
                    Text(
                      'Register your restaurant',
                      style: AppTheme.inter(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                        height: 1.15,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Subtitle
                    Text(
                      'Tell us the basics to start receiving bookings.',
                      style: AppTheme.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedGray,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Global ViewModel error banner if any
                    if (vm.errorMessage != null && vm.state == ViewState.error) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.errorRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.errorRed, width: 1),
                        ),
                        child: Text(
                          vm.errorMessage!,
                          style: AppTheme.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.errorRed,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 1. Restaurant Name
                    AppTextField(
                      label: 'Restaurant name',
                      hint: 'e.g. Cloud Cafe',
                      controller: _nameController,
                      errorText: _nameError,
                      onChanged: (_) {
                        if (_nameError != null) {
                          setState(() => _nameError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    // 2. Restaurant Address
                    AppTextField(
                      label: 'Restaurant address',
                      hint: 'e.g. Thamel Marg, Ward 26, Kathmandu',
                      controller: _addressController,
                      errorText: _addressError,
                      onChanged: (_) {
                        if (_addressError != null) {
                          setState(() => _addressError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    // 3. Email or Phone Number
                    AppTextField(
                      label: 'Email or phone number',
                      hint: 'you@example.com or 98XXXXXXXX',
                      controller: _contactController,
                      keyboardType: TextInputType.emailAddress,
                      helperText: _contactError == null ? 'We use this to log you in' : null,
                      errorText: _contactError,
                      onChanged: (_) {
                        if (_contactError != null) {
                          setState(() => _contactError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    // 4. Opening Hours (Side by side fields)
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
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

                    // 5. Password
                    AppTextField(
                      label: 'Password',
                      hint: 'Create a password',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      errorText: _passwordError,
                      helperText: _passwordError == null ? 'Must be at least 8 characters' : null,
                      onChanged: (_) {
                        if (_passwordError != null) {
                          setState(() => _passwordError = null);
                        }
                      },
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppColors.mutedGray,
                          size: 22,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Create Account Button
                    PrimaryButton(
                      label: 'Create account',
                      isLoading: isLoading,
                      onPressed: _handleSignUp,
                    ),

                    const SizedBox(height: 24),

                    // Link to Login
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PartnerLoginScreen(),
                            ),
                          );
                        },
                        child: RichText(
                          text: TextSpan(
                            style: AppTheme.inter(
                              fontSize: 14,
                              color: AppColors.textCharcoal,
                            ),
                            children: [
                              const TextSpan(text: 'Already have an account? '),
                              TextSpan(
                                text: 'Log in',
                                style: AppTheme.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
