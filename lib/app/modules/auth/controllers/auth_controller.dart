import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/api_exception.dart';
import '../../../services/api_service.dart';
import '../../../data/models/user_model.dart';
import '../../../services/storage_service.dart';


enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  error,
}

enum OtpStatus {
  initial,
  sending,
  sent,
  verifying,
  verified,
  error,
}

class AuthController extends GetxController {
  static AuthController get to => Get.find<AuthController>();

  // ═══════════════════════ OBSERVABLES ═════════════════════════════════════

  final Rx<AuthStatus> authStatus = AuthStatus.initial.obs;
  final Rx<OtpStatus> otpStatus = OtpStatus.initial.obs;
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);
  final RxString errorMessage = ''.obs;
  final RxBool isLoading = false.obs;

  // ═══════════════════════ GETTERS ═════════════════════════════════════════

  bool get isAuthenticated => authStatus.value == AuthStatus.authenticated;
  bool get isLoggedIn => StorageService.to.isLoggedIn;
  UserModel? get user => currentUser.value;
  String? get token => StorageService.to.getToken();

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
  }

  /// Check if user is already logged in
  Future<void> _checkAuthStatus() async {
    if (StorageService.to.isLoggedIn) {
      final savedUser = StorageService.to.getUser();
      if (savedUser != null) {
        currentUser.value = savedUser;
        authStatus.value = AuthStatus.authenticated;
        // Optionally fetch fresh user data
        await fetchUserProfile();
      } else {
        // Token exists but no user data, fetch profile
        await fetchUserProfile();
      }
    } else {
      authStatus.value = AuthStatus.unauthenticated;
    }
  }

  // ═══════════════════════ EMAIL LOGIN ═════════════════════════════════════

  /// Login with email and password
  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      isLoading.value = true;
      authStatus.value = AuthStatus.loading;
      errorMessage.value = '';

      final response = await ApiService.to.login(email, password);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _handleAuthSuccess(response.data);

        if (rememberMe) {
          StorageService.to.saveRememberEmail(email);
        } else {
          StorageService.to.removeRememberEmail();
        }

        return true;
      } else {
        throw ApiException(
          message: response.data['message'] ?? 'Login failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleError(ApiException.fromDioError(e));
      return false;
    } catch (e) {
      _handleError(ApiException(message: e.toString()));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ EMAIL REGISTER ══════════════════════════════════

  /// Register with email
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
      authStatus.value = AuthStatus.loading;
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
      } else {
        throw ApiException(
          message: response.data['message'] ?? 'Registration failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleError(ApiException.fromDioError(e));
      return false;
    } catch (e) {
      _handleError(ApiException(message: e.toString()));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ OTP AUTHENTICATION ══════════════════════════════

  /// Request OTP for phone number
  Future<bool> requestOtp(String phone) async {
    try {
      otpStatus.value = OtpStatus.sending;
      errorMessage.value = '';

      final response = await ApiService.to.requestOtp(phone);

      if (response.statusCode == 200 || response.statusCode == 201) {
        otpStatus.value = OtpStatus.sent;
        _showSuccess('OTP sent successfully!');
        return true;
      } else {
        throw ApiException(
          message: response.data['message'] ?? 'Failed to send OTP',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      otpStatus.value = OtpStatus.error;
      _handleError(ApiException.fromDioError(e));
      return false;
    } catch (e) {
      otpStatus.value = OtpStatus.error;
      _handleError(ApiException(message: e.toString()));
      return false;
    }
  }

  /// Verify OTP and authenticate
  Future<bool> verifyOtp({
    required String phone,
    required String code,
  }) async {
    try {
      otpStatus.value = OtpStatus.verifying;
      authStatus.value = AuthStatus.loading;
      errorMessage.value = '';

      final response = await ApiService.to.verifyOtp(phone, code);

      if (response.statusCode == 200 || response.statusCode == 201) {
        otpStatus.value = OtpStatus.verified;
        await _handleAuthSuccess(response.data);
        return true;
      } else {
        throw ApiException(
          message: response.data['message'] ?? 'OTP verification failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      otpStatus.value = OtpStatus.error;
      _handleError(ApiException.fromDioError(e));
      return false;
    } catch (e) {
      otpStatus.value = OtpStatus.error;
      _handleError(ApiException(message: e.toString()));
      return false;
    }
  }

  /// Reset OTP status
  void resetOtpStatus() {
    otpStatus.value = OtpStatus.initial;
  }

  // ═══════════════════════ SOCIAL LOGIN ════════════════════════════════════

  /// Login with Google
  Future<bool> loginWithGoogle(String idToken) async {
    return await _socialLogin('google', idToken);
  }

  /// Login with Facebook
  Future<bool> loginWithFacebook(String accessToken) async {
    return await _socialLogin('facebook', accessToken);
  }

  /// Login with Apple
  Future<bool> loginWithApple(String identityToken) async {
    return await _socialLogin('apple', identityToken);
  }

  /// Generic social login handler
  Future<bool> _socialLogin(String provider, String token) async {
    try {
      isLoading.value = true;
      authStatus.value = AuthStatus.loading;
      errorMessage.value = '';

      print('🔐 Attempting $provider login...');

      final response = await ApiService.to.socialLogin(provider, token);

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _handleAuthSuccess(response.data);
        print('✅ $provider login successful!');
        return true;
      } else {
        throw ApiException(
          message: response.data['message'] ?? '$provider login failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleError(ApiException.fromDioError(e));
      return false;
    } catch (e) {
      _handleError(ApiException(message: e.toString()));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ PROFILE MANAGEMENT ══════════════════════════════

  /// Fetch current user's profile
  Future<bool> fetchUserProfile() async {
    try {
      final response = await ApiService.to.getMyProfile();

      if (response.statusCode == 200) {
        final userData = response.data['user'] ?? response.data;
        final user = UserModel.fromJson(userData);

        currentUser.value = user;
        StorageService.to.saveUser(user);
        authStatus.value = AuthStatus.authenticated;

        return true;
      } else {
        throw ApiException(
          message: response.data['message'] ?? 'Failed to fetch profile',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await logout();
      }
      return false;
    } catch (e) {
      print('❌ Error fetching profile: $e');
      return false;
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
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

        _showSuccess('Profile updated successfully!');
        return true;
      } else {
        throw ApiException(
          message: response.data['message'] ?? 'Failed to update profile',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleError(ApiException.fromDioError(e));
      return false;
    } catch (e) {
      _handleError(ApiException(message: e.toString()));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Change password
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
      } else {
        throw ApiException(
          message: response.data['message'] ?? 'Failed to change password',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      _handleError(ApiException.fromDioError(e));
      return false;
    } catch (e) {
      _handleError(ApiException(message: e.toString()));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ LOGOUT ══════════════════════════════════════════

  /// Logout user
  Future<void> logout() async {
    try {
      isLoading.value = true;

      // Clear local data
      StorageService.to.logout();

      // Reset state
      currentUser.value = null;
      authStatus.value = AuthStatus.unauthenticated;
      errorMessage.value = '';
      otpStatus.value = OtpStatus.initial;

      // Navigate to login
      Get.offAllNamed('/login');

      print('✅ User logged out successfully');
    } catch (e) {
      print('❌ Logout error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ PRIVATE HELPERS ═════════════════════════════════

  /// Handle successful authentication response
  Future<void> _handleAuthSuccess(dynamic data) async {
    try {
      // Extract token
      final token = data['token'] as String?;
      if (token != null && token.isNotEmpty) {
        StorageService.to.saveToken(token);
        print('✅ Token saved');
      }

      // Extract user data
      final userData = data['user'];
      if (userData != null) {
        final user = UserModel.fromJson(userData);
        currentUser.value = user;
        StorageService.to.saveUser(user);
        print('✅ User data saved: ${user.name}');
      }

      authStatus.value = AuthStatus.authenticated;

      _showSuccess('Login successful!');

      // Navigate to home
      Get.offAllNamed('/home');
    } catch (e) {
      print('❌ Error handling auth success: $e');
      throw ApiException(message: 'Failed to process authentication');
    }
  }

  /// Handle errors
  void _handleError(ApiException exception) {
    errorMessage.value = exception.message;
    authStatus.value = AuthStatus.error;

    print('❌ Auth Error: ${exception.message}');

    Get.snackbar(
      'Error',
      exception.message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      duration: const Duration(seconds: 3),
      margin: const EdgeInsets.all(10),
      borderRadius: 10,
    );
  }

  /// Show success message
  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade900,
      duration: const Duration(seconds: 2),
      margin: const EdgeInsets.all(10),
      borderRadius: 10,
    );
  }

  /// Clear error
  void clearError() {
    errorMessage.value = '';
    if (authStatus.value == AuthStatus.error) {
      authStatus.value = StorageService.to.isLoggedIn
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    }
  }
}