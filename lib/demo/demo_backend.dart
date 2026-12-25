import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../shared/models/mrt_station.dart';
import 'demo_schedule.dart';
import 'demo_vouchers.dart';

/// In-memory stand-in for the Express API (`mrt-clone-mern`).
///
/// It plugs in below Dio, so repositories, JSON parsing and BLoCs are the same
/// code that talks to the real server. Routes, response shapes, fares, voucher
/// rules and error messages follow the backend. State lives in memory and is
/// lost on reload.
class DemoBackend implements HttpClientAdapter {
  DemoBackend({
    DateTime Function()? now,
    this.latency = const Duration(milliseconds: 350),
    bool seedHistory = true,
  }) : _now = now ?? DateTime.now {
    if (seedHistory) _seed();
  }

  static const sessionToken = 'demo-session';
  static const demoPhone = '81200000000';

  final DateTime Function() _now;
  final Duration latency;
  final _random = Random(7);
  final _vouchers = buildDemoVouchers();

  /// Newest first.
  final _transactions = <Map<String, dynamic>>[];
  int _sequence = 0;

  Map<String, dynamic> _user = {
    '_id': 'demo-user',
    'fullName': 'Demo Traveller',
    'email': 'traveller@example.com',
    'phoneNumber': demoPhone,
    'age': 28,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    try {
      final (status, data) = _route(options);
      return _respond(status, {'success': true, 'message': 'OK', 'data': data});
    } on DemoApiError catch (e) {
      return _respond(e.status, {'success': false, 'message': e.message, 'data': null});
    }
  }

  @override
  void close({bool force = false}) {}

  ResponseBody _respond(int status, Map<String, dynamic> body) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  // ── Routes ─────────────────────────────────────────────────────────────────

  (int, Object?) _route(RequestOptions options) {
    final path = options.path;
    final body = options.data is Map ? Map<String, dynamic>.from(options.data as Map) : <String, dynamic>{};
    final query = options.queryParameters;

    // Public routes
    switch ((options.method, path)) {
      case ('POST', '/auth/login'):
        return (200, {'token': sessionToken, 'user': _user});
      case ('POST', '/auth/register'):
        return (201, _user);
      case ('POST', '/payments/webhook'):
        return (200, _handleWebhook(body['external_id'], body['status']));
      case ('GET', final p) when p.startsWith('/schedules/'):
        return (200, demoStationSchedule(p.substring('/schedules/'.length), _now()));
    }

    if (options.headers['Authorization'] != 'Bearer $sessionToken') {
      throw const DemoApiError(401, 'You are not logged in! Please log in to get access.');
    }

    switch ((options.method, path)) {
      case ('GET', '/users/me'):
        return (200, _user);
      case ('PUT', '/auth/profile'):
        _user = {..._user, ...body};
        return (200, _user);
      case ('DELETE', '/auth/account'):
        return (200, null);
      case ('POST', '/vouchers/apply'):
        final gross = _grossFare(body);
        final (voucher, discount) = _validateVoucher(body['code'], gross);
        return (200, {
          'grossAmount': gross,
          'code': voucher.code,
          'description': voucher.description,
          'discountAmount': discount,
          'finalAmount': gross - discount,
        });
      case ('POST', '/payments/create'):
        return (201, _createPayment(body));
      case ('GET', '/tickets/active'):
        return (200, _tickets('ACTIVE'));
      case ('GET', '/tickets/history'):
        return (200, _paginate('tickets', _tickets('USED'), query));
      case ('GET', '/transactions/pending'):
        return (200, _withStatus('PENDING'));
      case ('GET', '/transactions'):
        return (200, _paginate('transactions', _withStatus(query['status']), query));
      case ('GET', final p) when p.startsWith('/transactions/'):
        return (200, _find(p.substring('/transactions/'.length)));
    }
    throw DemoApiError(404, 'Route not found: ${options.method} $path');
  }

  // ── Simulated payment page ─────────────────────────────────────────────────

  /// Data for the simulated invoice page.
  Map<String, dynamic> invoice(String orderId) => Map.unmodifiable(_find(orderId));

