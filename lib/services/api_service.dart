import 'package:dio/dio.dart';

import '../models/product.dart';

class ApiService {
  ApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://dummyjson.com',
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Content-Type': 'application/json'},
        ),
      );
  final Dio _dio;

  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _dio.post(
      '/auth/login',
      data: {'username': username, 'password': password},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }

  Future<List<Product>> getProducts({String query = ''}) async {
    final response = await _dio.get(
      query.trim().isEmpty ? '/products?limit=0' : '/products/search',
      queryParameters: query.trim().isEmpty ? null : {'q': query.trim()},
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    return (data['products'] as List? ?? [])
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Product> getProduct(int id) async {
    final response = await _dio.get('/products/$id');
    return Product.fromJson(Map<String, dynamic>.from(response.data as Map));
  }

  Future<Map<String, dynamic>> createDemoCart({
    required int userId,
    required List<Map<String, int>> products,
  }) async {
    final response = await _dio.post(
      '/carts/add',
      data: {'userId': userId, 'products': products},
    );
    return Map<String, dynamic>.from(response.data as Map);
  }
}
