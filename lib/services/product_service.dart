import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';
import '../models/product_model.dart';
import 'api_config.dart';

class ProductService {
  Future<List<Product>> fetchProducts({
    String? category,
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final params = <String, String>{
        'page': '$page',
        'per_page': '$perPage',
      };
      if (category != null && category != 'All') {
        params['category'] = category;
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/products')
          .replace(queryParameters: params);
      final response =
          await http.get(uri, headers: await ApiConfig.authHeaders());

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['data'] ?? data['products'] ?? [];
        return list.map((e) => Product.fromJson(e)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<List<Product>> fetchAllProducts() async {
    final all = <Product>[];
    for (var page = 1; page <= 5; page++) {
      final batch = await fetchProducts(page: page, perPage: 20);
      if (batch.isEmpty) break;
      all.addAll(batch);
      if (batch.length < 20) break;
    }
    return all;
  }

  Future<Product> fetchProduct(int id) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/products/$id'),
      headers: await ApiConfig.authHeaders(),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Product.fromJson(data['data'] ?? data);
    }
    throw Exception('Product not found: $id');
  }

  Future<List<String>> fetchCategories() async {
    final categories = await fetchCategoryModels();
    return categories.map((c) => c.name).toList();
  }

  Future<List<CategoryModel>> fetchCategoryModels() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/categories'),
        headers: await ApiConfig.authHeaders(),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List list = data['data'] ?? data['categories'] ?? [];
        return list.map((e) => CategoryModel.fromJson(e)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
