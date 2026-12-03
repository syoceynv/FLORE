import '../utils/format.dart';

class ProductModel {
  final int id;
  final int categoryId;
  final String categoryName;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> j) => ProductModel(
        id: asInt(j['id']),
        categoryId: asInt(j['category_id']),
        categoryName: (j['category_name'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
        price: asDouble(j['price']),
        imageUrl: asNullableString(j['image_url']),
      );
}
