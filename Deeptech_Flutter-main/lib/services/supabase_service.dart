import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

/// Core Supabase service singleton
/// 
/// This service provides a centralized access point to the Supabase client
/// and common functionality used across the application.
class SupabaseService {
  // Singleton pattern
  SupabaseService._();
  static final SupabaseService _instance = SupabaseService._();
  
  /// Get the singleton instance of SupabaseService
  static SupabaseService get instance => _instance;

  /// Get the Supabase client
  SupabaseClient get client => SupabaseConfig.client;

  /// Get the current user's ID
  /// 
  /// Returns null if no user is authenticated
  String? get currentUserId => client.auth.currentUser?.id;

  /// Get the current user
  /// 
  /// Returns null if no user is authenticated
  User? get currentUser => client.auth.currentUser;

  /// Check if a user is currently authenticated
  bool get isAuthenticated => client.auth.currentUser != null;

  /// Get the authentication state changes stream
  /// 
  /// Listen to this stream to react to authentication state changes
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  /// Handle errors consistently across the application
  /// 
  /// Converts various error types into user-friendly messages
  String handleError(dynamic error) {
    if (error is AuthException) {
      return error.message;
    } else if (error is PostgrestException) {
      return error.message;
    } else if (error is StorageException) {
      return error.message;
    } else {
      return 'An unexpected error occurred: ${error.toString()}';
    }
  }

  /// Log out helper that can be used across services
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: ${handleError(e)}');
    }
  }
}
