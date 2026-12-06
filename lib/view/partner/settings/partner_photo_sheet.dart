import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../viewmodel/partner/partner_profile_view_model.dart';
import '../../Authenciation/Widgets/app_theme.dart';

void showPartnerPhotoSheet({
  required BuildContext context,
  required String title,
  required bool isLogo,
  required String? currentPhotoPath,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => _PartnerPhotoSheetContent(
      title: title,
      isLogo: isLogo,
      currentPhotoPath: currentPhotoPath,
    ),
  );
}

class _PartnerPhotoSheetContent extends StatelessWidget {
  final String title;
  final bool isLogo;
  final String? currentPhotoPath;

  const _PartnerPhotoSheetContent({
    required this.title,
    required this.isLogo,
    required this.currentPhotoPath,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.read<PartnerProfileViewModel>();

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.inputBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            title,
            style: AppTheme.dmSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 16),

          // Option 1: Take Photo
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.softCreamCard,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: AppColors.burntOrange,
                size: 20,
              ),
            ),
            title: Text(
              'Take photo',
              style: AppTheme.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textCharcoal,
              ),
            ),
            onTap: () async {
              Navigator.pop(context);
              final ok = isLogo
                  ? await vm.pickRestaurantLogo(ImageSource.camera)
                  : await vm.pickPartnerPhoto(ImageSource.camera);
              if (context.mounted && !ok && vm.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(vm.errorMessage!),
                    backgroundColor: AppColors.errorRed,
                  ),
                );
              }
            },
          ),

          // Option 2: Choose from Gallery
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.softCreamCard,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.burntOrange,
                size: 20,
              ),
            ),
            title: Text(
              'Choose from gallery',
              style: AppTheme.dmSans(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textCharcoal,
              ),
            ),
            onTap: () async {
              Navigator.pop(context);
              final ok = isLogo
                  ? await vm.pickRestaurantLogo(ImageSource.gallery)
                  : await vm.pickPartnerPhoto(ImageSource.gallery);
              if (context.mounted && !ok && vm.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(vm.errorMessage!),
                    backgroundColor: AppColors.errorRed,
                  ),
                );
              }
            },
          ),

          // Option 3: Remove Photo (if present)
          if (currentPhotoPath != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorRed.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.errorRed,
                  size: 20,
                ),
              ),
              title: Text(
                'Remove photo',
                style: AppTheme.dmSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.errorRed,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                if (isLogo) {
                  await vm.removeRestaurantLogo();
                } else {
                  await vm.removePartnerPhoto();
                }
              },
            ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
