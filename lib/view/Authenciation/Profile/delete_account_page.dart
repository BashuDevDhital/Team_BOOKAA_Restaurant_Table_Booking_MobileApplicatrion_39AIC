import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Widgets/app_theme.dart';

class DeleteAccountPage extends StatefulWidget {
  final VoidCallback onDeleted;

  const DeleteAccountPage({
    super.key,
    required this.onDeleted,
  });

  @override
  State<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends State<DeleteAccountPage> {
  String? _selectedReason;
  final TextEditingController _otherReasonController = TextEditingController();
  final TextEditingController _confirmTextController = TextEditingController();

  bool _isConfirmed = false;
  bool _isLoading = false;

  final List<String> _reasons = [
    'I don\'t use the app',
    'Privacy concerns',
    'Found a better app',
    'Too many notifications',
    'Other',
  ];

  @override
  void dispose() {
    _otherReasonController.dispose();
    _confirmTextController.dispose();
    super.dispose();
  }

  bool get _canDelete {
    final reasonOk = _selectedReason != null;
    final textOk = _confirmTextController.text.trim() == 'DELETE';
    final checkboxOk = _isConfirmed;
    return reasonOk && textOk && checkboxOk;
  }

  void _confirmDeletion() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F), size: 28),
            const SizedBox(width: 10),
            Text(
              'Delete Account?',
              style: AppTheme.dmSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textCharcoal,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to permanently delete your Boo-KAA account? All data will be wiped immediately.',
          style: AppTheme.inter(fontSize: 14, color: AppColors.textCharcoal),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: AppTheme.inter(fontWeight: FontWeight.w600, color: AppColors.mutedGray),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _isLoading = true);

              await Future.delayed(const Duration(seconds: 1));

              if (!mounted) return;

              // Clear controllers
              _otherReasonController.clear();
              _confirmTextController.clear();

              widget.onDeleted();

              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Your account has been deleted',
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
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: Text(
              'Delete',
              style: AppTheme.inter(fontWeight: FontWeight.w700, color: AppColors.white),
            ),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Semantics(
                      button: true,
                      label: 'Back to edit profile',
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
                            'DANGER ZONE',
                            style: AppTheme.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFD32F2F),
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            'Delete account',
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
                const SizedBox(height: 20),

                // Warning Banner Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Color(0xFFD32F2F), size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'This action is permanent and can\'t be undone.',
                          style: AppTheme.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFD32F2F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Section 1: What will be deleted
                Text(
                  'What will be deleted:',
                  style: AppTheme.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textCharcoal,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    children: [
                      _buildDeletedItemRow(Icons.person_outline_rounded, 'Your profile details & dining preferences'),
                      const Divider(height: 16, color: AppColors.inputBorder),
                      _buildDeletedItemRow(Icons.history_rounded, 'Active & past booking history'),
                      const Divider(height: 16, color: AppColors.inputBorder),
                      _buildDeletedItemRow(Icons.bookmark_border_rounded, 'Saved favorite restaurants'),
                      const Divider(height: 16, color: AppColors.inputBorder),
                      _buildDeletedItemRow(Icons.star_border_rounded, 'Submitted reviews & ratings'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Section 2: Why are you leaving?
                Text(
                  'Why are you leaving?',
                  style: AppTheme.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textCharcoal,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    children: _reasons.map((reason) {
                      return RadioListTile<String>(
                        title: Text(
                          reason,
                          style: AppTheme.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        value: reason,
                        groupValue: _selectedReason,
                        activeColor: AppColors.primaryOrange,
                        onChanged: (val) {
                          HapticFeedback.selectionClick();
                          setState(() => _selectedReason = val);
                        },
                      );
                    }).toList(),
                  ),
                ),

                if (_selectedReason == 'Other') ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: TextField(
                      controller: _otherReasonController,
                      maxLength: 150,
                      maxLines: 2,
                      style: AppTheme.inter(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Tell us a bit more (optional)...',
                        hintStyle: AppTheme.inter(color: AppColors.mutedGray),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),

                // Section 3: Confirmation Fields
                Text(
                  'To confirm, type DELETE below:',
                  style: AppTheme.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textCharcoal,
                  ),
                ),
                const SizedBox(height: 8),
                AppTextField(
                  label: '',
                  hint: 'Type DELETE in capital letters',
                  controller: _confirmTextController,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _isConfirmed,
                        activeColor: const Color(0xFFD32F2F),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        onChanged: (val) {
                          HapticFeedback.selectionClick();
                          setState(() => _isConfirmed = val ?? false);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'I understand this will permanently delete my account.',
                        style: AppTheme.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textCharcoal,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Delete Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _canDelete && !_isLoading ? _confirmDeletion : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD32F2F),
                      disabledBackgroundColor: const Color(0xFFFFCDD2),
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                            ),
                          )
                        : Text(
                            'Delete My Account',
                            style: AppTheme.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),

                // Secondary Button: Keep my account
                SecondaryButton(
                  label: 'Keep My Account',
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeletedItemRow(IconData icon, String label) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFFFFEBEE),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18, color: const Color(0xFFD32F2F)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: AppTheme.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textCharcoal,
            ),
          ),
        ),
      ],
    );
  }
}
