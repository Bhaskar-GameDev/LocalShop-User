import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/models/product.dart';

class ProductRepository {
  final ApiClient _apiClient;

  ProductRepository(this._apiClient);

  Future<List<Product>> getProducts({
    String? shopId,
    String? categoryId,
    String? query,
  }) async {
    try {
      final response = await _apiClient.get(
        '/products',
        queryParameters: {
          if (shopId != null) 'shopId': shopId,
          if (categoryId != null) 'categoryId': categoryId,
          if (query != null) 'query': query,
        },
      );
      
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (json) => (json as List<dynamic>)
            .map((item) => Product.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
      
      return apiResponse.data ?? [];
    } on DioException catch (e) {
      if (e.response != null) {
        final error = ApiError.fromJson(e.response!.data as Map<String, dynamic>);
        throw error.message;
      }
      rethrow;
    }
  }

  Future<Product?> getProductById(String id) async {
    try {
      final response = await _apiClient.get('/products/$id');
      
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (json) => Product.fromJson(json as Map<String, dynamic>),
      );
      
      return apiResponse.data;
    } on DioException catch (e) {
      if (e.response != null) {
        final error = ApiError.fromJson(e.response!.data as Map<String, dynamic>);
        throw error.message;
      }
      rethrow;
    }
  }

  Future<List<Product>> getNearbyProducts({
    required double lat,
    required double lng,
    double radius = 5000,
    String? query,
    String? categoryId,
  }) async {
    try {
      final response = await _apiClient.get(
        '/search/products-nearby',
        queryParameters: {
          'lat': lat,
          'lng': lng,
          'radius': radius,
          if (query != null) 'query': query,
          if (categoryId != null) 'categoryId': categoryId,
        },
      );
      
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (json) => (json as List<dynamic>)
            .map((item) => Product.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
      
      return apiResponse.data ?? [];
    } on DioException catch (e) {
      if (e.response != null) {
        final error = ApiError.fromJson(e.response!.data as Map<String, dynamic>);
        throw error.message;
      }
      rethrow;
    }
  }
}
