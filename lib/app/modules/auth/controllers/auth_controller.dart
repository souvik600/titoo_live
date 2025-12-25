import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../services/api_service.dart';
import '../../../services/facebook_auth_service.dart';
import '../../../services/google_auth_service.dart';
import '../../../services/storage_service.dart';
import '../../../../utils/api_exception.dart';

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
        await fetchUserProfile();
      } else {
        await fetchUserProfile();
      }
    } else {
      authStatus.value = AuthStatus.unauthenticated;
    }
  }

  // ═══════════════════════ EMAIL LOGIN ═════════════════════════════════════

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

  void resetOtpStatus() {
    otpStatus.value = OtpStatus.initial;
  }

  // ═══════════════════════ FACEBOOK LOGIN ══════════════════════════════════

  /// Complete Facebook Login with user data
  Future<bool> loginWithFacebook(String accessToken) async {
    return await _socialLogin('facebook', accessToken);
  }

  /// Facebook login using FacebookAuthService
  Future<bool> handleFacebookLogin() async {
    try {
      isLoading.value = true;
      authStatus.value = AuthStatus.loading;
      errorMessage.value = '';

      debugPrint('🔵 Starting Facebook Authentication...');

      // Use FacebookAuthService for login
      final fbResult = await FacebookAuthService.to.login(
        permissions: ['email', 'public_profile'],
      );

      if (!fbResult.success) {
        throw ApiException(message: fbResult.errorMessage ?? 'Facebook login failed');
      }

      debugPrint('✅ Facebook Auth Success');
      debugPrint('   Email: ${fbResult.email}');
      debugPrint('   Name: ${fbResult.name}');
      debugPrint('   User ID: ${fbResult.userId}');

      // Send to backend
      final success = await _socialLogin('facebook', fbResult.accessToken!);

      if (!success) {
        // If backend fails, logout from Facebook
        await FacebookAuthService.to.logout();
      }

      return success;
    } catch (e) {
      _handleError(ApiException(message: e.toString()));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

// ═══════════════════════ GOOGLE LOGIN ════════════════════════════════════

  /// Google login using GoogleAuthService
  Future<bool> handleGoogleLogin() async {
    try {
      isLoading.value = true;
      authStatus.value = AuthStatus.loading;
      errorMessage.value = '';

      debugPrint('🔵 Starting Google Authentication...');

      // Use GoogleAuthService for login
      final googleResult = await GoogleAuthService.to.login();

      if (!googleResult.success) {
        throw ApiException(
          message: googleResult.errorMessage ?? 'Google login failed',
        );
      }

      debugPrint('✅ Google Auth Success');
      debugPrint('   Email: ${googleResult.email}');
      debugPrint('   Name: ${googleResult.name}');
      debugPrint('   User ID: ${googleResult.userId}');

      // Send to backend
      final success = await _socialLogin('google', googleResult.idToken!);

      if (!success) {
        // If backend fails, logout from Google
        await GoogleAuthService.to.logout();
      }

      return success;
    } catch (e) {
      _handleError(ApiException(message: e.toString()));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ APPLE LOGIN ═════════════════════════════════════

  Future<bool> loginWithApple(String identityToken) async {
    return await _socialLogin('apple', identityToken);
  }

  // ═══════════════════════ GENERIC SOCIAL LOGIN ════════════════════════════

  Future<bool> _socialLogin(String provider, String token) async {
    try {
      isLoading.value = true;
      authStatus.value = AuthStatus.loading;
      errorMessage.value = '';

      debugPrint('🔐 Attempting $provider login...');
      debugPrint('   Token length: ${token.length}');

      final response = await ApiService.to.socialLogin(provider, token);

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        await _handleAuthSuccess(response.data);
        debugPrint('✅ $provider login successful!');
        return true;
      } else {
        throw ApiException(
          message: response.data['message'] ?? '$provider login failed',
          statusCode: response.statusCode,
        );
      }
    } on DioException catch (e) {
      debugPrint('❌ DioException: ${e.message}');
      debugPrint('❌ Response: ${e.response?.data}');
      _handleError(ApiException.fromDioError(e));
      return false;
    } catch (e) {
      debugPrint('❌ Error: $e');
      _handleError(ApiException(message: e.toString()));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ PROFILE MANAGEMENT ══════════════════════════════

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
      debugPrint('❌ Error fetching profile: $e');
      return false;
    }
  }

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

  Future<void> logout() async {
    try {
      isLoading.value = true;

      // Logout from Facebook if logged in
      if (FacebookAuthService.to.isLoggedIn) {
        await FacebookAuthService.to.logout();
      }

      // Clear local data
      StorageService.to.logout();

      // Reset state
      currentUser.value = null;
      authStatus.value = AuthStatus.unauthenticated;
      errorMessage.value = '';
      otpStatus.value = OtpStatus.initial;

      // Navigate to login
      Get.offAllNamed('/login');

      debugPrint('✅ User logged out successfully');
    } catch (e) {
      debugPrint('❌ Logout error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ PRIVATE HELPERS ═════════════════════════════════

  Future<void> _handleAuthSuccess(dynamic data) async {
    try {
      // Extract token
      final token = data['token'] as String?;
      if (token != null && token.isNotEmpty) {
        StorageService.to.saveToken(token);
        debugPrint('✅ Token saved');
      }

      // Extract user data
      final userData = data['user'];
      if (userData != null) {
        final user = UserModel.fromJson(userData);
        currentUser.value = user;
        StorageService.to.saveUser(user);
        debugPrint('✅ User data saved: ${user.name}');
      }

      authStatus.value = AuthStatus.authenticated;

      _showSuccess('Login successful!');

      // Navigate to home
      Get.offAllNamed('/home');
    } catch (e) {
      debugPrint('❌ Error handling auth success: $e');
      throw ApiException(message: 'Failed to process authentication');
    }
  }

  void _handleError(ApiException exception) {
    errorMessage.value = exception.message;
    authStatus.value = AuthStatus.error;

    debugPrint('❌ Auth Error: ${exception.message}');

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

  void clearError() {
    errorMessage.value = '';
    if (authStatus.value == AuthStatus.error) {
      authStatus.value = StorageService.to.isLoggedIn
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated;
    }
  }
}