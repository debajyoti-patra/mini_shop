import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import 'api_service.dart';

class AuthService {
  AuthService(this.api);
  final ApiService api;
  static const _tokenKey = 'auth_token';
  static const _userKey = 'auth_user';

  Future<AppUser> login(String username, String password) async {
    final data = await api.login(username, password);
    final user = AppUser.fromJson(data);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, user.token);
    await prefs.setString(
      _userKey,
      '${user.id}|${user.username}|${user.firstName}|${user.lastName}',
    );
    return user;
  }

  Future<AppUser?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final raw = prefs.getString(_userKey);
    if (token == null || raw == null) return null;
    final parts = raw.split('|');
    if (parts.length < 4) return null;
    return AppUser(
      id: int.tryParse(parts[0]) ?? 0,
      username: parts[1],
      firstName: parts[2],
      lastName: parts[3],
      token: token,
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
