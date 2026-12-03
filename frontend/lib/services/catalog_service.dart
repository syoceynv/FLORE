import 'package:dio/dio.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import 'api_client.dart';
import 'image_upload.dart';

class CatalogService {
  final ApiClient _api = ApiClient.instance;

  Future<List<CategoryModel>> categories() => _api.guard(() async {
        final res = await _api.dio.get('/categories');
        return unwrapList(res).map(CategoryModel.fromJson).toList();
      });

  Future<void> createCategory(String name, String description) =>
      _api.guard(() async {
        await _api.dio.post('/categories',
            data: {'name': name, 'description': description});
      });

  Future<void> updateCategory(int id, String name, String description) =>
      _api.guard(() async {
        await _api.dio.put('/categories/$id',
            data: {'name': name, 'description': description});
      });

  Future<void> deleteCategory(int id) => _api.guard(() async {
        await _api.dio.delete('/categories/$id');
      });

  Future<List<ProductModel>> products({int? categoryId, String? search}) =>
      _api.guard(() async {
        final params = <String, dynamic>{};
        if (categoryId != null) params['category_id'] = categoryId;
        if (search != null && search.trim().isNotEmpty) {
          params['search'] = search.trim();
        }
        final res = await _api.dio.get('/products', queryParameters: params);
        return unwrapList(res).map(ProductModel.fromJson).toList();
      });

  FormData _productForm({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    PickedImage? image,
  }) {
    final form = FormData.fromMap(<String, dynamic>{
      'category_id': categoryId.toString(),
      'name': name,
      'description': description,
      'price': price.toStringAsFixed(0),
    });
    if (image != null) {
      form.files.add(MapEntry('image', image.toMultipart()));
    }
    return form;
  }

  Future<void> createProduct({
    required int categoryId,
    required String name,
    required String description,
    required double price,
    PickedImage? image,
  }) =>
      _api.guard(() async {
        await _api.dio.post('/products',
            data: _productForm(
                categoryId: categoryId,
                name: name,
                description: description,
                price: price,
                image: image));
      });

  Future<void> updateProduct(
    int id, {
    required int categoryId,
    required String name,
    required String description,
    required double price,
    PickedImage? image,
  }) =>
      _api.guard(() async {
        await _api.dio.put('/products/$id',
            data: _productForm(
                categoryId: categoryId,
                name: name,
                description: description,
                price: price,
                image: image));
      });

  Future<void> deleteProduct(int id) => _api.guard(() async {
        await _api.dio.delete('/products/$id');
      });
}
