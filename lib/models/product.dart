import 'package:mtongamart/core/config/api_config.dart';

class Product {
  final int id;
  final String image;
  final String name;
  final double price;
  final double rating;
  final int reviews;
  final String category;

  Product({
    this.id = 0,
    required this.image,
    required this.name,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawCategory = json['category'] ?? json['catergory'];
    return Product(
      id: json['id'] is num ? (json['id'] as num).toInt() : 0,
      image: ApiConfig.mediaUrl((json['image'] ?? '').toString()),
      name: (json['name'] ?? 'No Name').toString(),
      price: _doubleValue(json['price']),
      rating: _doubleValue(json['rating'] ?? json['rate']),
      reviews: _intValue(json['reviews'] ?? json['review']),
      category: rawCategory is Map
          ? (rawCategory['name'] ?? '').toString()
          : (rawCategory ?? '').toString(),
    );
  }
}

double _doubleValue(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse(value?.toString() ?? '') ?? 0;
int _intValue(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
