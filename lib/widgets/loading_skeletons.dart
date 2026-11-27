import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_theme.dart';

const _skeletonBase = Color(0xFFE4E9E6);
const _skeletonHighlight = Color(0xFFF7F9F8);

/// Product cards displayed while a category's products are being fetched.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({
    super.key,
    this.itemCount = 6,
    this.mainAxisExtent,
    this.crossAxisSpacing = 12,
    this.mainAxisSpacing = 16,
    this.bottomPadding = 0,
  });

  final int itemCount;
  final double? mainAxisExtent;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return _ShimmerSkeleton(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: bottomPadding),
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: crossAxisSpacing,
          mainAxisSpacing: mainAxisSpacing,
          mainAxisExtent: mainAxisExtent,
          childAspectRatio: 0.57,
        ),
        itemBuilder: (context, index) => const _ProductCardPlaceholder(),
      ),
    );
  }
}

/// Placeholder for the featured card and category grid.
class CategoryListSkeleton extends StatelessWidget {
  const CategoryListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return _ShimmerSkeleton(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SkeletonBlock(width: 215, height: 34, radius: 8),
            const SizedBox(height: 9),
            const _SkeletonBlock(width: 250, height: 16, radius: 6),
            const SizedBox(height: 24),
            const _SkeletonBlock(
              width: double.infinity,
              height: 320,
              radius: 24,
            ),
            const SizedBox(height: 15),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) => const _SkeletonBlock(
                width: double.infinity,
                height: double.infinity,
                radius: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder for the order summary and checkout options.
class CartScreenSkeleton extends StatelessWidget {
  const CartScreenSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return _ShimmerSkeleton(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SkeletonBlock(width: 150, height: 36, radius: 8),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  const _SkeletonBlock(width: 150, height: 24, radius: 7),
                  const SizedBox(height: 20),
                  for (var index = 0; index < 2; index++) ...[
                    const _CartItemPlaceholder(),
                    if (index == 0) const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 20),
                  const _SkeletonBlock(
                    width: double.infinity,
                    height: 1,
                    radius: 1,
                  ),
                  const SizedBox(height: 18),
                  const _SkeletonBlock(
                    width: double.infinity,
                    height: 16,
                    radius: 6,
                  ),
                  const SizedBox(height: 12),
                  const _SkeletonBlock(
                    width: double.infinity,
                    height: 16,
                    radius: 6,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _SkeletonBlock(
              width: double.infinity,
              height: 184,
              radius: 24,
            ),
            const SizedBox(height: 20),
            const _SkeletonBlock(
              width: double.infinity,
              height: 180,
              radius: 24,
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerSkeleton extends StatelessWidget {
  const _ShimmerSkeleton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: _skeletonBase,
      highlightColor: _skeletonHighlight,
      period: const Duration(milliseconds: 1200),
      child: child,
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({
    required this.width,
    required this.height,
    required this.radius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _ProductCardPlaceholder extends StatelessWidget {
  const _ProductCardPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AspectRatio(
            aspectRatio: 4 / 3,
            child: _SkeletonBlock(
              width: double.infinity,
              height: double.infinity,
              radius: 0,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SkeletonBlock(
                    width: double.infinity,
                    height: 16,
                    radius: 5,
                  ),
                  const SizedBox(height: 8),
                  const _SkeletonBlock(width: 92, height: 14, radius: 5),
                  const Spacer(),
                  const _SkeletonBlock(width: 80, height: 19, radius: 5),
                  const Spacer(),
                  const _SkeletonBlock(
                    width: double.infinity,
                    height: 40,
                    radius: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItemPlaceholder extends StatelessWidget {
  const _CartItemPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _SkeletonBlock(width: 70, height: 70, radius: 10),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SkeletonBlock(
                width: double.infinity,
                height: 16,
                radius: 5,
              ),
              const SizedBox(height: 12),
              const _SkeletonBlock(width: 112, height: 32, radius: 16),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const _SkeletonBlock(width: 62, height: 18, radius: 5),
      ],
    );
  }
}
