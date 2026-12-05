// Supabase Configuration and Client Setup

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:baloch_vehicle_service/src/config/env.dart';

class SupabaseConfig {
  static SupabaseClient? _client;

  static SupabaseClient get client {
    _client ??= Supabase.instance.client;
    return _client!;
  }

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
    );
  }

  static bool get isInitialized => Supabase.instance.client != null;

  static Future<void> dispose() async {
    await Supabase.instance.client.dispose();
    _client = null;
  }
}

// Auth State Stream
Stream<AuthState> get authStateChanges => SupabaseConfig.client.auth.onAuthStateChange;

// Current User
User? get currentUser => SupabaseConfig.client.auth.currentUser;

// Current Session
Session? get currentSession => SupabaseConfig.client.auth.currentSession;

// Check if user is authenticated
bool get isAuthenticated => currentUser != null;


