import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _contactController;

  late TimeOfDay _opensAt;
  late TimeOfDay _closesAt;

  String? _nameError;
  String? _addressError;
  String? _contactError;
  String? _hoursError;

  @override
  void initState() {
    super.initState();
    final account = context.read<PartnerAuthViewModel>().currentAccount;
    _nameController = TextEditingController(text: account?.name ?? '');
    _addressController = TextEditingController(text: account?.address ?? '');
    _contactController = TextEditingController(text: account?.contact ?? '');
    _opensAt = account?.opensAt ?? const TimeOfDay(hour: 10, minute: 0);
    _closesAt = account?.closesAt ?? const TimeOfDay(hour: 22, minute: 0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _contactController.dispose();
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
      address: address,
      contact: contact,
      opensAt: _opensAt,
      closesAt: _closesAt,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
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
                      'Update your profile information visible to customers.',
                      style: AppTheme.inter(
                        fontSize: 14,
                        color: AppColors.mutedGray,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (vm.errorMessage != null &&
                        vm.state == ViewState.error) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.errorRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: AppColors.errorRed, width: 1),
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
                    AppTextField(
                      label: 'Restaurant address',
                      hint: 'e.g. Thamel Marg, Kathmandu',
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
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
