import 'package:flutter_test/flutter_test.dart';
import 'package:mrt_clone/config/app_config.dart';
import 'package:mrt_clone/core/network/api_client.dart';
import 'package:mrt_clone/core/network/token_storage.dart';
import 'package:mrt_clone/features/auth/data/repository/auth_repository_impl.dart';
import 'package:mrt_clone/features/ticket/data/repositories/payment_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/voucher_repository.dart';

import 'support/fakes.dart';

/// What the app sends to the real Express API.
void main() {
  late RecordingAdapter server;
  late InMemoryTokenStorage tokens;
  late ApiClient client;

  setUp(() {
    tokens = InMemoryTokenStorage('jwt');
    server = RecordingAdapter((options) => (200, {'success': true, 'data': <String, dynamic>{}}));
    client = ApiClient(tokenStorage: tokens, httpClientAdapter: server);
  });

  test('uses the configured backend and sends the token', () async {
    await PaymentRepository(apiClient: client).getTransactionStatus('MRT-1');
    final request = server.requests.single;
    expect(request.uri.toString(), '${AppConfig.apiBaseUrl}/transactions/MRT-1');
    expect(request.headers['Authorization'], 'Bearer jwt');
  });

  test('sends no Authorization header when signed out', () async {
    await tokens.deleteToken();
    await PaymentRepository(apiClient: client).getTransactionStatus('MRT-1');
    expect(server.requests.single.headers, isNot(contains('Authorization')));
  });

  test('creates a payment with the order and voucher', () async {
    await PaymentRepository(apiClient: client)
        .createPayment(order(to: 3, passengers: 2, isRoundTrip: true, voucherCode: 'HEMAT3K'));
    final request = server.requests.single;
    expect((request.method, request.path), ('POST', '/payments/create'));
    expect(request.data, {
      'departureId': 'LJR-01',
      'destinationId': 'LJR-04',
      'passengers': 2,
      'isRoundTrip': true,
      'addOnProteksi': false,
      'voucherCode': 'HEMAT3K',
    });
  });

  test('previews a voucher on /vouchers/apply', () async {
    await VoucherRepository(apiClient: client).apply('HEMAT3K', order());
    final request = server.requests.single;
    expect((request.method, request.path), ('POST', '/vouchers/apply'));
    expect(request.data, containsPair('code', 'HEMAT3K'));
  });

  test('logs in with phone number and PIN, and stores the token', () async {
    server = RecordingAdapter((_) => (200, {
          'success': true,
          'data': {
            'token': 'new-jwt',
            'user': {'_id': '1', 'fullName': 'A', 'email': 'a@example.com', 'phoneNumber': '1'},
          },
        }));
    client = ApiClient(tokenStorage: tokens, httpClientAdapter: server);
    final user = await AuthRepositoryImpl(apiClient: client, tokenStorage: tokens).login('1', '000000');
    expect(user.fullName, 'A');
    expect(server.requests.single.path, '/auth/login');
    expect(server.requests.single.data, {'phoneNumber': '1', 'pin': '000000'});
    expect(await tokens.getToken(), 'new-jwt');
  });
}
