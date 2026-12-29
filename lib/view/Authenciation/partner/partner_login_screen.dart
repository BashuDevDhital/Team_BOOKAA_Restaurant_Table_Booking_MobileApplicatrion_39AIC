import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart';
import '../../widgets/partner_widgets.dart';
import '../../partner/partner_shell.dart';
import '../account_type_screen.dart';
import 'partner_signup_screen.dart';

class PartnerLoginScreen extends StatefulWidget {
  const PartnerLoginScreen({super.key});

  @override
  State<PartnerLoginScreen> createState() => _PartnerLoginScreenState();
}

class _PartnerLoginScreenState extends State<PartnerLoginScreen> {
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  String? _contactError;
  String? _passwordError;

  @override
  void dispose() {
    _contactController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final vm = context.read<PartnerAuthViewModel>();
    vm.clearError();

    final contact = _contactController.text;
    final password = _passwordController.text;

    setState(() {
      _contactError = vm.validateContact(contact);
      _passwordError = password.isEmpty ? 'Password is required' : null;
    });

    if (_contactError != null || _passwordError != null) {
      return;
    }

    final success = await vm.logIn(
      contact: contact,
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

  Future<void> _handleForgotPassword() async {
    final vm = context.read<PartnerAuthViewModel>();
    vm.clearError();

    final initialEmail = _contactController.text.trim();
    final resetEmailController = TextEditingController(text: initialEmail);

    final email = await showDialog<String>(
      context: context,
      builder: (context) {
        String? dialogError;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.bgCream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                'Reset Password',
                style: AppTheme.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textCharcoal,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your restaurant email address to receive a password reset link.',
                    style: AppTheme.inter(
                      fontSize: 14,
                      color: AppColors.mutedGray,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Email address',
                    hint: 'you@example.com',
                    controller: resetEmailController,
                    keyboardType: TextInputType.emailAddress,
                    errorText: dialogError,
                    onChanged: (_) {
                      if (dialogError != null) {
                        setDialogState(() => dialogError = null);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: AppTheme.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedGray,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final inputEmail = resetEmailController.text.trim();
                    final err = vm.validateContact(inputEmail);
                    if (err != null) {
                      setDialogState(() => dialogError = err);
                      return;
                    }
                    Navigator.pop(context, inputEmail);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.burntOrange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Send Link',
                    style: AppTheme.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (email == null || email.isEmpty) return;

    final success = await vm.forgetPassword(email);

    if (!mounted) return;

    if (success) {
      Fluttertoast.showToast(
        msg: 'Password reset link sent to $email',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppColors.textCharcoal,
        textColor: Colors.white,
        fontSize: 14.0,
      );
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
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AccountTypeScreen(mode: AccountTypeMode.login),
                        ),
                      );
                    }
                  },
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
                      'Welcome back',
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
                      'Log in to manage your restaurant.',
                      style: AppTheme.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedGray,
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Global ViewModel error banner if any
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

                    // Email or Phone field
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

                    // Password field
                    AppTextField(
                      label: 'Password',
                      hint: 'Enter your password',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      errorText: _passwordError,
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

                    const SizedBox(height: 10),

                    // Forgot Password link
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _handleForgotPassword,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Forgot password?',
                          style: AppTheme.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.burntOrange,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Log in Button
                    PrimaryButton(
                      label: 'Log in',
                      isLoading: isLoading,
                      onPressed: _handleLogin,
                    ),

                    const SizedBox(height: 24),

                    // Link to Sign Up
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PartnerSignupScreen(),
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
                              const TextSpan(text: 'New restaurant? '),
                              TextSpan(
                                text: 'Register',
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
