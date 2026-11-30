import 'package:flutter/foundation.dart';

enum Environment { dev, staging, prod }

class AppConfig {
  // Set to prod for production build; change to dev/staging for local development
  static Environment environment = Environment.prod;

  // Local development host notes:
  // - Web Browser / Desktop: http://localhost/ff-tournament/public/api
  // - Android Emulator: http://10.0.2.2/ff-tournament/public/api (routes to host machine)
  // - Physical Device: LAN IP (e.g., http://192.168.0.xxx/ff-tournament/public/api)
  // - Production / Remote Server: https://ff.firstbrandbuild.top/api
  static const String devEmulatorBaseUrl = 'http://10.0.2.2/ff-tournament/public/api';
  static const String devLocalhostBaseUrl = 'http://localhost/ff-tournament/public/api';
  static const String devLanBaseUrl = 'http://192.168.0.105/ff-tournament/public/api';
  static const String prodBaseUrl = 'https://ff.firstbrandbuild.top/api';

  static String get baseUrl {
    if (kIsWeb) {
      return prodBaseUrl;
    }
    switch (environment) {
      case Environment.dev:
        return devEmulatorBaseUrl;
      case Environment.staging:
        return devLanBaseUrl;
      case Environment.prod:
        return prodBaseUrl;
    }
  }

  static const String appName = 'FF Tournament';
  static const String appVersion = '1.0.0';
  static const int connectTimeoutSeconds = 20;
  static const int receiveTimeoutSeconds = 25;
}
