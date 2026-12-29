import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://vxrndnshnwnlroradiyh.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_eMSt19RqF6sIGvjOq8htJw_8wnQ9nFN';
  static const String serviceRoleKey = String.fromEnvironment('SUPABASE_SERVICE_ROLE_KEY', defaultValue: '');

  static Map<String, String> get adminHeaders => {
        'apikey': serviceRoleKey,
        'Authorization': 'Bearer $serviceRoleKey',
        'User-Agent': 'Syncra-Mobile-Admin/1.0',
        'Content-Type': 'application/json',
      };

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  static SupabaseClient? get client {
    if (!_initialized) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static Future<void> initialize() async {
    try {
      if (supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty) {
        await Supabase.initialize(
          url: supabaseUrl,
          publishableKey: supabaseAnonKey,
          debug: kDebugMode,
        );
        _initialized = true;
        debugPrint('[SUPABASE] Initialized successfully with: $supabaseUrl');
      }
    } catch (e) {
      debugPrint('[SUPABASE] Initialization failed or running in offline mode: $e');
      _initialized = false;
    }
  }
}
