import 'package:flutter/material.dart';
import 'models/product.dart';
import 'product_details.dart';
import 'service/api_service.dart';
import 'theme/app_theme.dart';
import 'widgets/loading_skeletons.dart';
import 'widgets/store_widgets.dart';
import 'cards/product_card.dart';

class Landing extends StatefulWidget {
  const Landing({super.key});
  @override
  State<Landing> createState() => _LandingState();
}

class _LandingState extends State<Landing> {
  final productService = ProductService();
  final _searchController = TextEditingController();
  List<Product> products = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final result = await productService.getProducts();
      if (!mounted) return;
      setState(() {
        products = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.screen,
      10,
      AppSpacing.screen,
      24,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSearchField(controller: _searchController),
        const SizedBox(height: AppSpacing.section),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Featured products',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: loadProducts,
              child: const Text(
                'See all',
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (isLoading)
          const ProductGridSkeleton(
            mainAxisExtent: 306,
            crossAxisSpacing: 14,
            mainAxisSpacing: 22,
            bottomPadding: 24,
          )
        else if (errorMessage != null)
          _ProductLoadMessage(
            icon: Icons.cloud_off_outlined,
            message: 'Could not load products.',
            detail: errorMessage!,
            actionLabel: 'Try again',
            onAction: loadProducts,
          )
        else if (products.isEmpty)
          const _ProductLoadMessage(
            icon: Icons.inventory_2_outlined,
            message: 'No products available right now.',
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 22,
              mainAxisExtent: 306,
            ),
            itemBuilder: (context, index) {
              final product = products[index];
              return ProductCard(
                name: product.name,
                imageUrl: product.image,
                price: 'MKW ${_formatPrice(product.price)}',
                rating: product.rating,
                reviewCount: product.reviews,
                subtitle: product.category,
                onAdd: () async => addProductToCart(context, product),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetails(product: product),
                  ),
                ),
              );
            },
          ),
      ],
    ),
  );
}

String _formatPrice(double value) => value
    .toStringAsFixed(0)
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

class _ProductLoadMessage extends StatelessWidget {
  const _ProductLoadMessage({
    required this.icon,
    required this.message,
    this.detail,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String message;
  final String? detail;
  final String? actionLabel;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      child: Column(
        children: [
          Icon(icon, size: 44, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (detail != null) ...[
            const SizedBox(height: 6),
            Text(
              detail!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh),
              label: Text(actionLabel!),
            ),
          ],
        ],
      ),
    ),
  );
}
