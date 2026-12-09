import 'package:flutter/material.dart';
import '../Widgets/app_theme.dart';
import 'queue_service.dart';

Future<void> showJoinQueueSheet(
  BuildContext context, {
  required String restaurantName,
  required String location,
}) async {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.bgCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
          const SizedBox(height: 20),
          Text(
            'Join Queue',
            style: AppTheme.dmSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textCharcoal,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$restaurantName • $location',
            style: AppTheme.inter(fontSize: 13, color: AppColors.mutedGray),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Join Queue',
            onPressed: () {
              QueueService.instance.joinQueue(
                restaurantName: restaurantName,
                location: location,
              );
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    ),
  );
}
