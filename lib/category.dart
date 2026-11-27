import 'package:flutter/material.dart';
import 'cards/category_card.dart';
import 'models/category.dart';
import 'product.dart';
import 'service/category_api.dart';
import 'theme/app_theme.dart';
import 'widgets/loading_skeletons.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final categoryService = CategoryApi();
  List<Category> categories = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final result = await categoryService.getCategories();
      if (!mounted) return;
      setState(() {
        categories = _orderedCategories(result);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load categories: $e'),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  List<Category> _orderedCategories(List<Category> source) {
    const order = [
      'phone',
      'fashion',
      'beauty',
      'home',
      'electronic',
      'sport',
      'grocer',
    ];
    final result = [...source];
    result.sort((a, b) {
      int rank(Category value) {
        final name = value.name.toLowerCase();
        final index = order.indexWhere((key) => name.contains(key));
        return index < 0 ? order.length : index;
      }

      return rank(a).compareTo(rank(b));
    });
    return result;
  }

  void _openCategory(Category category) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) =>
          ProductScreen(categoryId: category.id, categoryName: category.name),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const CategoryListSkeleton();
    if (errorMessage != null && categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            const Text('Could not load categories'),
            const SizedBox(height: 12),
            TextButton(
              onPressed: loadCategories,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.grid_view_outlined,
              size: 50,
              color: AppColors.muted,
            ),
            const SizedBox(height: 12),
            const Text('No categories available'),
            TextButton(onPressed: loadCategories, child: const Text('Retry')),
          ],
        ),
      );
    }
    final featured = categories.first;
    final remaining = categories.skip(1).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        10,
        AppSpacing.screen,
        24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shop by category',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 176,
            width: double.infinity,
            child: CategoryCard(
              category: featured,
              featured: true,
              onTap: () => _openCategory(featured),
            ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < remaining.length; i++)
                    SizedBox(
                      width: remaining.length.isOdd && i == remaining.length - 1
                          ? constraints.maxWidth
                          : tileWidth,
                      height: 132,
                      child: CategoryCard(
                        category: remaining[i],
                        onTap: () => _openCategory(remaining[i]),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
