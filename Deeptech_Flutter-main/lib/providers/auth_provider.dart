import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

/// Authentication provider for managing authentication state
/// 
/// This provider uses ChangeNotifier to notify listeners of auth state changes.
/// It wraps the AuthService and provides a reactive interface for the UI.
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  /// Get the current user
  UserModel? get currentUser => _currentUser;

  /// Check if user is authenticated
  bool get isAuthenticated => _currentUser != null;

  /// Check if loading
  bool get isLoading => _isLoading;

  /// Get error message
  String? get errorMessage => _errorMessage;

  /// Initialize the provider and listen to auth state changes
  AuthProvider() {
    _init();
  }

  void _init() {
    // Load current user if authenticated
    final user = _authService.getCurrentUser();
    if (user != null) {
      _currentUser = UserModel.fromSupabaseUser(user);
    }

    // Listen to auth state changes
    _authService.authStateChanges.listen((AuthState state) {
      if (state.session != null) {
        // User signed in
        final user = state.session!.user;
        _currentUser = UserModel.fromSupabaseUser(user);
      } else {
        // User signed out
        _currentUser = null;
      }
      notifyListeners();
    });
  }

  /// Sign up a new user
  Future<bool> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final metadata = displayName != null
          ? {'display_name': displayName}
          : null;

      final user = await _authService.signUp(
        email: email,
        password: password,
        metadata: metadata,
      );

      if (user != null) {
        _currentUser = UserModel.fromSupabaseUser(user);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign in an existing user
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.signIn(
        email: email,
        password: password,
      );

      if (user != null) {
        _currentUser = UserModel.fromSupabaseUser(user);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign out the current user
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      _currentUser = null;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Send password reset email
  Future<bool> resetPassword({required String email}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.resetPassword(email: email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update user password
  Future<bool> updatePassword({required String newPassword}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.updatePassword(newPassword: newPassword);
      if (user != null) {
        _currentUser = UserModel.fromSupabaseUser(user);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update user metadata
  Future<bool> updateMetadata(Map<String, dynamic> metadata) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authService.updateUserMetadata(metadata);
      if (user != null) {
        _currentUser = UserModel.fromSupabaseUser(user);
        _isLoading = false;
        notifyListeners();
        return true;
      }
      
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Refresh user session
  Future<void> refreshSession() async {
    try {
      await _authService.refreshSession();
      final user = _authService.getCurrentUser();
      if (user != null) {
        _currentUser = UserModel.fromSupabaseUser(user);
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
