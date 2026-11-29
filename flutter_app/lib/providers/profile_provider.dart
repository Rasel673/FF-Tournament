import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../data/models/support_model.dart';
import '../data/models/user_model.dart';

class ProfileProvider extends ChangeNotifier {
  final ApiClient apiClient;

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;
  UserModel? _profile;
  SupportModel? _support;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  UserModel? get profile => _profile;
  SupportModel? get support => _support;

  ProfileProvider({required this.apiClient});

  Future<void> fetchProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await apiClient.get(ApiEndpoints.profile);
      final data = response.data['data'] ?? response.data;
      if (data != null) {
        _profile = UserModel.fromJson(data);
      }
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchSupport() async {
    try {
      final response = await apiClient.get(ApiEndpoints.support);
      final data = response.data['data'] as Map<String, dynamic>?;
      if (data != null) {
        _support = SupportModel.fromJson(data);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> updateProfile({
    required String name,
    String? uid,
    String? gameUid,
    String? phone,
    File? avatar,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final fields = {
        'name': name,
        'uid': uid ?? gameUid ?? '',
        'phone': phone ?? _profile?.phone ?? '',
      };

      dynamic response;
      if (avatar != null) {
        response = await apiClient.uploadFile(
          ApiEndpoints.profile,
          fields: fields,
          fileKey: 'avatar',
          file: avatar,
        );
      } else {
        response = await apiClient.post(ApiEndpoints.profile, data: fields);
      }

      final data = response.data['data'] ?? response.data;
      if (data != null) {
        _profile = UserModel.fromJson(data);
      }
      _successMessage = 'Profile updated successfully!';
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.userFriendlyMessage;
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
