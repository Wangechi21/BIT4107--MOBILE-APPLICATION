// lib/services/auth_service.dart

import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

/// Authentication service handling user registration and login.
/// Stores credentials in local SQLite database.
class AuthService {
  static const _keyLoggedIn = 'is_logged_in';
  static const _keyUserEmail = 'logged_in_user_email';
  static const _keyUserId = 'logged_in_user_id';
  static const _keyUserName = 'logged_in_user_name';

  final _dbService = DatabaseService();

  /// Register a new user account
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String fullName,
  ) async {
    try {
      // Validate inputs
      email = email.trim();
      if (email.isEmpty || !email.contains('@')) {
        return {'success': false, 'message': 'Invalid email format'};
      }

      if (password.isEmpty || password.length < 6) {
        return {
          'success': false,
          'message': 'Password must be at least 6 characters'
        };
      }

      if (fullName.trim().isEmpty) {
        return {'success': false, 'message': 'Full name is required'};
      }

      // Check if email already exists
      final emailExists = await _dbService.emailExists(email);
      if (emailExists) {
        return {'success': false, 'message': 'Email already registered'};
      }

      // Register user
      await _dbService.registerUser(email, password, fullName);
      return {'success': true, 'message': 'Registration successful'};
    } catch (e) {
      return {
        'success': false,
        'message': 'Registration error: ${e.toString()}'
      };
    }
  }

  /// Login with email and password
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      email = email.trim();

      // Get user from database
      final user = await _dbService.getUserByEmail(email);

      if (user == null) {
        return {'success': false, 'message': 'Invalid email or password'};
      }

      // Verify password (in production, compare hashed passwords)
      if (user['password'] != password) {
        return {'success': false, 'message': 'Invalid email or password'};
      }

      // Store session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString(_keyUserEmail, email);
      await prefs.setInt(_keyUserId, user['id']);
      await prefs.setString(_keyUserName, user['fullName']);

      return {'success': true, 'message': 'Login successful'};
    } catch (e) {
      return {'success': false, 'message': 'Login error: ${e.toString()}'};
    }
  }

  /// Logout - clears the persisted session
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoggedIn);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
  }

  /// Check whether the user is already logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  /// Get the current logged-in user's email
  Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  /// Get the current logged-in user's name
  Future<String?> getCurrentUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  /// Get the current logged-in user's ID
  Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserId);
  }
}
