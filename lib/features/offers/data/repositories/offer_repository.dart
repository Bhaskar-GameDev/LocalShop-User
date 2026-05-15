import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../shared/models/commerce_offer.dart';

class OfferRepository {
  final ApiClient _apiClient;

  OfferRepository(this._apiClient);

  Future<List<CommerceOffer>> getActiveOffers() async {
    try {
      final response = await _apiClient.get('/offers/active');
      
      final apiResponse = ApiResponse.fromJson(
        response.data as Map<String, dynamic>,
        (json) => (json as List<dynamic>)
            .map((item) => CommerceOffer.fromJson(item as Map<String, dynamic>))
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
