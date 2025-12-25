import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../services/auth_service.dart';

class LinkedAccountsController extends GetxController {
  // ═══════════════════════ OBSERVABLES ═════════════════════════════════════

  final RxBool isLoading = false.obs;
  final RxBool isGoogleConnected = false.obs;
  final RxBool isPhoneConnected = false.obs;
  final RxBool isFacebookConnected = false.obs;
  final RxBool isAppleConnected = false.obs;

  final RxString googleEmail = ''.obs;
  final RxString phoneNumber = ''.obs;

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    _loadLinkedAccounts();
  }

  // ═══════════════════════ LOAD DATA ═══════════════════════════════════════

  void _loadLinkedAccounts() {
    final user = AuthService.to.user;

    if (user != null) {
      // Check which accounts are connected based on user data
      // Adjust these fields based on your UserModel structure

      // Example: if your UserModel has these fields
     // isGoogleConnected.value = user.googleId?.isNotEmpty ?? false;
      isPhoneConnected.value = user.phone?.isNotEmpty ?? false;
      // isFacebookConnected.value = user.facebookId?.isNotEmpty ?? false;
      // isAppleConnected.value = user.appleId?.isNotEmpty ?? false;

      googleEmail.value = user.email ?? '';
      phoneNumber.value = user.phone ?? '';
    }
  }

  // ═══════════════════════ CONNECT GOOGLE ══════════════════════════════════

  Future<void> connectGoogle() async {
    try {
      isLoading.value = true;

      // Implement Google Sign-In
      // final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      // if (googleUser == null) return;

      // final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      // final token = googleAuth.accessToken;

      // Call your API to link the account
      // final success = await ApiService.to.linkSocialAccount('google', token);

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      isGoogleConnected.value = true;
      googleEmail.value = 'user@gmail.com'; // Get from actual Google sign-in

      _showSuccess('Google account connected successfully');

    } catch (e) {
      _showError('Failed to connect Google account');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ DISCONNECT GOOGLE ═══════════════════════════════

  Future<void> disconnectGoogle() async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Disconnect Google'),
        content: const Text('Are you sure you want to disconnect your Google account?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Disconnect'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      isLoading.value = true;

      // Call your API to unlink the account
      // final success = await ApiService.to.unlinkSocialAccount('google');

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      isGoogleConnected.value = false;
      googleEmail.value = '';

      _showSuccess('Google account disconnected');

    } catch (e) {
      _showError('Failed to disconnect Google account');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ PHONE LOGOUT ════════════════════════════════════

  Future<void> logoutPhone() async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout from this device?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      isLoading.value = true;

      // Logout the user
      await Future.delayed(const Duration(milliseconds: 500));
      AuthService.to.logout();

    } catch (e) {
      _showError('Failed to logout');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ CONNECT FACEBOOK ════════════════════════════════

  Future<void> connectFacebook() async {
    try {
      isLoading.value = true;

      // Implement Facebook Sign-In
      // Add facebook_auth package and implement

      _showInfo('Facebook integration coming soon');

    } catch (e) {
      _showError('Failed to connect Facebook account');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ CONNECT APPLE ═══════════════════════════════════

  Future<void> connectApple() async {
    try {
      isLoading.value = true;

      // Implement Apple Sign-In
      // Add sign_in_with_apple package and implement

      _showInfo('Apple integration coming soon');

    } catch (e) {
      _showError('Failed to connect Apple account');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ HELPERS ═════════════════════════════════════════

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

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      margin: const EdgeInsets.all(10),
    );
  }

  void _showInfo(String message) {
    Get.snackbar(
      'Info',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.shade100,
      colorText: Colors.blue.shade900,
      margin: const EdgeInsets.all(10),
    );
  }
}