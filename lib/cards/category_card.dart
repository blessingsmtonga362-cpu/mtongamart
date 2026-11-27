import 'package:flutter/material.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';

class CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;
  final bool featured;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.featured = false,
  });

  Color get _color {
    final name = category.name.toLowerCase();
    if (name.contains('phone')) {
      return AppColors.phones;
    }
    if (name.contains('fashion') || name.contains('apparel')) {
      return AppColors.fashion;
    }
    if (name.contains('beauty')) {
      return AppColors.beauty;
    }
    if (name.contains('home') || name.contains('living')) {
      return AppColors.home;
    }
    if (name.contains('electronic')) {
      return AppColors.electronics;
    }
    if (name.contains('sport')) {
      return AppColors.sports;
    }
    if (name.contains('grocer')) {
      return AppColors.groceries;
    }
    return AppColors.tint;
  }

  IconData get _icon {
    final name = category.name.toLowerCase();
    if (name.contains('phone')) {
      return Icons.phone_iphone_outlined;
    }
    if (name.contains('fashion') || name.contains('apparel')) {
      return Icons.checkroom_outlined;
    }
    if (name.contains('beauty')) {
      return Icons.sanitizer_outlined;
    }
    if (name.contains('home') || name.contains('living')) {
      return Icons.chair_outlined;
    }
    if (name.contains('electronic')) {
      return Icons.headphones_outlined;
    }
    if (name.contains('sport')) {
      return Icons.sports_basketball_outlined;
    }
    if (name.contains('grocer')) {
      return Icons.local_grocery_store_outlined;
    }
    return Icons.category_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final image = category.image;
    return Material(
      color: _color,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Positioned.fill(
              child: image.isNotEmpty
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: .05),
                      Colors.black.withValues(alpha: .62),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: featured ? 18 : 14,
              right: featured ? 18 : 14,
              bottom: featured ? 18 : 14,
              child: Text(
                category.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: featured ? 22 : 15.5,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                  shadows: const [
                    Shadow(color: Colors.black54, blurRadius: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Center(child: Icon(
    _icon,
    size: featured ? 80 : 56,
    color: AppColors.navy.withValues(alpha: .55),
  ));
}
