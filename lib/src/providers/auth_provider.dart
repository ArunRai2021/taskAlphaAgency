import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:warranty_keeper/src/models/user.dart';
import 'package:warranty_keeper/src/services/api_services.dart';
import 'package:warranty_keeper/utils/token_storage.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final TokenStorage _storage = TokenStorage();
  bool _isAuthenticated = false;
  bool _isLoading = true;
  User? _user;
  Timer? _refreshTimer;

  bool get isAuthenticated => _isAuthenticated;

  bool get isLoading => _isLoading;

  User? get user => _user;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    // check if we have tokens
    final access = await _storage.getAccessToken();
    if (access != null) {
      _isAuthenticated = true;
      _startPeriodicRefresh();
      await fetchProfile();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final resp = await _api.post('login', {
        'username': username,
        'password': password,
      }, auth: false);
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body) as Map<String, dynamic>;
        if (data['error'] == false && data['token'] != null) {
          final access = data['token']['access_token'] as String;
          final refresh = data['token']['refresh_token'] as String;
          await _storage.saveTokens(access, refresh);
          _isAuthenticated = true;
          _startPeriodicRefresh();
          await fetchProfile();
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }
    } catch (e) {
      // handle or log
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(minutes: 10), (_) async {
      await refreshToken();
    });
  }

  Future<bool> refreshToken() async {
    final refresh = await _storage.getRefreshToken();
    if (refresh == null) return false;
    try {
      final resp = await _api.post('refresh_token', {
        'refresh': refresh,
      }, auth: false);
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body) as Map<String, dynamic>;
        final access = data['access'] as String;
        final newRefresh = data['refresh'] as String;
        await _storage.saveTokens(access, newRefresh);
        return true;
      }
    } catch (e) {
      // ignore
    }
    return false;
  }

  Future<User?> fetchProfile() async {
    try {
      final resp = await _api.get('user_info');
      if (resp.statusCode == 200) {
        final data = json.decode(resp.body) as Map<String, dynamic>;
        final userMap = data['data'] ?? data;
        _user = User.fromJson(userMap as Map<String, dynamic>);
        notifyListeners();
        return _user;
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
  }) async {
    try {
      final resp = await _api.post('update_profile', {
        'name': name,
        'email': email,
      }, auth: true);
      if (resp.statusCode == 200) {
        // update local model as well
        if (_user != null) {
          _user = User(
            id: _user!.id,
            name: name,
            email: email,
            mobile: _user!.mobile,
          );
        }
        notifyListeners();
        return true;
      }
    } catch (e) {}
    return false;
  }

  Future<void> logout() async {
    final refresh = await _storage.getRefreshToken();
    try {
      if (refresh != null) {
        await _api.post('logout', {'refresh': refresh}, auth: true);
      }
    } catch (e) {}
    await _storage.clear();
    _refreshTimer?.cancel();
    _isAuthenticated = false;
    _user = null;
    notifyListeners();
  }
}
