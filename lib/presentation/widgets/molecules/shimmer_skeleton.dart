import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerSkeleton extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final EdgeInsets? margin;

  const ShimmerSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Shimmer.fromColors(
      baseColor: isDark 
          ? Colors.grey.shade800 
          : Colors.grey.shade300,
      highlightColor: isDark 
          ? Colors.grey.shade700 
          : Colors.grey.shade100,
      period: const Duration(milliseconds: 1200),
      child: Container(
        width: width,
        height: height,
        margin: margin,
        decoration: BoxDecoration(
          color: isDark 
              ? Colors.grey.shade800 
              : Colors.grey.shade300,
          borderRadius: borderRadius ?? BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class ShimmerCard extends StatelessWidget {
  const ShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const ShimmerSkeleton(width: 48, height: 48, borderRadius: BorderRadius.all(Radius.circular(12))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ShimmerSkeleton(width: double.infinity, height: 16, margin: EdgeInsets.only(bottom: 8)),
                      const ShimmerSkeleton(width: 120, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const ShimmerSkeleton(width: double.infinity, height: 12, margin: EdgeInsets.only(bottom: 8)),
            const ShimmerSkeleton(width: 200, height: 12),
          ],
        ),
      ),
    );
  }
}

class ShimmerList extends StatelessWidget {
  final int itemCount;
  
  const ShimmerList({
    super.key,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(
          itemCount,
          (index) => const ShimmerCard(),
        ),
      ),
    );
  }
}

/// Shimmer list optimized for use inside Expanded widgets
class ShimmerListExpanded extends StatelessWidget {
  final int itemCount;
  
  const ShimmerListExpanded({
    super.key,
    this.itemCount = 3,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: List.generate(
          itemCount,
          (index) => const ShimmerCard(),
        ),
      ),
    );
  }
}
