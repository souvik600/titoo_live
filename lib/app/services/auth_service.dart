import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'api_service.dart';
import '../data/models/user_model.dart';
import 'storage_service.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  // ═══════════════════════ OBSERVABLES ═════════════════════════════════════

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isLoggedIn = false.obs;
  final RxString errorMessage = ''.obs;

  // ═══════════════════════ GETTERS ═════════════════════════════════════════

  UserModel? get user => currentUser.value;
  String? get token => StorageService.to.getToken();
  String get userId => currentUser.value?.id ?? '';
  String get userName => currentUser.value?.displayName ?? 'User';
  String? get userAvatar => currentUser.value?.avatar;

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  Future<AuthService> init() async {
    await _checkAuthStatus();
    return this;
  }

  Future<void> _checkAuthStatus() async {
    if (StorageService.to.isLoggedIn) {
      final savedUser = StorageService.to.getUser();
      if (savedUser != null) {
        currentUser.value = savedUser;
        isLoggedIn.value = true;
        // Fetch fresh data
        await fetchUserProfile();
      } else {
        await fetchUserProfile();
      }
    } else {
      isLoggedIn.value = false;
    }
  }

  // ═══════════════════════ LOGIN ═══════════════════════════════════════════

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.to.login(email, password);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _handleAuthSuccess(response.data);
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ REGISTER ════════════════════════════════════════

  Future<bool> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String county,
    required String gender,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.to.register(
        email: email,
        password: password,
        name: name,
        phone: phone,
        county: county,
        gender: gender,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _handleAuthSuccess(response.data);
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ OTP ═════════════════════════════════════════════

  Future<bool> requestOtp(String phone) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.to.requestOtp(phone);
      return response.statusCode == 200 || response.statusCode == 201;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> verifyOtp({required String phone, required String code}) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.to.verifyOtp(phone, code);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _handleAuthSuccess(response.data);
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ SOCIAL LOGIN ════════════════════════════════════

  Future<bool> socialLogin(String provider, String token) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.to.socialLogin(provider, token);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _handleAuthSuccess(response.data);
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ PROFILE ═════════════════════════════════════════

  Future<bool> fetchUserProfile() async {
    try {
      final response = await ApiService.to.getMyProfile();

      if (response.statusCode == 200) {
        final userData = response.data['user'] ?? response.data;
        final user = UserModel.fromJson(userData);

        currentUser.value = user;
        StorageService.to.saveUser(user);
        isLoggedIn.value = true;

        return true;
      }
      return false;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        logout();
      }
      return false;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.to.updateProfileWithData(data);

      if (response.statusCode == 200) {
        final userData = response.data['user'] ?? response.data;
        final updatedUser = UserModel.fromJson(userData);

        currentUser.value = updatedUser;
        StorageService.to.saveUser(updatedUser);

        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }


  Future<bool> updateProfileWithAvatar({
    String? name,
    String? bio,
    String? location,
    String? privacy,
    String? county,
    String? gender,
    File? avatar,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.to.updateProfile(
        name: name,
        bio: bio,
        location: location,
        privacy: privacy,
        county: county,
        gender: gender,
        avatar: avatar,
      );

      if (response.statusCode == 200) {
        final userData = response.data['user'] ?? response.data;
        final updatedUser = UserModel.fromJson(userData);

        currentUser.value = updatedUser;
        StorageService.to.saveUser(updatedUser);

        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await ApiService.to.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      if (response.statusCode == 200) {
        _showSuccess('Password changed successfully!');
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ BLACKLIST ═══════════════════════════════════════

  Future<bool> addToBlacklist(String userId) async {
    try {
      final response = await ApiService.to.addToBlacklist(userId);
      if (response.statusCode == 200) {
        await fetchUserProfile(); // Refresh user data
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    }
  }

  Future<bool> removeFromBlacklist(String userId) async {
    try {
      final response = await ApiService.to.removeFromBlacklist(userId);
      if (response.statusCode == 200) {
        await fetchUserProfile();
        return true;
      }
      return false;
    } on DioException catch (e) {
      _handleError(e);
      return false;
    }
  }

  // ═══════════════════════ LOGOUT ══════════════════════════════════════════

  void logout() {
    StorageService.to.logout();
    currentUser.value = null;
    isLoggedIn.value = false;
    Get.offAllNamed('/login');
  }

  // ═══════════════════════ HELPERS ═════════════════════════════════════════

  Future<void> _handleAuthSuccess(dynamic data) async {
    final token = data['token'] as String?;
    if (token != null) {
      StorageService.to.saveToken(token);
    }

    final userData = data['user'];
    if (userData != null) {
      final user = UserModel.fromJson(userData);
      currentUser.value = user;
      StorageService.to.saveUser(user);
    }

    isLoggedIn.value = true;
  }

  void _handleError(DioException e) {
    String message = 'Something went wrong';

    if (e.response?.data != null) {
      final data = e.response!.data;
      if (data is Map<String, dynamic>) {
        message = data['message'] ?? data['error'] ?? message;
      }
    } else if (e.type == DioExceptionType.connectionTimeout) {
      message = 'Connection timeout';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      message = 'Server not responding';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'No internet connection';
    }

    errorMessage.value = message;

    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      margin: const EdgeInsets.all(10),
    );
  }

  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade900,
      margin: const EdgeInsets.all(10),
    );
  }
}