import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:mrt_clone/core/network/api_client.dart';
import 'package:mrt_clone/core/network/token_storage.dart';
import 'package:mrt_clone/demo/demo_backend.dart';
import 'package:mrt_clone/features/ticket/data/models/payment_models.dart';
import 'package:mrt_clone/shared/models/mrt_station.dart';

/// Friday, 10:02 in Jakarta.
final fridayMorning = DateTime.utc(2026, 1, 9, 3, 2);

DemoBackend demoBackend({bool seedHistory = false, DateTime Function()? now}) => DemoBackend(
      now: now ?? () => fridayMorning,
      latency: Duration.zero,
      seedHistory: seedHistory,
    );

ApiClient demoClient(DemoBackend backend, {TokenStorage? tokens}) => ApiClient(
      tokenStorage: tokens ?? InMemoryTokenStorage(DemoBackend.sessionToken),
      httpClientAdapter: backend,
    );

/// An order between two demo stations, given by position on the line.
PaymentRequest order({
  int from = 0,
  int to = 10,
  int passengers = 1,
  bool isRoundTrip = false,
  bool addOnProteksi = false,
  String? voucherCode,
}) =>
    PaymentRequest(
      departureId: kDemoStations[from].id,
      destinationId: kDemoStations[to].id,
      passengers: passengers,
      isRoundTrip: isRoundTrip,
      addOnProteksi: addOnProteksi,
      voucherCode: voucherCode,
    );

/// Answers every request with [respond] and records what was sent.
class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter(this.respond);

  final (int, Object?) Function(RequestOptions options) respond;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) = respond(options);
    return ResponseBody.fromString(jsonEncode(body), status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}

/// A server that always fails with [message].
ApiClient failingClient(String message, {int status = 500, TokenStorage? tokens}) => ApiClient(
      tokenStorage: tokens ?? InMemoryTokenStorage('token'),
      httpClientAdapter: RecordingAdapter(
        (_) => (status, {'success': false, 'message': message, 'data': null}),
      ),
    );
