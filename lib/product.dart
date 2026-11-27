import 'package:flutter/material.dart';
import 'cards/product_card.dart';
import 'models/product.dart';
import 'service/category_api.dart';
import 'product_details.dart';
import 'theme/app_theme.dart';
import 'widgets/loading_skeletons.dart';

class ProductScreen extends StatefulWidget {
  final String categoryName;
  final String categoryId;

  const ProductScreen({
    super.key,
    required this.categoryName,
    required this.categoryId,
  });

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final productService = CategoryApi();

  List<Product> products = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final result = await productService.getProductsByCategory(
        widget.categoryId,
      );
      if (!mounted) return;
      setState(() {
        products = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        errorMessage = error.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.paper,
      appBar: AppBar(
        backgroundColor: AppTheme.paper,
        foregroundColor: AppTheme.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.ink),
        titleSpacing: 0, // Better alignment with back button
        title: Text(
          widget.categoryName,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: isLoading
          ? const SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: ProductGridSkeleton(),
            )
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppTheme.error,
                    ),
                    const SizedBox(height: 12),
                    const Text('Could not load products'),
                    const SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.mutedInk),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: loadProducts,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          : products.isEmpty
          ? const Center(child: Text('No products available in this category'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.57,
                        ),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return ProductCard(
                        name: product.name,
                        imageUrl: product.image,
                        price: 'MWK ${product.price.toStringAsFixed(0)}',
                        rating: product.rating,
                        reviewCount: product.reviews,
                        subtitle: product.category,
                        onAdd: () async => addProductToCart(context, product),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProductDetails(product: product),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
