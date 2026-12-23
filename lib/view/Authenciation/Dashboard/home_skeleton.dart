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

class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row Skeleton
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Bone(width: 44, height: 44, borderRadius: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Bone(width: 70, height: 11),
                    SizedBox(height: 4),
                    Bone(width: 120, height: 14),
                  ],
                ),
                Bone(width: 44, height: 44, borderRadius: 22),
              ],
            ),
            const SizedBox(height: 20),

            // Greeting Section Skeleton
            const Bone(width: 120, height: 14),
            const SizedBox(height: 6),
            const Bone(width: 220, height: 32),
            const SizedBox(height: 6),
            const Bone(width: 180, height: 32),
            const SizedBox(height: 20),

            // Search Bar Skeleton
            const Bone(width: double.infinity, height: 54, borderRadius: 20),
            const SizedBox(height: 20),

            // AI Banner Card Skeleton
            const Bone(width: double.infinity, height: 110, borderRadius: 24),
            const SizedBox(height: 28),

            // Mood Section Skeleton
            const Bone(width: 160, height: 20),
            const SizedBox(height: 14),
            const Row(
              children: [
                Bone(width: 76, height: 76, borderRadius: 20),
                SizedBox(width: 14),
                Bone(width: 76, height: 76, borderRadius: 20),
                SizedBox(width: 14),
                Bone(width: 76, height: 76, borderRadius: 20),
              ],
            ),
            const SizedBox(height: 28),

            // Available Near You Section Skeleton
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Bone(width: 180, height: 20),
                Bone(width: 60, height: 14),
              ],
            ),
            const SizedBox(height: 14),
            const Row(
              children: [
                Bone(width: 240, height: 220, borderRadius: 24),
                SizedBox(width: 16),
                Bone(width: 80, height: 220, borderRadius: 24),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
