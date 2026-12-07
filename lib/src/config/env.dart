// Environment configuration for Baloch Vehicle Service.

import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static const _definedSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const _definedSupabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static String get supabaseUrl =>
      _envValue('SUPABASE_URL', _definedSupabaseUrl);
  static String get supabasePublishableKey =>
      _envValue('SUPABASE_PUBLISHABLE_KEY', _definedSupabasePublishableKey);

  static bool get isSupabaseConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  static const String appName = 'Baloch Vehicle Service';
  static const String appVersion = '1.0.0';
  static const String bundleId = 'com.baloch.vehicleservice';

  static const bool enableLogging = true;
  static const bool enableCrashlytics = false;
  static const bool enableAnalytics = false;

  static String _envValue(String key, String definedValue) {
    final trimmedDefinedValue = definedValue.trim();
    if (trimmedDefinedValue.isNotEmpty) return trimmedDefinedValue;
    return dotenv.env[key]?.trim() ?? '';
  }
}
