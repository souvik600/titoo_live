import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthResult {
  final bool success;
  final String? idToken;
  final String? accessToken;
  final String? email;
  final String? name;
  final String? photoUrl;
  final String? userId;
  final String? errorMessage;

  GoogleAuthResult({
    required this.success,
    this.idToken,
    this.accessToken,
    this.email,
    this.name,
    this.photoUrl,
    this.userId,
    this.errorMessage,
  });

  factory GoogleAuthResult.success({
    required String idToken,
    String? accessToken,
    required String email,
    required String name,
    String? photoUrl,
    required String userId,
  }) {
    return GoogleAuthResult(
      success: true,
      idToken: idToken,
      accessToken: accessToken,
      email: email,
      name: name,
      photoUrl: photoUrl,
      userId: userId,
    );
  }

  factory GoogleAuthResult.failure(String errorMessage) {
    return GoogleAuthResult(
      success: false,
      errorMessage: errorMessage,
    );
  }

  @override
  String toString() {
    return 'GoogleAuthResult(success: $success, userId: $userId, email: $email, name: $name)';
  }
}

class GoogleAuthService extends GetxService {
  static GoogleAuthService get to => Get.find<GoogleAuthService>();

  late final GoogleSignIn _googleSignIn;

  // Observable states (matching FacebookAuthService pattern)
  final RxBool isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;

  bool get isLoggedIn => _isLoggedIn.value;
  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;

  @override
  void onInit() {
    super.onInit();
    _initializeGoogleSignIn();
  }

  void _initializeGoogleSignIn() {
    _googleSignIn = GoogleSignIn(
      scopes: ['email', 'profile'],
      serverClientId:
      '921762012028-4fuiqo352iuvokpjbo6p91s6qgpeuhv6.apps.googleusercontent.com',
    );

    // Listen to sign-in state changes
    _googleSignIn.onCurrentUserChanged.listen((account) {
      _isLoggedIn.value = account != null;
      debugPrint('🔵 Google Sign-In state changed: ${account?.email}');
    });
  }

  /// Sign in with Google
  Future<GoogleAuthResult> login() async {
    try {
      isLoading.value = true;
      debugPrint('🔵 Starting Google Sign-In...');

      // Sign out first to ensure account picker shows
      await _googleSignIn.signOut();

      // Attempt to sign in
      final GoogleSignInAccount? account = await _googleSignIn.signIn();

      if (account == null) {
        debugPrint('⚠️ Google Sign-In cancelled by user');
        return GoogleAuthResult.failure('Sign-in cancelled');
      }

      debugPrint('✅ Google Sign-In successful');
      debugPrint('   Email: ${account.email}');
      debugPrint('   Name: ${account.displayName}');
      debugPrint('   ID: ${account.id}');

      // Get authentication tokens
      final GoogleSignInAuthentication auth = await account.authentication;

      if (auth.idToken == null) {
        debugPrint('❌ Failed to get ID token');
        return GoogleAuthResult.failure('Failed to get authentication token');
      }

      debugPrint('✅ Got ID Token: ${auth.idToken!.substring(0, 20)}...');
      debugPrint('✅ Got Access Token: ${auth.accessToken?.substring(0, 20)}...');

      return GoogleAuthResult.success(
        idToken: auth.idToken!,
        accessToken: auth.accessToken,
        email: account.email,
        name: account.displayName ?? '',
        photoUrl: account.photoUrl,
        userId: account.id,
      );
    } catch (e) {
      debugPrint('❌ Google Sign-In Error: $e');
      return GoogleAuthResult.failure('Google Sign-In failed: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign in silently (if previously signed in)
  Future<GoogleAuthResult?> signInSilently() async {
    try {
      isLoading.value = true;
      debugPrint('🔵 Attempting silent Google Sign-In...');

      final GoogleSignInAccount? account = await _googleSignIn.signInSilently();

      if (account == null) {
        debugPrint('⚠️ No previous Google Sign-In found');
        return null;
      }

      final GoogleSignInAuthentication auth = await account.authentication;

      if (auth.idToken == null) {
        return null;
      }

      return GoogleAuthResult.success(
        idToken: auth.idToken!,
        accessToken: auth.accessToken,
        email: account.email,
        name: account.displayName ?? '',
        photoUrl: account.photoUrl,
        userId: account.id,
      );
    } catch (e) {
      debugPrint('❌ Silent Google Sign-In failed: $e');
      return null;
    } finally {
      isLoading.value = false;
    }
  }

  /// Sign out from Google
  Future<void> logout() async {
    try {
      isLoading.value = true;
      debugPrint('🔵 Signing out from Google...');
      await _googleSignIn.signOut();
      _isLoggedIn.value = false;
      debugPrint('✅ Google Sign-Out successful');
    } catch (e) {
      debugPrint('❌ Google Sign-Out error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Disconnect (revoke access)
  Future<void> disconnect() async {
    try {
      isLoading.value = true;
      debugPrint('🔵 Disconnecting Google account...');
      await _googleSignIn.disconnect();
      _isLoggedIn.value = false;
      debugPrint('✅ Google disconnect successful');
    } catch (e) {
      debugPrint('❌ Google disconnect error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Check current login status
  Future<bool> checkLoginStatus() async {
    try {
      final account = await _googleSignIn.signInSilently(suppressErrors: true);
      if (account != null) {
        _isLoggedIn.value = true;
        return true;
      }
      _isLoggedIn.value = false;
      return false;
    } catch (e) {
      debugPrint('⚠️ Error checking Google login status: $e');
      _isLoggedIn.value = false;
      return false;
    }
  }

  /// Get valid ID token (for backend authentication)
  Future<String?> getValidIdToken() async {
    try {
      final account = _googleSignIn.currentUser;

      if (account == null) {
        debugPrint('⚠️ No Google account signed in');
        return null;
      }

      final auth = await account.authentication;

      if (auth.idToken == null) {
        debugPrint('⚠️ No ID token available');
        return null;
      }

      return auth.idToken;
    } catch (e) {
      debugPrint('⚠️ Error getting ID token: $e');
      return null;
    }
  }

  /// Get valid access token
  Future<String?> getValidAccessToken() async {
    try {
      final account = _googleSignIn.currentUser;

      if (account == null) {
        debugPrint('⚠️ No Google account signed in');
        return null;
      }

      final auth = await account.authentication;

      if (auth.accessToken == null) {
        debugPrint('⚠️ No access token available');
        return null;
      }

      return auth.accessToken;
    } catch (e) {
      debugPrint('⚠️ Error getting access token: $e');
      return null;
    }
  }
}