import 'package:flutter_dotenv/flutter_dotenv.dart';

enum Environment { dev, staging, prod }

class AppConfig {
  AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.appCheckProviderToken,
  });

  final Environment environment;
  final String apiBaseUrl;
  final String appCheckProviderToken;

  static late AppConfig current;

  static Future<void> load(Environment env) async {
    String filename;
    switch (env) {
      case Environment.dev:
        filename = '.env.development';
      case Environment.staging:
        filename = '.env.staging';
      case Environment.prod:
        filename = '.env.production';
    }

    await dotenv.load(fileName: filename);

    current = AppConfig(
      environment: env,
      apiBaseUrl: dotenv.get('API_BASE_URL', fallback: ''),
      appCheckProviderToken: dotenv.get(
        'APP_CHECK_PROVIDER_TOKEN',
        fallback: '',
      ),
    );
  }
}
