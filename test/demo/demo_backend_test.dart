import 'package:flutter_test/flutter_test.dart';
import 'package:mrt_clone/core/network/token_storage.dart';
import 'package:mrt_clone/features/ticket/data/repositories/payment_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/schedule_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/ticket_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/transaction_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/voucher_repository.dart';
import 'package:mrt_clone/shared/models/mrt_station.dart';

import '../support/fakes.dart';

Matcher failsWith(String message) =>
    throwsA(isA<Exception>().having((e) => e.toString(), 'message', contains(message)));

void main() {
  group('schedule', () {
    ScheduleRepository at(DateTime utc) =>
        ScheduleRepository(apiClient: demoClient(demoBackend(now: () => utc)));

    test('gives the next trains in Jakarta time, offset by travel time', () async {
      // Third station: 4 minutes from the south end, 26 from the north end.
      final data = await at(fridayMorning).getStationSchedule(kDemoStations[2].id);
      expect(data.dayType, 'weekday');
      expect(data.serverTime, '10:02');
      expect(data.northbound!.direction, 'To Pelabuhan Utara');
      expect(data.northbound!.nextDeparture, '10:04');
      expect(data.northbound!.upcoming, ['10:14', '10:24', '10:34', '10:44', '10:54', '11:04']);
      expect(data.southbound!.nextDeparture, '10:06');
    });

    test('a terminus has one direction', () async {
      final south = await at(fridayMorning).getStationSchedule(kDemoStations.first.id);
      expect(south.southbound, isNull);
      final north = await at(fridayMorning).getStationSchedule(kDemoStations.last.id);
      expect(north.northbound, isNull);
    });

    test('uses the weekend timetable and reports the end of service', () async {
      final saturdayLate = DateTime.utc(2026, 1, 10, 16, 50); // 23:50 in Jakarta
      final data = await at(saturdayLate).getStationSchedule(kDemoStations.first.id);
      expect(data.dayType, 'weekend');
      expect(data.northbound!.nextDeparture, 'Service ended');
      expect(data.northbound!.upcoming, isEmpty);
    });

    test('rejects an unknown station', () {
      expect(at(fridayMorning).getStationSchedule('NOPE'), failsWith('Station not found'));
    });
  });

  group('vouchers', () {
    late VoucherRepository vouchers;
    setUp(() => vouchers = VoucherRepository(apiClient: demoClient(demoBackend())));

    test('percentage discount is capped', () async {
      expect((await vouchers.apply('DISKON50', order(to: 6))).discountAmount, 3000);
      final capped = await vouchers.apply('diskon50', order(to: 15));
      expect(capped.discountAmount, 5000);
      expect(capped.finalAmount, 10000);
    });

    test('flat discount needs the minimum order', () async {
      expect((await vouchers.apply('HEMAT3K', order())).finalAmount, 7000);
      expect(
        vouchers.apply('HEMAT3K', order(to: 1)),
        failsWith('Minimum transaction amount is Rp 5.000'),
      );
    });

    test('expired and unknown codes are refused', () {
      expect(vouchers.apply('EXPIRED01', order()), failsWith('Voucher has expired'));
      expect(vouchers.apply('NOPE', order()), failsWith('Voucher not found'));
    });
  });

  group('payment', () {
    test('charges the same total the app shows', () async {
      final payments = PaymentRepository(apiClient: demoClient(demoBackend()));
      final response = await payments.createPayment(
        order(to: 8, passengers: 2, isRoundTrip: true, addOnProteksi: true, voucherCode: 'HEMAT3K'),
      );
      const shown = FareBreakdown(
        oneWayPrice: 8000,
        passengers: 2,
        isRoundTrip: true,
        hasProtection: true,
      );
      expect(response.grossAmount, shown.total);
      expect(response.finalAmount, shown.total - 3000);
      expect(response.voucherCode, 'HEMAT3K');
    });

    test('a paid invoice turns the pending order into an active ticket', () async {
      final backend = demoBackend();
      final client = demoClient(backend);
      final payments = PaymentRepository(apiClient: client);
      final tickets = TicketRepository(apiClient: client);
      final transactions = TransactionRepository(apiClient: client);

      final orderId = (await payments.createPayment(order())).orderId;
      expect((await transactions.getPendingTransactions()).single.orderId, orderId);
      expect(await tickets.getActiveTickets(), isEmpty);

      backend.settleInvoice(orderId, paid: true);
      expect((await payments.getTransactionStatus(orderId)).status, 'PAID');
      expect(await transactions.getPendingTransactions(), isEmpty);
      final ticket = (await tickets.getActiveTickets()).single;
      expect(ticket.departureStation, kDemoStations[0].id);
      expect(ticket.expiresAt!.difference(ticket.purchasedAt!), const Duration(hours: 24));

      // Repeated notifications change nothing.
      backend.settleInvoice(orderId, paid: false);
      expect((await payments.getTransactionStatus(orderId)).status, 'PAID');
    });

    test('an expired invoice gives no ticket', () async {
      final backend = demoBackend();
      final client = demoClient(backend);
      final payments = PaymentRepository(apiClient: client);
      final orderId = (await payments.createPayment(order())).orderId;
      backend.settleInvoice(orderId, paid: false);
      expect((await payments.getTransactionStatus(orderId)).status, 'EXPIRED');
      expect(await TicketRepository(apiClient: client).getActiveTickets(), isEmpty);
    });
  });

  test('sample history is paginated and can be filtered', () async {
    final client = demoClient(demoBackend(seedHistory: true));
    final transactions = TransactionRepository(apiClient: client);
    final first = await transactions.getTransactionHistory();
    expect(first.items, hasLength(10));
    expect(first.items.first.isPending, isTrue);
    final second = await transactions.getTransactionHistory(page: 2);
    expect(second.items, hasLength(4));
    expect(second.pagination.hasNextPage, isFalse);
    expect((await transactions.getTransactionHistory(status: 'FAILED')).items, hasLength(1));
    expect((await TicketRepository(apiClient: client).getActiveTickets()), hasLength(1));
    expect(
      (await TicketRepository(apiClient: client).getUsedTicketHistory()).items,
      isNotEmpty,
    );
  });

  test('private routes need a session', () {
    final client = demoClient(demoBackend(), tokens: InMemoryTokenStorage());
    expect(TicketRepository(apiClient: client).getActiveTickets(), failsWith('not logged in'));
  });
}
