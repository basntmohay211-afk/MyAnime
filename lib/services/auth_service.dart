import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Local accounts, for practice only.
/// WARNING: saving passwords in shared_preferences is NOT safe.
class AuthService {
  static const _usersKey = 'users'; // JSON: {"username": "password"}
  static const _currentUserKey = 'current_user';

  static late SharedPreferences _prefs;

  static void init(SharedPreferences prefs) => _prefs = prefs;

  /// The logged-in username, or null.
  static String? get currentUser => _prefs.getString(_currentUserKey);

  /// Returns false if the username already exists.
  static Future<bool> signUp(String username, String password) async {
    final users = _readUsers();
    if (users.containsKey(username)) return false;

    users[username] = password;
    await _prefs.setString(_usersKey, jsonEncode(users));
    return true;
  }

  /// Returns false if the username or the password is wrong.
  static Future<bool> logIn(String username, String password) async {
    if (_readUsers()[username] != password) return false;

    await _prefs.setString(_currentUserKey, username);
    return true;
  }

  static Future<void> logOut() async {
    await _prefs.remove(_currentUserKey);
  }

  static Map<String, dynamic> _readUsers() {
    final saved = _prefs.getString(_usersKey);
    if (saved == null) return {};
    return jsonDecode(saved) as Map<String, dynamic>;
  }
}
