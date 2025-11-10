import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Authentication service for handling user authentication
/// 
/// This service provides methods for user registration, login, logout,
/// password reset, and monitoring authentication state changes.
class AuthService {
  final SupabaseService _supabaseService = SupabaseService.instance;
  
  /// Get the Supabase client
  SupabaseClient get _client => _supabaseService.client;

  /// Sign up a new user with email and password
  /// 
  /// [email] - User's email address
  /// [password] - User's password (minimum 6 characters)
  /// [metadata] - Optional additional user data to store
  /// 
  /// Returns the authenticated user's data
  /// Throws [AuthException] if signup fails
  Future<User?> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: metadata,
        emailRedirectTo: null, // Don't redirect after email confirmation
      );
      
      // Return user even if email confirmation is required
      return response.user;
    } catch (e) {
      throw Exception('Sign up failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Sign in an existing user with email and password
  /// 
  /// [email] - User's email address
  /// [password] - User's password
  /// 
  /// Returns the authenticated user's data
  /// Throws [AuthException] if login fails
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response.user;
    } catch (e) {
      throw Exception('Sign in failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Sign out the current user
  /// 
  /// Throws [AuthException] if sign out fails
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Send a password reset email to the user
  /// 
  /// [email] - User's email address
  /// 
  /// Throws [AuthException] if password reset email fails
  Future<void> resetPassword({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
    } catch (e) {
      throw Exception('Password reset failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Update user password
  /// 
  /// [newPassword] - The new password for the user
  /// 
  /// Throws [AuthException] if password update fails
  Future<User?> updatePassword({required String newPassword}) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      return response.user;
    } catch (e) {
      throw Exception('Password update failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Get the current authenticated user
  /// 
  /// Returns null if no user is authenticated
  User? getCurrentUser() {
    return _client.auth.currentUser;
  }

  /// Get the current user's session
  /// 
  /// Returns null if no session exists
  Session? getCurrentSession() {
    return _client.auth.currentSession;
  }

  /// Check if a user is currently authenticated
  bool isAuthenticated() {
    return _client.auth.currentUser != null;
  }

  /// Listen to authentication state changes
  /// 
  /// Returns a stream that emits whenever the auth state changes
  /// (login, logout, session refresh, etc.)
  Stream<AuthState> get authStateChanges {
    return _client.auth.onAuthStateChange;
  }

  /// Sign in with OAuth provider (Google, Apple, etc.)
  /// 
  /// [provider] - The OAuth provider to use (e.g., Provider.google)
  /// [redirectTo] - Optional redirect URL after authentication
  /// 
  /// Returns true if the OAuth flow was initiated successfully
  Future<bool> signInWithOAuth({
    required OAuthProvider provider,
    String? redirectTo,
  }) async {
    try {
      final response = await _client.auth.signInWithOAuth(
        provider,
        redirectTo: redirectTo,
      );
      return response;
    } catch (e) {
      throw Exception('OAuth sign in failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Refresh the current session
  /// 
  /// Returns the refreshed session
  /// Throws [AuthException] if refresh fails
  Future<Session?> refreshSession() async {
    try {
      final response = await _client.auth.refreshSession();
      return response.session;
    } catch (e) {
      throw Exception('Session refresh failed: ${_supabaseService.handleError(e)}');
    }
  }

  /// Update user metadata
  /// 
  /// [metadata] - Map of metadata to update
  /// 
  /// Returns the updated user
  Future<User?> updateUserMetadata(Map<String, dynamic> metadata) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(data: metadata),
      );
      return response.user;
    } catch (e) {
      throw Exception('Metadata update failed: ${_supabaseService.handleError(e)}');
    }
  }
}
