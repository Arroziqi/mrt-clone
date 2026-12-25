import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrt_clone/config/app_config.dart';
import 'package:mrt_clone/config/routes/app_router.dart';
import 'package:mrt_clone/demo/demo_frame.dart';
import 'package:mrt_clone/main.dart';

import '../support/fakes.dart';

/// The visitor's path through the demo. Runs with
/// `flutter test --dart-define=DEMO_MODE=true`.
void main() {
  if (!AppConfig.demoMode) return;

  // Illustrations animate forever, so pumpAndSettle would never return.
  Future<void> settle(WidgetTester tester, [int seconds = 1]) async {
    for (var i = 0; i < seconds * 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> startApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    AppRouter.router.go('/');
    await tester.pumpWidget(MyApp.demo(demoBackend(seedHistory: true)));
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await settle(tester);
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> pickStation(WidgetTester tester, String field, String query, String name) async {
    await tap(tester, find.text(field).last);
    await tester.enterText(find.widgetWithText(TextField, 'Search stations'), query);
    await settle(tester);
    await tester.tap(find.text(name).last);
    await settle(tester);
  }

  Future<void> buyTicket(WidgetTester tester) async {
    await pickStation(tester, 'Select Departure Station', 'kenanga', 'Bukit Kenanga');
    await pickStation(tester, 'Select Destination Station', 'tengah', 'Kota Tengah');
    await tap(tester, find.text('Buy Ticket').first);
    expect(find.text('Pay Rp 10.000'), findsOneWidget);
  }

  testWidgets('buys a ticket with a voucher and finds it in the ticket tab', (tester) async {
    await startApp(tester);
    expect(find.text(DemoFrame.notice), findsOneWidget);
    await buyTicket(tester);

    await tap(tester, find.byKey(const Key('protection-switch')));
    expect(find.text('Pay Rp 11.000'), findsOneWidget);
    await tap(tester, find.text('EXPIRED01'));
    expect(find.text('Voucher has expired'), findsOneWidget);
    await tap(tester, find.text('DISKON50'));
    expect(find.text('Pay Rp 6.000'), findsOneWidget);

    await tap(tester, find.text('Pay Rp 6.000'));
    expect(find.textContaining('Simulated payment'), findsOneWidget);
    expect(find.text('Rp 6.000'), findsOneWidget);
    await tap(tester, find.text('Simulate successful payment'));
    await settle(tester, 4); // status is polled every 3 seconds
    expect(find.text('Payment Successful!'), findsOneWidget);
    expect(find.text('SAMPLE, NOT VALID FOR TRAVEL'), findsOneWidget);

    await tap(tester, find.text('Back to Home'));
    await tap(tester, find.text('Ticket').last);
    expect(find.text('Bukit Kenanga'), findsWidgets);
    expect(find.text('Rp 6.000'), findsOneWidget);

    await tap(tester, find.text('History'));
    expect(find.text('Bukit Kenanga → Kota Tengah'), findsWidgets);
    expect(find.textContaining('Voucher: DISKON50'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an expired invoice goes back to the order', (tester) async {
    await startApp(tester);
    await buyTicket(tester);
    await tap(tester, find.text('Pay Rp 10.000'));
    await tap(tester, find.text('Let the invoice expire'));
    await settle(tester, 4);
    expect(find.text('Payment expired! Please try again.'), findsOneWidget);
    expect(find.text('Pay Rp 10.000'), findsOneWidget);
  });

  testWidgets('a pending order can be paid later', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Ticket').last);
    await tap(tester, find.text('Pay Now'));
    await tap(tester, find.text('Simulate successful payment'));
    await settle(tester, 4);
    expect(find.text('Payment Successful!'), findsOneWidget);
    await tap(tester, find.text('Back to Home'));
    expect(find.text('Pay Now'), findsNothing);
  });

  testWidgets('shows the schedule of another station', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Schedule'));
    expect(find.text('To Pelabuhan Utara'), findsOneWidget);
    await tap(tester, find.text('Change'));
    await tester.tap(find.text('Bukit Kenanga').last);
    await settle(tester);
    expect(find.text('Terminus\nNo Southbound'), findsOneWidget);
    expect(find.text('10:10'), findsOneWidget);
  });

  testWidgets('never asks for a phone number or a PIN', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Profile').last);
    expect(find.text('Demo Traveller'), findsOneWidget);
    await tap(tester, find.text('Log out'));
    await tap(tester, find.text('Log In'));
    expect(find.byType(TextField), findsNothing);
    await tap(tester, find.text('Continue as Demo Traveller'));
    await tap(tester, find.text('Profile').last);
    expect(find.text('Demo Traveller'), findsOneWidget);

    for (final route in ['/register', '/pin']) {
      AppRouter.router.go(route);
      await settle(tester);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Continue as Demo Traveller'), findsOneWidget);
    }
  });
}