  /// What the payment gateway's webhook would report for this order.
  void settleInvoice(String orderId, {required bool paid}) =>
      _handleWebhook(orderId, paid ? 'PAID' : 'EXPIRED');

  // ── Business rules ─────────────────────────────────────────────────────────

  int _grossFare(Map<String, dynamic> order) {
    final from = kDemoStations.indexWhere((s) => s.id == order['departureId']);
    final to = kDemoStations.indexWhere((s) => s.id == order['destinationId']);
    if (from < 0 || to < 0) throw const DemoApiError(500, 'Invalid station IDs');
    return FareBreakdown(
      oneWayPrice: fareForHops((from - to).abs()),
      passengers: order['passengers'] as int,
      isRoundTrip: order['isRoundTrip'] ?? false,
      hasProtection: order['addOnProteksi'] ?? false,
    ).total;
  }

  (DemoVoucher, int) _validateVoucher(String code, int gross) {
    final voucher = _vouchers.where((v) => v.code == code.toUpperCase()).firstOrNull;
    if (voucher == null) throw const DemoApiError(404, 'Voucher not found or inactive');
    return (voucher, voucher.discountFor(gross));
  }

  Map<String, dynamic> _createPayment(Map<String, dynamic> order) {
    final gross = _grossFare(order);
    var discount = 0;
    String? code;
    final requested = order['voucherCode'] as String?;
    if (requested != null && requested.isNotEmpty) {
      final (voucher, amount) = _validateVoucher(requested, gross);
      voucher.usageCount++;
      code = voucher.code;
      discount = amount;
    }
    final tx = _addTransaction(
      order: order,
      gross: gross,
      discount: discount,
      voucherCode: code,
      createdAt: _now(),
    );
    return {
      'orderId': tx['orderId'],
      'grossAmount': gross,
      'discountAmount': discount,
      'finalAmount': tx['finalAmount'],
      'voucherCode': code,
      'invoiceUrl': tx['xenditInvoiceUrl'],
    };
  }

  Map<String, dynamic> _handleWebhook(String orderId, String status) {
    final tx = _find(orderId);
    // Like the backend, a settled order ignores repeated notifications.
    if (tx['status'] == 'PAID' || tx['status'] == 'FAILED') {
      return {'orderId': orderId, 'status': tx['status']};
    }
    _settle(tx, status == 'SETTLED' ? 'PAID' : status, _now());
    return {'orderId': orderId, 'status': tx['status']};
  }

  void _settle(Map<String, dynamic> tx, String status, DateTime at) {
    final ticket = tx['ticket'] as Map<String, dynamic>;
    tx['status'] = status;
    tx['updatedAt'] = ticket['updatedAt'] = _iso(at);
    if (status == 'PAID') {
      tx['paidAt'] = _iso(at);
      ticket
        ..['status'] = 'ACTIVE'
        ..['purchasedAt'] = _iso(at)
        ..['expiresAt'] = _iso(at.add(const Duration(hours: 24)))
        ..['qrCodeData'] = 'DEMO-${ticket['_id']}';
    } else {
      if (status == 'EXPIRED') tx['expiredAt'] = _iso(at);
      ticket['status'] = 'EXPIRED';
    }
  }

  // ── Storage ────────────────────────────────────────────────────────────────

  Map<String, dynamic> _addTransaction({
    required Map<String, dynamic> order,
    required int gross,
    required int discount,
    required DateTime createdAt,
    String? voucherCode,
  }) {
    final number = (++_sequence).toString().padLeft(4, '0');
    final suffix = _random.nextInt(0xFFFF).toRadixString(16).padLeft(4, '0').toUpperCase();
    final orderId = 'DEMO-$number-$suffix';
    final finalAmount = max(gross - discount, 1);
    final created = _iso(createdAt);
    final tx = <String, dynamic>{
      'orderId': orderId,
      'status': 'PENDING',
      'grossAmount': gross,
      'discountAmount': discount,
      'finalAmount': finalAmount,
      'voucherCode': voucherCode,
      'xenditInvoiceUrl': 'demo://invoice/$orderId',
      'createdAt': created,
      'updatedAt': created,
      'ticket': <String, dynamic>{
        '_id': 'ticket-$number$suffix',
        'departureStation': order['departureId'],
        'destinationStation': order['destinationId'],
        'passengers': order['passengers'],
        'isRoundTrip': order['isRoundTrip'] ?? false,
        'addOnProteksi': order['addOnProteksi'] ?? false,
        'totalPrice': finalAmount,
        'status': 'PENDING',
        'createdAt': created,
        'updatedAt': created,
      },
    };
    _transactions.insert(0, tx);
    return tx;
  }

