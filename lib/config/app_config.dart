/// Build-time configuration, set with `--dart-define`.
class AppConfig {
  AppConfig._();

  static const appName = 'Lajur';

  /// Runs the app against an in-memory API with sample data: no backend, no
  /// real sign-in and no real payment.
  static const demoMode = bool.fromEnvironment('DEMO_MODE');

  /// `10.0.2.2` is how the Android emulator reaches the host machine.
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api/v1',
  );
}
