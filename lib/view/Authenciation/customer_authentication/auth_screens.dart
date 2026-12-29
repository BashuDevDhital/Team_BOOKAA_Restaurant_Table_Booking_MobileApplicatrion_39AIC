import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../model/customer/user_model.dart';
import '../../../viewmodel/customer/user_view_model.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart';
import '../../partner/partner_shell.dart';
import '../account_type_screen.dart';
import '../../customer/dashboard/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    // Progress bar animation over 2.2 seconds
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward();

    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    final splashMinWait = Future.delayed(const Duration(milliseconds: 2500));

    Widget targetScreen = const WelcomeScreen();

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final uid = currentUser.uid;
      try {
        final partnerVm = Provider.of<PartnerAuthViewModel>(context, listen: false);
        final partnerAccount = await partnerVm.loadCurrentAccount();

        if (partnerAccount != null) {
          targetScreen = const PartnerShell();
        } else {
          if (!mounted) return;
          final userVm = Provider.of<UserViewModel>(context, listen: false);
          await userVm.getUserById(uid);

          if (userVm.users != null) {
            final userName = (userVm.users?.name != null && userVm.users!.name.isNotEmpty)
                ? userVm.users!.name.split(' ').first
                : 'User';
            targetScreen = HomeScreen(userName: userName);
          } else {
            await FirebaseAuth.instance.signOut();
            targetScreen = const WelcomeScreen();
          }
        }
      } catch (_) {
        targetScreen = const WelcomeScreen();
      }
    }

    await splashMinWait;

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => targetScreen),
      );
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),

            // Centered Logo
            const Center(
              child: AppLogoWidget(width: 240),
            ),

            const SizedBox(height: 28),

            // Eyebrow Label
            Text(
              'GOOD FOOD. BETTER PLANS.',
              style: AppTheme.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.burntOrange,
                letterSpacing: 1.2,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            // Main Headline
            Text(
              'Your next table awaits.',
              style: AppTheme.inter(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppColors.textCharcoal,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
            ),

            const Spacer(flex: 3),

            // Animated Progress Bar (48x4, rounded)
            Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBorder,
                borderRadius: BorderRadius.circular(2),
              ),
              child: AnimatedBuilder(
                animation: _progressController,
                builder: (context, child) {
                  return FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _progressController.value,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryOrange,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 28),

            // Bottom Brand Name (always written "Boo-KAA")
            Text(
              'Boo-KAA',
              style: AppTheme.inter(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.mutedGray,
                letterSpacing: 1.0,
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final totalHeight = mediaQuery.size.height;
    final photoHeight = totalHeight * 0.55;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: Stack(
        children: [
          // Top ~55% Full-bleed restaurant photo
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: photoHeight,
            child: Image.asset(
              'assets/images/restaurant_hero.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Stylish fallback photo placeholder
                return Container(
                  color: const Color(0xFF23201C),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Opacity(
                          opacity: 0.15,
                          child: Icon(
                            Icons.restaurant,
                            size: 160,
                            color: AppColors.primaryOrange,
                          ),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_dining,
                              size: 48,
                              color: AppColors.primaryOrange,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Kathmandu Dining',
                              style: AppTheme.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.bgCream,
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
          ),

          // Bottom card overlapping the photo
          Positioned(
            top: photoHeight - 32,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              decoration: const BoxDecoration(
                color: AppColors.bgCream,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const AppLogoWidget(width: 140),
                  const SizedBox(height: 16),
                  Text(
                    'Book a table at Kathmandu\'s finest restaurants in seconds.',
                    style: AppTheme.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedGray,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  PrimaryButton(
                    label: 'Get Started',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AccountTypeScreen(
                            mode: AccountTypeMode.register,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    bool isValid = true;

    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      _emailError = 'Please enter a valid email address';
      isValid = false;
    }

    if (password.isEmpty) {
      _passwordError = 'Password cannot be empty';
      isValid = false;
    }

    if (isValid) {
      final vm = Provider.of<UserViewModel>(context, listen: false);
      final success = await vm.login(email, password);

      if (!mounted) return;

      if (success) {
        Fluttertoast.showToast(
          msg: "Login successful!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );

        final userName = (vm.users?.name != null && vm.users!.name.isNotEmpty)
            ? vm.users!.name.split(' ').first
            : 'User';

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(userName: userName),
          ),
        );
      } else {
        Fluttertoast.showToast(
          msg: vm.error ?? 'Login failed. Please check your credentials.',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    }
  }

  void _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      Fluttertoast.showToast(
        msg: 'Please enter a valid email address first.',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.orange,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    final vm = Provider.of<UserViewModel>(context, listen: false);
    final success = await vm.forgetPassword(email);

    if (!mounted) return;

    if (success) {
      Fluttertoast.showToast(
        msg: "Password reset link sent to $email!",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.green,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } else {
      Fluttertoast.showToast(
        msg: vm.error ?? "Failed to send reset email.",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();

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

                    Text(
                      'Welcome back',
                      style: AppTheme.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Log in to find your next favourite table.',
                      style: AppTheme.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedGray,
                      ),
                    ),

                    const SizedBox(height: 32),

                    AppTextField(
                      label: 'Email address',
                      hint: 'you@example.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      errorText: _emailError,
                      onChanged: (_) {
                        if (_emailError != null) {
                          setState(() => _emailError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 20),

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

                    const SizedBox(height: 12),

                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: _handleForgotPassword,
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

                    const SizedBox(height: 28),

                    PrimaryButton(
                      label: 'Log in',
                      isLoading: vm.loading,
                      onPressed: _handleLogin,
                    ),

                    const SizedBox(height: 24),

                    Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SignUpScreen(),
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
                              const TextSpan(text: 'New to Boo-KAA? '),
                              TextSpan(
                                text: 'Create an account',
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

                    const SizedBox(height: 36),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.softCreamCard,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A seat for every occasion.',
                            style: AppTheme.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textCharcoal,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Discover. Reserve. Enjoy.',
                            style: AppTheme.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.mutedGray,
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
          ],
        ),
      ),
    );
  }
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  String? _nameError;
  String? _emailError;
  String? _phoneError;
  String? _passwordError;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignUp() async {
    setState(() {
      _nameError = null;
      _emailError = null;
      _phoneError = null;
      _passwordError = null;
    });

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;

    bool isValid = true;

    if (name.isEmpty) {
      _nameError = 'Full name is required';
      isValid = false;
    }

    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      _emailError = 'Please enter a valid email address';
      isValid = false;
    }

    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
    if (phone.isEmpty || digitsOnly.length != 10) {
      _phoneError = 'Enter a valid 10-digit mobile number';
      isValid = false;
    }

    if (password.length < 8) {
      _passwordError = 'Password must be at least 8 characters';
      isValid = false;
    }

    if (isValid) {
      final vm = Provider.of<UserViewModel>(context, listen: false);
      final success = await vm.register(email, password);

      if (!mounted) return;

      if (success) {
        final userId = vm.userId ?? "";
        final userModel = UserModel(
          id: userId,
          name: name,
          contact: phone,
          email: email,
        );

        final response = await vm.addUser(userId, userModel);

        if (!mounted) return;

        if (response) {
          Fluttertoast.showToast(
            msg: "Registration successful! Please log in.",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.green,
            textColor: Colors.white,
            fontSize: 16.0,
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginScreen(),
            ),
          );
        } else {
          Fluttertoast.showToast(
            msg: vm.error ?? "Failed to save user profile.",
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Colors.red,
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      } else {
        Fluttertoast.showToast(
          msg: vm.error ?? "Registration failed. Try again.",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();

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
                  onPressed: () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AccountTypeScreen(mode: AccountTypeMode.register),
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

                    Text(
                      'Your table starts here',
                      style: AppTheme.inter(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textCharcoal,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Create an account to make your first booking.',
                      style: AppTheme.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedGray,
                      ),
                    ),

                    const SizedBox(height: 28),

                    AppTextField(
                      label: 'Full name',
                      hint: 'Enter your full name',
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
                      label: 'Email address',
                      hint: 'you@example.com',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      errorText: _emailError,
                      onChanged: (_) {
                        if (_emailError != null) {
                          setState(() => _emailError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    AppTextField(
                      label: 'Phone number',
                      hint: 'Enter your phone number',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      errorText: _phoneError,
                      onChanged: (_) {
                        if (_phoneError != null) {
                          setState(() => _phoneError = null);
                        }
                      },
                    ),

                    const SizedBox(height: 18),

                    AppTextField(
                      label: 'Password',
                      hint: 'Create a password',
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      errorText: _passwordError,
                      helperText: _passwordError == null ? 'Use at least 8 characters.' : null,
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

                    PrimaryButton(
                      label: 'Create account',
                      isLoading: vm.loading,
                      onPressed: _handleSignUp,
                    ),

                    const SizedBox(height: 24),

                    Center(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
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
