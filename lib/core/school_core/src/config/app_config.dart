import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Runtime configuration shared across all SchoolSaaS Flutter apps.
class AppConfig {
  final String appName;
  final String appTagline;
  final String defaultApiBaseUrl;
  final List<String> allowedRoles;

  const AppConfig({
    required this.appName,
    required this.appTagline,
    required this.allowedRoles,
    this.defaultApiBaseUrl = 'https://schoolwebapi.runasp.net',
  });

  static String _runtimeBaseUrl = 'https://schoolwebapi.runasp.net';

  static String get baseUrl => _runtimeBaseUrl;

  static Future<void> init({String envFile = '.env'}) async {
    try {
      await dotenv.load(fileName: envFile);
      final configured = dotenv.env['API_BASE_URL']?.trim();
      if (configured != null && configured.isNotEmpty) {
        _runtimeBaseUrl = configured.replaceAll(RegExp(r'/+$'), '');
      }
    } catch (_) {
      // Fallback to defaultApiBaseUrl when .env is missing in tests/dev
    }
  }

  static void setBaseUrl(String url) {
    final trimmed = url.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isNotEmpty) {
      _runtimeBaseUrl = trimmed;
    }
  }
}
