import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppEnv {
  static const String _defaultBaseUrl = 'https://dummyjson.com';

  static String get apiBaseUrl {
    try {
      final fromEnv = dotenv.env['API_BASE_URL']?.trim() ?? '';
      if (fromEnv.isNotEmpty) return fromEnv;
    } catch (_) {}
    const fromDefine = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: _defaultBaseUrl,
    );
    return fromDefine;
  }

  static String get apiToken {
    try {
      final fromEnv = dotenv.env['API_TOKEN']?.trim() ?? '';
      if (fromEnv.isNotEmpty) return fromEnv;
    } catch (_) {}
    return const String.fromEnvironment('API_TOKEN');
  }
}
