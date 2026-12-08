import 'package:flutter/material.dart';
import 'customer_authentication/auth_screens.dart';
import 'partner_authentication/partner_auth_screens.dart';
import '../../app_theme.dart';

enum AccountTypeMode { register, login }
enum SelectedAccountType { customer, partner }

class AccountTypeScreen extends StatefulWidget {
  final AccountTypeMode mode;

  const AccountTypeScreen({
    super.key,
    required this.mode,
  });

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen> {
  SelectedAccountType? _selectedType;

  void _handleContinue() {
    if (_selectedType == null) return;

    if (_selectedType == SelectedAccountType.customer) {
      if (widget.mode == AccountTypeMode.register) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SignUpScreen()),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } else {
      if (widget.mode == AccountTypeMode.register) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PartnerRegisterScreen()),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PartnerLoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRegister = widget.mode == AccountTypeMode.register;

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

                    // Eyebrow
                    Text(
                      'Boo-KAA',
                      style: AppTheme.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.burntOrange,
                        letterSpacing: 1.2,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Headline
                    Text(
                      isRegister ? 'How will you use Boo-KAA?' : 'Log in as',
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
                      'Select an option below to continue.',
                      style: AppTheme.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.mutedGray,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Card 1: Customer
                    _AccountTypeCard(
                      title: 'Customer',
                      subtitle: 'Find and book tables at Kathmandu\'s top restaurants',
                      icon: Icons.restaurant_rounded,
                      isSelected: _selectedType == SelectedAccountType.customer,
                      onTap: () {
                        setState(() {
                          _selectedType = SelectedAccountType.customer;
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Card 2: Restaurant Partner
                    _AccountTypeCard(
                      title: 'Restaurant Partner',
                      subtitle: 'Manage your tables, bookings, and restaurant orders',
                      icon: Icons.storefront_rounded,
                      isSelected: _selectedType == SelectedAccountType.partner,
                      onTap: () {
                        setState(() {
                          _selectedType = SelectedAccountType.partner;
                        });
                      },
                    ),

                    const SizedBox(height: 40),

                    // Primary Continue Button
                    PrimaryButton(
                      label: 'Continue',
                      onPressed: _selectedType != null ? _handleContinue : () {},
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

class _AccountTypeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _AccountTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.softCreamCard : AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.primaryOrange : AppColors.inputBorder,
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppColors.primaryOrange.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryOrange
                    : AppColors.softCreamCard,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.textCharcoal : AppColors.burntOrange,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textCharcoal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTheme.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.mutedGray,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primaryOrange : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primaryOrange : AppColors.mutedGray,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: AppColors.textCharcoal,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
