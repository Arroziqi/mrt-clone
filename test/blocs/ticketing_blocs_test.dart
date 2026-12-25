import 'package:flutter_test/flutter_test.dart';
import 'package:mrt_clone/features/profile/bloc/activity_cubit.dart';
import 'package:mrt_clone/features/profile/bloc/activity_state.dart';
import 'package:mrt_clone/features/profile/bloc/language_cubit.dart';
import 'package:mrt_clone/features/profile/bloc/language_state.dart';
import 'package:mrt_clone/features/ticket/data/repositories/payment_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/schedule_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/ticket_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/transaction_repository.dart';
import 'package:mrt_clone/features/ticket/data/repositories/voucher_repository.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/payment/payment_cubit.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/payment/payment_state.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/schedule/schedule_bloc.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/schedule/schedule_event.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/schedule/schedule_state.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/ticket/ticket_cubit.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/ticket/ticket_state.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/voucher/voucher_cubit.dart';
import 'package:mrt_clone/features/ticket/presentation/bloc/voucher/voucher_state.dart';
import 'package:mrt_clone/shared/models/mrt_station.dart';

import '../support/fakes.dart';

void main() {
  group('ScheduleBloc', () {
    test('loads a station', () async {
      final bloc = ScheduleBloc(repository: ScheduleRepository(apiClient: demoClient(demoBackend())));
      final states = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<ScheduleLoading>(),
          isA<ScheduleLoaded>().having((s) => s.scheduleData.station.name, 'station', 'Balai Warga'),
        ]),
      );
      bloc.add(LoadSchedule(kDemoStations[6]));
      await states;
    });

    test('reports the server message', () async {
      final bloc = ScheduleBloc(repository: ScheduleRepository(apiClient: failingClient('Down')));
      final states = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<ScheduleLoading>(),
          isA<ScheduleError>().having((s) => s.message, 'message', 'Down'),
        ]),
      );
      bloc.add(LoadSchedule(kDemoStations[6]));
      await states;
    });
  });

  group('PaymentCubit', () {
    Future<void> pay(PaymentCubit cubit, {String? voucher}) => cubit.createPayment(
          departureId: kDemoStations[0].id,
          destinationId: kDemoStations[10].id,
          passengers: 1,
          isRoundTrip: false,
          addOnProteksi: false,
          voucherCode: voucher,
        );

    test('creates a payment and can be reset', () async {
      final cubit = PaymentCubit(repository: PaymentRepository(apiClient: demoClient(demoBackend())));
      final states = expectLater(
        cubit.stream,
        emitsInOrder([
          PaymentLoading(),
          isA<PaymentSuccess>().having((s) => s.response.finalAmount, 'amount', 5000),
          PaymentInitial(),
        ]),
      );
      await pay(cubit, voucher: 'DISKON50');
      cubit.reset();
      await states;
    });

    test('reports a refused voucher', () async {
      final cubit = PaymentCubit(repository: PaymentRepository(apiClient: demoClient(demoBackend())));
      await pay(cubit, voucher: 'EXPIRED01');
      expect(cubit.state, const PaymentError(message: 'Voucher has expired'));
    });
  });

  group('VoucherCubit', () {
    late VoucherCubit cubit;
    setUp(() {
      cubit = VoucherCubit(repository: VoucherRepository(apiClient: demoClient(demoBackend())));
    });

    test('applies a valid code', () async {
      await cubit.apply('HEMAT3K', order());
      expect((cubit.state as VoucherApplied).quote.discountAmount, 3000);
    });

    test('explains a refused code', () async {
      await cubit.apply('EXPIRED01', order());
      expect(cubit.state, const VoucherRejected('Voucher has expired'));
    });

    test('ignores an answer that arrives after the order changed', () async {
      final stale = cubit.apply('HEMAT3K', order());
      await Future.wait([stale, cubit.apply('DISKON50', order())]);
      expect((cubit.state as VoucherApplied).quote.code, 'DISKON50');

      final cleared = cubit.apply('HEMAT3K', order());
      cubit.clear();
      await cleared;
      expect(cubit.state, const VoucherNone());
    });
  });

  group('TicketCubit', () {
    test('loads active tickets and pending orders together', () async {
      final client = demoClient(demoBackend(seedHistory: true));
      final cubit = TicketCubit(
        ticketRepository: TicketRepository(apiClient: client),
        transactionRepository: TransactionRepository(apiClient: client),
      );
      await cubit.loadTickets();
      final state = cubit.state as TicketLoaded;
      expect(state.activeTickets, hasLength(1));
      expect(state.pendingTransactions, hasLength(1));
      expect(state.pendingTransactions.single.invoiceUrl, isNotNull);
      expect(state.isEmpty, isFalse);
    });

    test('is empty for a new account and reports errors', () async {
      TicketCubit cubitFor(client) => TicketCubit(
            ticketRepository: TicketRepository(apiClient: client),
            transactionRepository: TransactionRepository(apiClient: client),
          );
      final empty = cubitFor(demoClient(demoBackend()));
      await empty.loadTickets();
      expect((empty.state as TicketLoaded).isEmpty, isTrue);

      final broken = cubitFor(failingClient('Down'));
      await broken.loadTickets();
      expect((broken.state as TicketError).message, contains('Down'));
    });
  });

  group('ActivityCubit', () {
    late ActivityCubit cubit;
    setUp(() {
      cubit = ActivityCubit(
        transactionRepository:
            TransactionRepository(apiClient: demoClient(demoBackend(seedHistory: true))),
      );
    });

    test('appends the next page until there is none', () async {
      await cubit.loadActivity();
      expect((cubit.state as ActivityLoaded).hasMore, isTrue);
      await cubit.loadMore();
      final all = cubit.state as ActivityLoaded;
      expect(all.transactions, hasLength(14));
      expect(all.transactions.map((t) => t.orderId).toSet(), hasLength(14));
      expect(all.hasMore, isFalse);
      await cubit.loadMore();
      expect(cubit.state, same(all));
    });

    test('keeps the filter on refresh', () async {
      await cubit.loadActivity(status: 'EXPIRED');
      await cubit.refresh();
      final state = cubit.state as ActivityLoaded;
      expect(state.transactions.map((t) => t.status), ['EXPIRED']);
    });
  });

  test('LanguageCubit switches language', () {
    final cubit = LanguageCubit()..selectLanguage(AppLanguage.indonesia);
    expect(cubit.state.displayName, 'Indonesia');
  });
}
