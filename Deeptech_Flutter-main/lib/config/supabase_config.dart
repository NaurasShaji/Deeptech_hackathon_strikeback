import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Supabase configuration and initialization
/// 
/// This class handles the initialization of Supabase client with
/// environment variables loaded from .env file.
class SupabaseConfig {
  // Private constructor to prevent instantiation
  SupabaseConfig._();

  /// Initialize Supabase with credentials from environment variables
  /// 
  /// This method must be called before using any Supabase features.
  /// It loads the .env file and initializes the Supabase client.
  /// 
  /// Throws [Exception] if required environment variables are missing.
  static Future<void> initialize() async {
    // Load environment variables from .env file
    await dotenv.load(fileName: '.env');

    // Get Supabase URL and anonymous key from environment
    final supabaseUrl = dotenv.env['SUPABASE_URL'];
    final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

    // Validate that required environment variables are present
    if (supabaseUrl == null || supabaseUrl.isEmpty) {
      throw Exception('SUPABASE_URL is not set in .env file');
    }
    if (supabaseAnonKey == null || supabaseAnonKey.isEmpty) {
      throw Exception('SUPABASE_ANON_KEY is not set in .env file');
    }

    // Initialize Supabase
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      // Optional: Configure auth persistence and other options
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  /// Get the Supabase client instance
  /// 
  /// Returns the initialized Supabase client.
  /// Make sure to call [initialize] before accessing this getter.
  static SupabaseClient get client => Supabase.instance.client;

  /// Check if Supabase is initialized
  static bool get isInitialized => Supabase.instance.client.auth.currentSession != null;
}
