// Supabase Configuration and Client Setup

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:baloch_vehicle_service/src/config/env.dart';

class SupabaseConfig {
  static SupabaseClient? _client;
  static bool _isInitialized = false;

  static SupabaseClient get client {
    if (!_isInitialized) {
      throw StateError('Supabase has not been initialized');
    }
    _client ??= Supabase.instance.client;
    return _client!;
  }

  static Future<void> initialize() async {
    if (!EnvConfig.isSupabaseConfigured) {
      throw StateError(
        'SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY must be set in .env',
      );
    }
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabasePublishableKey,
    );
    _isInitialized = true;
  }

  static bool get isInitialized => _isInitialized;

  static Future<void> dispose() async {
    if (_isInitialized) {
      await Supabase.instance.client.dispose();
    }
    _client = null;
    _isInitialized = false;
  }
}

// Auth State Stream
Stream<AuthState> get authStateChanges =>
    SupabaseConfig.client.auth.onAuthStateChange;

// Current User
User? get currentUser => SupabaseConfig.client.auth.currentUser;

// Current Session
Session? get currentSession => SupabaseConfig.client.auth.currentSession;

// Check if user is authenticated
bool get isAuthenticated => currentUser != null;
