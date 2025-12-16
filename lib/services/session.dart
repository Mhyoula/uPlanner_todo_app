import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Session {
  static const userNameKey = 'userName';
  static const userEmailKey = 'userEmail';
  static const lastEmailKey = 'lastEmail';
  static const namesByEmailKey = 'namesByEmail';

  static Future<void> rememberUser(
    String name, {
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userNameKey, name);
    await prefs.setString(userEmailKey, email);
    await prefs.setString(lastEmailKey, email);
  }

  static Future<void> saveCredentials(
    String name, {
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _loadUsersMap(prefs);
    users[email] = {'name': name, 'password': password};
    await prefs.setString(namesByEmailKey, jsonEncode(users));
  }

  static Map<String, dynamic> _loadUsersMap(SharedPreferences prefs) {
    final raw = prefs.getString(namesByEmailKey);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  static Future<Map<String, dynamic>?> _loadUserRecord(
    String email,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(namesByEmailKey);
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(jsonDecode(raw));
    final record = map[email];
    if (record == null) return null;
    if (record is Map<String, dynamic>) return record;
    if (record is String) {
      return {'name': record};
    }
    return null;
  }

  static Future<String?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userNameKey);
  }

  static Future<String?> loadEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(userEmailKey);
  }

  static Future<String?> loadUserByEmail(String email) async {
    final record = await _loadUserRecord(email);
    return record?['name']?.toString();
  }

  static Future<bool> validatePassword(
    String email,
    String password,
  ) async {
    final record = await _loadUserRecord(email);
    if (record == null) return false;
    final stored = record['password'];
    if (stored == null) return false;
    return stored == password;
  }

  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(userEmailKey);
    await prefs.remove(lastEmailKey);
  }

  static Future<void> updateProfile(
    String oldEmail, {
    required String newEmail,
    required String name,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _loadUsersMap(prefs);
    final removed = users.remove(oldEmail);
    final record = removed is Map<String, dynamic>
        ? Map<String, dynamic>.from(removed)
        : <String, dynamic>{};
    record['name'] = name;
    final password = record['password'];
    users[newEmail] = {
      'name': name,
      if (password != null) 'password': password,
    };
    await prefs.setString(namesByEmailKey, jsonEncode(users));

    if ((prefs.getString(userEmailKey)) == oldEmail) {
      await prefs.setString(userEmailKey, newEmail);
      await prefs.setString(userNameKey, name);
    }
    if ((prefs.getString(lastEmailKey)) == oldEmail) {
      await prefs.setString(lastEmailKey, newEmail);
    }
  }

  static Future<bool> updatePassword(
    String email, {
    required String currentPassword,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = _loadUsersMap(prefs);
    final record = users[email];
    if (record is Map<String, dynamic>) {
      final stored = record['password']?.toString();
      if (stored != null && stored != currentPassword) return false;
      record['password'] = newPassword;
      users[email] = record;
      await prefs.setString(namesByEmailKey, jsonEncode(users));
      return true;
    }
    return false;
  }
}
