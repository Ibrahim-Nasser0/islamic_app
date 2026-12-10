import 'package:flutter/foundation.dart';

/// Application Configuration
class AppConfig {
  AppConfig._();

  static const String appName = 'نُورَك';
  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.1.0',
  );
  static const String buildNumber = String.fromEnvironment(
    'BUILD_NUMBER',
    defaultValue: '12',
  );
  static const String webSite = 'https://noorak.vercel.app/';

  // Developer Info
  static const String developerName = 'Ibrahim Nasser';
  static const String developerGithub = 'https://github.com/Ibrahim-Nasser0';
  static const String developerProfile = 'ibrahim-nasser.vercel.app';
  static const String developerLinkedIn =
      'https://www.linkedin.com/in/ibrahim-nasser0';
  static const String developerEmail = 'ibrahimnasser.mobile@gmail.com';

  // Content & Audio Attribution
  static const String adhanAudioSourceName = 'islamweb.net';
  static const String adhanAudioSourceUrl = 'https://www.islamweb.net';

  // Environment
  static const bool isProduction = bool.fromEnvironment(
    'IS_PRODUCTION',
    defaultValue: kReleaseMode,
  );
  static const bool enableLogging = bool.fromEnvironment(
    'ENABLE_LOGGING',
    defaultValue: !kReleaseMode,
  );

  // API Configuration
  static String get baseUrl {
    return isProduction
        ? 'https://api.production.com'
        : 'https://api.development.com';
  }
}
