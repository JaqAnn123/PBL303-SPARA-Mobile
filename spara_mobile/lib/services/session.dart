import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import 'api_client.dart';

/// Menyimpan token JWT + data user agar sesi tetap aktif setelah app ditutup.
class Session {
  Session._();

  static final Session instance = Session._();

  static const String _tokenKey = 'spara_access_token';
  static const String _userKey = 'spara_current_user';
  static const String _onboardingSeenKey = 'spara_onboarding_seen';

  AppUser? _user;
  bool _loaded = false;
  bool _hasSeenOnboarding = false;
  final ValueNotifier<AppUser?> userListenable = ValueNotifier<AppUser?>(null);

  AppUser? get user => _user;

  bool get isLoggedIn =>
      _loaded && ApiClient.instance.token != null && _user != null;

  bool get hasSession => isLoggedIn;

  bool get hasSeenOnboarding => _hasSeenOnboarding;

  Future<void> load() async {
    if (_loaded) return;
    ApiClient.instance.onTokenRefreshed = _persistRefreshedToken;
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final rawUser = prefs.getString(_userKey);
    _hasSeenOnboarding = prefs.getBool(_onboardingSeenKey) ?? false;
    if (token != null && token.isNotEmpty) {
      _hasSeenOnboarding = true;
      ApiClient.instance.setToken(token);
      if (rawUser != null) {
        try {
          final decoded = jsonDecode(rawUser);
          if (decoded is Map) {
            _user = AppUser.fromJson(Map<String, dynamic>.from(decoded));
            userListenable.value = _user;
          }
        } catch (_) {
          // Abaikan data korup.
        }
      }
    }
    _loaded = true;
  }

  Future<void> markOnboardingSeen() async {
    _hasSeenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingSeenKey, true);
  }

  Future<void> save({required String token, required AppUser user}) async {
    ApiClient.instance.onTokenRefreshed = _persistRefreshedToken;
    ApiClient.instance.setToken(token);
    _user = user;
    userListenable.value = user;
    _loaded = true;
    _hasSeenOnboarding = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    await prefs.setBool(_onboardingSeenKey, true);
  }

  Future<void> _persistRefreshedToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    if (ApiClient.instance.token == token) {
      await prefs.setString(_tokenKey, token);
    }
  }

  /// Kosongkan sesi in-memory tanpa menyentuh storage (khusus test).
  @visibleForTesting
  void resetForTesting() {
    _user = null;
    userListenable.value = null;
    _loaded = false;
    _hasSeenOnboarding = false;
    ApiClient.instance.setToken(null);
  }

  Future<void> updateUser(AppUser user) async {
    _user = user;
    userListenable.value = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<void> clear() async {
    ApiClient.instance.setToken(null);
    _user = null;
    userListenable.value = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }
}
