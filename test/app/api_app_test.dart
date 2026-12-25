import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mrt_clone/config/app_config.dart';
import 'package:mrt_clone/core/network/api_client.dart';
import 'package:mrt_clone/core/network/token_storage.dart';
import 'package:mrt_clone/demo/demo_frame.dart';
import 'package:mrt_clone/main.dart';

import '../support/fakes.dart';

/// The normal build: real sign-in form, real stations, nothing from the demo.
void main() {
  if (AppConfig.demoMode) return;

  testWidgets('starts signed out and asks the backend for schedules', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    final server = RecordingAdapter((options) => options.path.startsWith('/schedules/')
        ? (200, {
            'success': true,
            'data': {
              'station': {'stationId': 'STN-AS', 'name': 'ASEAN'},
              'dayType': 'weekday',
              'serverTime': '10:00',
              'northbound': {'direction': 'To Harmoni', 'nextDeparture': '10:12', 'upcoming': <String>[]},
            },
          })
        : (401, {'success': false, 'message': 'You are not logged in!'}));
    final tokens = InMemoryTokenStorage();
    await tester.pumpWidget(MyApp(
      tokenStorage: tokens,
      apiClient: ApiClient(tokenStorage: tokens, httpClientAdapter: server),
    ));
    await settle();
    expect(find.text(DemoFrame.notice), findsNothing);

    await tester.tap(find.text('Schedule'));
    await settle();
    expect(server.requests.last.path, '/schedules/STN-AS');
    expect(find.text('10:12'), findsOneWidget);
    await tester.pageBack();
    await settle();

    await tester.tap(find.text('Profile').last);
    await settle();
    expect(find.text("You're Not Logged In"), findsOneWidget);
    await tester.tap(find.text('Log In'));
    await settle();
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });
}
