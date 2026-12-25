import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';
import '../models/payment_models.dart';
import '../models/voucher_quote.dart';

class VoucherRepository {
  final ApiClient _apiClient;

  VoucherRepository({required this._apiClient});

  /// Previews the discount [code] gives on [order]. Nothing is redeemed until
  /// the payment is created.
  Future<VoucherQuote> apply(String code, PaymentRequest order) async {
    try {
      final response = await _apiClient.dio.post('/vouchers/apply', data: {
        'code': code,
        'departureId': order.departureId,
        'destinationId': order.destinationId,
        'passengers': order.passengers,
        'isRoundTrip': order.isRoundTrip,
        'addOnProteksi': order.addOnProteksi,
      });
      return VoucherQuote.fromJson(response.data['data']);
    } on DioException catch (e) {
      final data = e.response?.data;
      final message = data is Map ? data['message'] : null;
      throw Exception(message ?? e.message ?? 'Network error occurred');
    }
  }
}
