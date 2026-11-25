import 'package:mtongamart/core/config/api_config.dart';

class Category {
  final String image;
  final String name;
  final String id;

  Category({required this.image, required this.name, required this.id});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    image: ApiConfig.mediaUrl((json['image'] ?? '').toString()),
    name: (json['name'] ?? 'No Name').toString(),
    id: (json['id'] ?? '').toString(),
  );
}
