import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/models/vendor.dart';

class VendorRepository {
  final ApiClient _apiClient;

  VendorRepository(this._apiClient);

  Future<List<Vendor>> getNearbyShops({
    required double lat,
    required double lng,
    double radius = 5000,
  }) async {
    try {
      final response = await _apiClient.get(
        '/shops/nearby',
        queryParameters: {
          'lat': lat,
          'lng': lng,
          'radius': radius,
        },
      );
      
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (json) => (json as List<dynamic>)
            .map((item) => Vendor.fromJson(item as Map<String, dynamic>))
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

  Future<Vendor?> getShopById(String id) async {
    try {
      final response = await _apiClient.get('/shops/$id');
      
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (json) => Vendor.fromJson(json as Map<String, dynamic>),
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
}
