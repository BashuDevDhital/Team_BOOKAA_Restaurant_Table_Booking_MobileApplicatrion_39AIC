import 'package:flutter/material.dart';
import '../Widgets/app_theme.dart';

class Shimmer extends StatefulWidget {
  final Widget child;

  const Shimmer({
    super.key,
    required this.child,
  });

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                AppColors.inputBorder,
                AppColors.softCreamCard,
                AppColors.inputBorder,
              ],
              stops: const [0.1, 0.5, 0.9],
              begin: Alignment(-1.0 + (_controller.value * 3), -0.3),
              end: Alignment(1.0 + (_controller.value * 3), 0.3),
              tileMode: TileMode.clamp,
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}

class Bone extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const Bone({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.inputBorder,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Bone(width: 80, height: 14),
            const SizedBox(height: 6),
            const Bone(width: 140, height: 32),
            const SizedBox(height: 20),

            // Profile Header Card Skeleton
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: const Column(
                children: [
                  Row(
                    children: [
                      Bone(width: 76, height: 76, borderRadius: 38),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Bone(width: 150, height: 20),
                            SizedBox(height: 8),
                            Bone(width: 180, height: 14),
                            SizedBox(height: 10),
                            Bone(width: 100, height: 20, borderRadius: 10),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Divider(height: 1, color: AppColors.inputBorder),
                  SizedBox(height: 12),
                  Bone(width: double.infinity, height: 42, borderRadius: 16),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Stats Row Skeleton
            const Row(
              children: [
                Expanded(child: Bone(width: double.infinity, height: 90, borderRadius: 20)),
                SizedBox(width: 12),
                Expanded(child: Bone(width: double.infinity, height: 90, borderRadius: 20)),
                SizedBox(width: 12),
                Expanded(child: Bone(width: double.infinity, height: 90, borderRadius: 20)),
              ],
            ),
            const SizedBox(height: 28),

            // Section 1 Skeleton
            const Bone(width: 160, height: 22),
            const SizedBox(height: 12),
            const Bone(width: double.infinity, height: 140, borderRadius: 24),
            const SizedBox(height: 28),

            // Section 2 Skeleton
            const Bone(width: 130, height: 22),
            const SizedBox(height: 12),
            const Bone(width: double.infinity, height: 180, borderRadius: 24),
          ],
        ),
      ),
    );
  }
}
