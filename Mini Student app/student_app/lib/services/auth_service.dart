// lib/services/auth_service.dart

import 'package:shared_preferences/shared_preferences.dart';

/// Simple local authentication using SharedPreferences.
/// In a real app you would call Firebase Auth or a REST API here.
class AuthService {
  static const _keyLoggedIn = 'is_logged_in';
  static const _keyUsername = 'logged_in_user';

  // Hard-coded demo credentials (replace with real auth in production)
  static const _demoEmail = 'admin@school.com';
  static const _demoPassword = 'password123';

  /// Returns true and persists session if credentials match
  Future<bool> login(String email, String password) async {
    if (email.trim() == _demoEmail && password == _demoPassword) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyLoggedIn, true);
      await prefs.setString(_keyUsername, email.trim());
      return true;
    }
    return false;
  }

  /// Clears the persisted session
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyLoggedIn);
    await prefs.remove(_keyUsername);
  }

  /// Check whether the user is already logged in (e.g. on app restart)
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyLoggedIn) ?? false;
  }

  /// Returns the stored username / email
  Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }
}
