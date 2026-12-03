import '../utils/format.dart';

class CategoryModel {
  final int id;
  final String name;
  final String? description;
  final int productCount;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
    this.productCount = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
        id: asInt(j['id']),
        name: (j['name'] ?? '').toString(),
        description: asNullableString(j['description']),
        productCount: asInt(j['product_count']),
      );
}
