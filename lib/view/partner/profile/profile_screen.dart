import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../app_theme.dart';
import '../../../viewmodel/partner/partner_auth_view_model.dart';
import '../../../viewmodel/partner/partner_shell_view_model.dart';
import '../../../viewmodel/partner/profile_view_model.dart';
import '../../Authenciation/partner/partner_login_screen.dart';
import '../../customer/profile/avatar_picker_sheet.dart';
import 'add_menu_item_sheet.dart';
import 'add_table_sheet.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _showAllTables = false;
  bool _showAllMenu = false;

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return 'R';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[parts.length - 1][0]}'.toUpperCase();
  }

  void _openPhotoSheet(BuildContext context) {
    final authVm = context.read<PartnerAuthViewModel>();
    final currentPath = authVm.currentAccount?.photoPath;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AvatarPickerSheet(
        hasCurrentPhoto: currentPath != null && currentPath.isNotEmpty,
        onPhotoSelected: (file) {
          authVm.updatePhotoPath(file.path);
        },
        onPhotoRemoved: () {
          authVm.updatePhotoPath(null);
        },
        onError: (msg) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(msg),
              backgroundColor: AppColors.errorRed,
            ),
          );
        },
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Log out',
            style: AppTheme.dmSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          content: Text(
            'Are you sure you want to log out of your restaurant account?',
            style: AppTheme.inter(
              fontSize: 14,
              color: AppColors.mutedGray,
            ),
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
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final authVm = context.read<PartnerAuthViewModel>();
                final shellVm = context.read<PartnerShellViewModel>();

                await authVm.logOut();
                shellVm.selectTab(0);

                if (context.mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PartnerLoginScreen(),
                    ),
                    (route) => false,
                  );
                }
              },
              child: Text(
                'Log out',
                style: AppTheme.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.errorRed,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<PartnerAuthViewModel>();
    final profileVm = context.watch<ProfileViewModel>();
    final account = authVm.currentAccount;

    final name = account?.name ?? 'Restaurant Name';
    final contact = account?.contact ?? 'No contact info';
    final photoPath = account?.photoPath;
    final opensStr = account != null ? account.opensAt.format(context) : '10:00 AM';
    final closesStr = account != null ? account.closesAt.format(context) : '10:00 PM';

    final tablesList = profileVm.tables;
    final visibleTables = _showAllTables
        ? tablesList
        : tablesList.take(5).toList();

    final menuList = profileVm.menuItems;
    final visibleMenu = _showAllMenu
        ? menuList
        : menuList.take(5).toList();

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: 100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR RESTAURANT',
                style: AppTheme.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.burntOrange,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Profile',
                style: AppTheme.dmSans(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.inputBorder, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textCharcoal.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: AppColors.softCreamCard,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primaryOrange
                                      .withValues(alpha: 0.3),
                                  width: 2,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              alignment: Alignment.center,
                              child: photoPath != null && photoPath.isNotEmpty
                                  ? Image.file(
                                      File(photoPath),
                                      width: 76,
                                      height: 76,
                                      fit: BoxFit.cover,
                                    )
                                  : Text(
                                      _getInitials(name),
                                      style: AppTheme.dmSans(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.burntOrange,
                                      ),
                                    ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () => _openPhotoSheet(context),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOrange,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.white,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt_rounded,
                                    size: 14,
                                    color: AppColors.textCharcoal,
                                  ),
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
                                name,
                                style: AppTheme.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textCharcoal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                contact,
                                style: AppTheme.inter(
                                  fontSize: 13,
                                  color: AppColors.mutedGray,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.moodSage,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Open $opensStr - $closesStr',
                                  style: AppTheme.inter(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.greenText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: AppColors.inputBorder),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 42,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EditProfileScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 16,
                          color: AppColors.textCharcoal,
                        ),
                        label: Text(
                          'Edit Profile',
                          style: AppTheme.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textCharcoal,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.bgCream,
                          side: const BorderSide(
                            color: AppColors.inputBorder,
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  _StatTile(
                    label: 'Tables',
                    value: '${profileVm.tableCount}',
                    icon: Icons.table_restaurant_rounded,
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    label: 'Seats',
                    value: '${profileVm.totalSeats}',
                    icon: Icons.event_seat_rounded,
                  ),
                  const SizedBox(width: 10),
                  _StatTile(
                    label: 'Menu items',
                    value: '${profileVm.menuItemCount}',
                    icon: Icons.restaurant_menu_rounded,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.inputBorder, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tables',
                                style: AppTheme.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Customers can book these tables.',
                                style: AppTheme.inter(
                                  fontSize: 12,
                                  color: AppColors.mutedGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const AddTableSheet(),
                            );
                          },
                          icon: const Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: AppColors.burntOrange,
                          ),
                          label: Text(
                            'Add table',
                            style: AppTheme.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (tablesList.isEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          'No tables yet. Add your first table.',
                          style: AppTheme.inter(
                            fontSize: 13,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ),
                    ] else ...[
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: visibleTables.length,
                        separatorBuilder: (context, index) => const Divider(
                          color: AppColors.inputBorder,
                          height: 16,
                        ),
                        itemBuilder: (context, index) {
                          final table = visibleTables[index];
                          return Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: const BoxDecoration(
                                  color: AppColors.softCreamCard,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.table_restaurant_rounded,
                                  size: 18,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Table ${table.number}',
                                  style: AppTheme.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textCharcoal,
                                  ),
                                ),
                              ),
                              Text(
                                '${table.seats} seats',
                                style: AppTheme.inter(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.mutedGray,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      if (tablesList.length > 5) ...[
                        const SizedBox(height: 12),
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _showAllTables = !_showAllTables;
                              });
                            },
                            child: Text(
                              _showAllTables
                                  ? 'Show less'
                                  : 'Show all (${tablesList.length})',
                              style: AppTheme.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.burntOrange,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.inputBorder, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Menu',
                                style: AppTheme.dmSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textCharcoal,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Customers see this when they pre-order.',
                                style: AppTheme.inter(
                                  fontSize: 12,
                                  color: AppColors.mutedGray,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const AddMenuItemSheet(),
                            );
                          },
                          icon: const Icon(
                            Icons.add_rounded,
                            size: 16,
                            color: AppColors.burntOrange,
                          ),
                          label: Text(
                            'Add item',
                            style: AppTheme.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.burntOrange,
                            ),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (menuList.isEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          'No menu items yet. Add your first item.',
                          style: AppTheme.inter(
                            fontSize: 13,
                            color: AppColors.mutedGray,
                          ),
                        ),
                      ),
                    ] else ...[
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: visibleMenu.length,
                        separatorBuilder: (context, index) => const Divider(
                          color: AppColors.inputBorder,
                          height: 16,
                        ),
                        itemBuilder: (context, index) {
                          final item = visibleMenu[index];
                          return Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: AppTheme.dmSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textCharcoal,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Rs. ${item.price}',
                                style: AppTheme.dmSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.burntOrange,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      if (menuList.length > 5) ...[
                        const SizedBox(height: 12),
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _showAllMenu = !_showAllMenu;
                              });
                            },
                            child: Text(
                              _showAllMenu
                                  ? 'Show less'
                                  : 'Show all (${menuList.length})',
                              style: AppTheme.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.burntOrange,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.inputBorder, width: 1),
                ),
                child: ListTile(
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFEBEE),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      size: 20,
                      color: AppColors.errorRed,
                    ),
                  ),
                  title: Text(
                    'Log out',
                    style: AppTheme.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.errorRed,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    size: 22,
                    color: AppColors.mutedGray,
                  ),
                  onTap: () => _confirmLogout(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.inputBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.textCharcoal.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.softCreamCard,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: AppColors.burntOrange),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: AppTheme.dmSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textCharcoal,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: AppTheme.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedGray,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
