import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Reusable Shimmer Loading Placeholder Widget
class ShimmerCardLoading extends StatelessWidget {
  final double imageHeight;
  final EdgeInsetsGeometry padding;

  const ShimmerCardLoading({
    super.key,
    this.imageHeight = 200,
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: imageHeight, color: Colors.white),
            const SizedBox(height: 16),
            Container(height: 12, color: Colors.white),
            const SizedBox(height: 8),
            Container(height: 12, width: 200, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