  Map<String, dynamic> _find(String orderId) => _transactions.firstWhere(
        (t) => t['orderId'] == orderId,
        orElse: () => throw const DemoApiError(404, 'Transaction not found'),
      );

  List<Map<String, dynamic>> _withStatus(String? status) =>
      _transactions.where((t) => status == null || t['status'] == status).toList();

  List<Map<String, dynamic>> _tickets(String status) => [
        for (final t in _transactions)
          if (t['ticket']['status'] == status) t['ticket'] as Map<String, dynamic>,
      ];

  Map<String, dynamic> _paginate(String key, List<Object?> items, Map<String, dynamic> query) {
    final page = query['page'] as int? ?? 1;
    final limit = query['limit'] as int? ?? 10;
    final totalPages = (items.length / limit).ceil();
    return {
      key: items.skip((page - 1) * limit).take(limit).toList(),
      'pagination': {
        'totalItems': items.length,
        'currentPage': page,
        'totalPages': totalPages,
        'limit': limit,
        'hasNextPage': page < totalPages,
        'hasPrevPage': page > 1,
      },
    };
  }

  String _iso(DateTime t) => t.toIso8601String();

  /// Sample history, oldest first: past trips, one unpaid order and one ticket
  /// that is still valid.
  void _seed() {
    void add(
      Duration ago,
      int from,
      int to,
      String status, {
      int passengers = 1,
      bool roundTrip = false,
      String? voucher,
      bool stillValid = false,
    }) {
      final createdAt = _now().subtract(ago);
      final order = {
        'departureId': kDemoStations[from].id,
        'destinationId': kDemoStations[to].id,
        'passengers': passengers,
        'isRoundTrip': roundTrip,
      };
      final gross = _grossFare(order);
      final tx = _addTransaction(
        order: order,
        gross: gross,
        discount: voucher == null ? 0 : _validateVoucher(voucher, gross).$2,
        voucherCode: voucher,
        createdAt: createdAt,
      );
      if (status != 'PENDING') _settle(tx, status, createdAt);
      if (status == 'PAID' && !stillValid) tx['ticket']['status'] = 'USED';
    }

    add(const Duration(days: 41), 0, 10, 'PAID');
    add(const Duration(days: 36), 10, 0, 'PAID', voucher: 'HEMAT3K');
    add(const Duration(days: 30), 3, 12, 'PAID', passengers: 2);
    add(const Duration(days: 27), 12, 3, 'EXPIRED', passengers: 2);
    add(const Duration(days: 21), 5, 15, 'PAID', roundTrip: true);
    add(const Duration(days: 18), 6, 8, 'FAILED');
    add(const Duration(days: 17), 6, 8, 'PAID');
    add(const Duration(days: 12), 1, 9, 'PAID', voucher: 'DISKON50');
    add(const Duration(days: 9), 9, 1, 'PAID');
    add(const Duration(days: 6), 6, 14, 'PAID', passengers: 3);
    add(const Duration(days: 4), 14, 6, 'PAID', passengers: 3);
    add(const Duration(days: 2), 2, 11, 'PAID');
    add(const Duration(hours: 3), 6, 11, 'PAID', roundTrip: true, stillValid: true);
    add(const Duration(minutes: 25), 6, 13, 'PENDING', passengers: 2);
  }
}

/// An error response, with the status and message the backend would send.
class DemoApiError implements Exception {
  final int status;
  final String message;

  const DemoApiError(this.status, this.message);
}
