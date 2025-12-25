import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:get/get.dart';

/// Facebook Authentication Result Model
class FacebookAuthResult {
  final bool success;
  final String? accessToken;
  final String? userId;
  final String? email;
  final String? name;
  final String? pictureUrl;
  final String? errorMessage;

  FacebookAuthResult({
    required this.success,
    this.accessToken,
    this.userId,
    this.email,
    this.name,
    this.pictureUrl,
    this.errorMessage,
  });

  @override
  String toString() {
    return 'FacebookAuthResult(success: $success, userId: $userId, email: $email, name: $name)';
  }
}

/// Facebook Authentication Service
class FacebookAuthService extends GetxService {
  static FacebookAuthService get to => Get.find<FacebookAuthService>();

  // Observable states
  final RxBool isLoading = false.obs;
  final Rx<AccessToken?> currentAccessToken = Rx<AccessToken?>(null);
  final RxMap<String, dynamic> userData = <String, dynamic>{}.obs;

  /// Initialize the service
  Future<FacebookAuthService> init() async {
    debugPrint('🔵 Initializing Facebook Auth Service...');

    // Check if user is already logged in
    final accessToken = await FacebookAuth.instance.accessToken;
    if (accessToken != null && !accessToken.isExpired) {
      currentAccessToken.value = accessToken;
      await _fetchUserData();
      debugPrint('✅ Facebook: User already logged in');
    } else {
      debugPrint('ℹ️ Facebook: No active session');
    }

    return this;
  }

  /// Check if user is logged in to Facebook
  bool get isLoggedIn => currentAccessToken.value != null && !currentAccessToken.value!.isExpired;

  /// Get current access token
  String? get accessToken => currentAccessToken.value?.token;

  /// Login with Facebook
  Future<FacebookAuthResult> login({
    List<String> permissions = const ['email', 'public_profile'],
  }) async {
    try {
      isLoading.value = true;
      debugPrint('🔵 Starting Facebook Login...');

      // Log out first to ensure fresh login
      await FacebookAuth.instance.logOut();
      debugPrint('🔄 Cleared previous Facebook session');

      // Request login
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: permissions,
        loginBehavior: LoginBehavior.dialogOnly,
      );

      debugPrint('🔵 Facebook Login Status: ${result.status}');

      switch (result.status) {
        case LoginStatus.success:
          currentAccessToken.value = result.accessToken;
          await _fetchUserData();

          debugPrint('✅ Facebook Login Success!');
          debugPrint('   Token: ${result.accessToken!.token.substring(0, 20)}...');
          debugPrint('   User ID: ${result.accessToken!.userId}');
          debugPrint('   Expires: ${result.accessToken!.expires}');

          return FacebookAuthResult(
            success: true,
            accessToken: result.accessToken!.token,
            userId: result.accessToken!.userId,
            email: userData['email'],
            name: userData['name'],
            pictureUrl: userData['picture']?['data']?['url'],
          );

        case LoginStatus.cancelled:
          debugPrint('❌ Facebook Login: Cancelled by user');
          return FacebookAuthResult(
            success: false,
            errorMessage: 'Login cancelled by user',
          );

        case LoginStatus.failed:
          debugPrint('❌ Facebook Login Failed: ${result.message}');
          return FacebookAuthResult(
            success: false,
            errorMessage: result.message ?? 'Facebook login failed',
          );

        case LoginStatus.operationInProgress:
          debugPrint('⏳ Facebook Login: Operation in progress');
          return FacebookAuthResult(
            success: false,
            errorMessage: 'Login operation in progress',
          );
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Facebook Login Error: $e');
      debugPrint('Stack trace: $stackTrace');
      return FacebookAuthResult(
        success: false,
        errorMessage: e.toString(),
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// Fetch user data from Facebook
  Future<void> _fetchUserData() async {
    try {
      final data = await FacebookAuth.instance.getUserData(
        fields: "id,name,email,picture.width(200).height(200),first_name,last_name,birthday,gender",
      );
      userData.value = data;
      debugPrint('📋 Facebook User Data: $data');
    } catch (e) {
      debugPrint('⚠️ Error fetching Facebook user data: $e');
    }
  }

  /// Get user profile picture URL
  Future<String?> getProfilePictureUrl({int width = 200, int height = 200}) async {
    try {
      final data = await FacebookAuth.instance.getUserData(
        fields: "picture.width($width).height($height)",
      );
      return data['picture']?['data']?['url'];
    } catch (e) {
      debugPrint('⚠️ Error getting profile picture: $e');
      return null;
    }
  }

  /// Logout from Facebook
  Future<void> logout() async {
    try {
      debugPrint('🔵 Logging out from Facebook...');
      await FacebookAuth.instance.logOut();
      currentAccessToken.value = null;
      userData.clear();
      debugPrint('✅ Facebook logout successful');
    } catch (e) {
      debugPrint('❌ Facebook logout error: $e');
    }
  }

  /// Check current login status
  Future<bool> checkLoginStatus() async {
    try {
      final accessToken = await FacebookAuth.instance.accessToken;
      if (accessToken != null && !accessToken.isExpired) {
        currentAccessToken.value = accessToken;
        await _fetchUserData();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('⚠️ Error checking Facebook login status: $e');
      return false;
    }
  }

  /// Get access token (refresh if needed)
  Future<String?> getValidAccessToken() async {
    try {
      final accessToken = await FacebookAuth.instance.accessToken;

      if (accessToken == null) {
        debugPrint('⚠️ No Facebook access token');
        return null;
      }

      if (accessToken.isExpired) {
        debugPrint('🔄 Access token expired, need to re-login');
        return null;
      }

      return accessToken.token;
    } catch (e) {
      debugPrint('⚠️ Error getting access token: $e');
      return null;
    }
  }

  /// Express login (Android only - uses previously logged accounts)
  Future<FacebookAuthResult> expressLogin() async {
    try {
      isLoading.value = true;
      debugPrint('🔵 Attempting Facebook Express Login...');

      final result = await FacebookAuth.instance.expressLogin();

      if (result.status == LoginStatus.success) {
        currentAccessToken.value = result.accessToken;
        await _fetchUserData();

        return FacebookAuthResult(
          success: true,
          accessToken: result.accessToken!.token,
          userId: result.accessToken!.userId,
          email: userData['email'],
          name: userData['name'],
        );
      } else {
        return FacebookAuthResult(
          success: false,
          errorMessage: result.message ?? 'Express login failed',
        );
      }
    } catch (e) {
      debugPrint('⚠️ Express login not available: $e');
      return FacebookAuthResult(
        success: false,
        errorMessage: 'Express login not available',
      );
    } finally {
      isLoading.value = false;
    }
  }
}