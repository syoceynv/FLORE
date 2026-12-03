import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/api_client.dart';
import '../services/catalog_service.dart';
import '../services/image_upload.dart';

class CatalogProvider extends ChangeNotifier {
  final CatalogService _service = CatalogService();

  List<CategoryModel> categories = [];
  List<ProductModel> products = [];
  bool loading = false;
  String? error;

  int? selectedCategoryId;
  String searchQuery = '';

  Future<void> loadAll() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait<dynamic>([
        _service.categories(),
        _service.products(categoryId: selectedCategoryId, search: searchQuery),
      ]);
      categories = results[0] as List<CategoryModel>;
      products = results[1] as List<ProductModel>;
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> loadProducts() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      products = await _service.products(
          categoryId: selectedCategoryId, search: searchQuery);
    } on ApiException catch (e) {
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> selectCategory(int? id) {
    selectedCategoryId = id;
    return loadProducts();
  }

  Future<void> search(String q) {
    searchQuery = q;
    return loadProducts();
  }

  // ----- Admin: produk -----
  Future<String?> saveProduct({
    int? id,
    required int categoryId,
    required String name,
    required String description,
    required double price,
    PickedImage? image,
  }) async {
    try {
      if (id == null) {
        await _service.createProduct(
            categoryId: categoryId,
            name: name,
            description: description,
            price: price,
            image: image);
      } else {
        await _service.updateProduct(id,
            categoryId: categoryId,
            name: name,
            description: description,
            price: price,
            image: image);
      }
      await loadAll();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> deleteProduct(int id) async {
    try {
      await _service.deleteProduct(id);
      await loadAll();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ----- Admin: kategori -----
  Future<String?> saveCategory({
    int? id,
    required String name,
    required String description,
  }) async {
    try {
      if (id == null) {
        await _service.createCategory(name, description);
      } else {
        await _service.updateCategory(id, name, description);
      }
      await loadAll();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> deleteCategory(int id) async {
    try {
      await _service.deleteCategory(id);
      if (selectedCategoryId == id) selectedCategoryId = null;
      await loadAll();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  void reset() {
    categories = [];
    products = [];
    selectedCategoryId = null;
    searchQuery = '';
    error = null;
    notifyListeners();
  }
}
