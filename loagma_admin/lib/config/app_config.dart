class AppConfig {
  /// Configurable via `--dart-define=API_BASE_URL=https://your-api.example.com/api`
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:5000/api',
  );

  static const Duration requestTimeout = Duration(seconds: 15);
}
