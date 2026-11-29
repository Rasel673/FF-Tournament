import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _themeKey = 'app_theme_mode';
  static const String _rememberPhoneKey = 'remember_phone';

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Token management (Secure on Android/iOS, SharedPreferences fallback on Web)
  Future<void> saveToken(String token) async {
    if (kIsWeb) {
      await _prefs.setString(_tokenKey, token);
    } else {
      await _secureStorage.write(key: _tokenKey, value: token);
    }
  }

  Future<String?> getToken() async {
    if (kIsWeb) {
      return _prefs.getString(_tokenKey);
    } else {
      try {
        return await _secureStorage.read(key: _tokenKey);
      } catch (_) {
        return _prefs.getString(_tokenKey);
      }
    }
  }

  Future<void> clearToken() async {
    if (kIsWeb) {
      await _prefs.remove(_tokenKey);
    } else {
      try {
        await _secureStorage.delete(key: _tokenKey);
      } catch (_) {}
      await _prefs.remove(_tokenKey);
    }
  }

  // User JSON cache
  Future<void> saveUserData(String userJson) async {
    await _prefs.setString(_userKey, userJson);
  }

  String? getUserData() {
    return _prefs.getString(_userKey);
  }

  Future<void> clearUserData() async {
    await _prefs.remove(_userKey);
  }

  // Remembered phone
  Future<void> saveRememberedPhone(String phone) async {
    await _prefs.setString(_rememberPhoneKey, phone);
  }

  String? getRememberedPhone() {
    return _prefs.getString(_rememberPhoneKey);
  }

  // Theme preference (dark / light)
  Future<void> saveThemeMode(String mode) async {
    await _prefs.setString(_themeKey, mode);
  }

  String getThemeMode() {
    return _prefs.getString(_themeKey) ?? 'dark';
  }

  // Full logout wipe
  Future<void> clearAll() async {
    await clearToken();
    await clearUserData();
  }
}
