import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/storage/storage_service.dart';
import '../data/models/user_model.dart';

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final ApiClient apiClient;
  final StorageService storageService;

  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _errorMessage;
  String? _debugOtp;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _user != null;
  String? get errorMessage => _errorMessage;
  String? get debugOtp => _debugOtp;

  Future<void> fetchUser() => checkAuth();

  AuthProvider({
    required this.apiClient,
    required this.storageService,
  });

  Future<void> checkAuth() async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final token = await storageService.getToken();
      if (token == null || token.isEmpty) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return;
      }

      final cachedUser = storageService.getUserData();
      if (cachedUser != null) {
        try {
          _user = UserModel.fromJson(jsonDecode(cachedUser));
        } catch (_) {}
      }

      // Fetch fresh profile from backend
      final response = await apiClient.get(ApiEndpoints.profile);
      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        _user = UserModel.fromJson(data);
        await storageService.saveUserData(jsonEncode(_user!.toJson()));
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      // If cached user exists and token is valid, remain authenticated offline
      if (_user != null) {
        _status = AuthStatus.authenticated;
      } else {
        _status = AuthStatus.unauthenticated;
      }
    }

    notifyListeners();
  }

  Future<bool> sendOtp({
    required String phone,
    required String purpose, // 'register' or 'login'
    String? name,
  }) async {
    _errorMessage = null;
    _debugOtp = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        ApiEndpoints.sendOtp,
        data: {
          'phone': phone,
          'purpose': purpose,
          if (name != null && name.isNotEmpty) 'name': name,
        },
      );

      if (response.data is Map<String, dynamic>) {
        _debugOtp = response.data['debug_otp']?.toString();
      }

      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> resendOtp({
    required String phone,
    String? purpose,
  }) async {
    _errorMessage = null;
    _debugOtp = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        ApiEndpoints.resendOtp,
        data: {
          'phone': phone,
          if (purpose != null) 'purpose': purpose,
        },
      );

      if (response.data is Map<String, dynamic>) {
        _debugOtp = response.data['debug_otp']?.toString();
      }

      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyOtp({
    required String phone,
    required String otp,
    String? name,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.post(
        ApiEndpoints.verifyOtp,
        data: {
          'phone': phone,
          'otp': otp,
          if (name != null && name.isNotEmpty) 'name': name,
        },
      );

      final token = response.data['token'] as String?;
      final userData = response.data['user'];

      if (token != null && userData != null) {
        await storageService.saveToken(token);
        _user = UserModel.fromJson(userData);
        await storageService.saveUserData(jsonEncode(_user!.toJson()));
        await storageService.saveRememberedPhone(phone);
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      }

      _errorMessage = 'Invalid response from server.';
      notifyListeners();
      return false;
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> login({
    required String phone,
    required String otp,
  }) async {
    return verifyOtp(phone: phone, otp: otp);
  }

  Future<void> updateUserData(UserModel updated) async {
    _user = updated;
    await storageService.saveUserData(jsonEncode(updated.toJson()));
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await apiClient.post(ApiEndpoints.logout);
    } catch (_) {}

    await storageService.clearAll();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
