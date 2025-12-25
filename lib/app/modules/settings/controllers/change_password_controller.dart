import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../services/auth_service.dart';


class ChangePasswordController extends GetxController {
  // ═══════════════════════ TEXT CONTROLLERS ════════════════════════════════

  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // ═══════════════════════ OBSERVABLES ═════════════════════════════════════

  final RxBool isOldPasswordVisible = false.obs;
  final RxBool isNewPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // ═══════════════════════ GETTERS ═════════════════════════════════════════

  String get userId => AuthService.to.userId;

  bool get isFormValid {
    return oldPasswordController.text.isNotEmpty &&
        newPasswordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty &&
        newPasswordController.text == confirmPasswordController.text &&
        newPasswordController.text.length >= 6 &&
        oldPasswordController.text != newPasswordController.text;
  }

  // ═══════════════════════ ACTIONS ═════════════════════════════════════════

  void toggleOldPasswordVisibility() {
    isOldPasswordVisible.value = !isOldPasswordVisible.value;
  }

  void toggleNewPasswordVisibility() {
    isNewPasswordVisible.value = !isNewPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future<void> changePassword() async {
    // Validation
    if (oldPasswordController.text.isEmpty) {
      _showError('Please enter your old password');
      return;
    }

    if (newPasswordController.text.isEmpty) {
      _showError('Please enter a new password');
      return;
    }

    if (confirmPasswordController.text.isEmpty) {
      _showError('Please confirm your new password');
      return;
    }

    if (newPasswordController.text != confirmPasswordController.text) {
      _showError('New passwords do not match');
      return;
    }

    if (newPasswordController.text.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }

    if (oldPasswordController.text == newPasswordController.text) {
      _showError('New password must be different from old password');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Call AuthService to change password
      final success = await AuthService.to.changePassword(
        oldPassword: oldPasswordController.text,
        newPassword: newPasswordController.text,
      );

      if (success) {
        // Clear fields
        oldPasswordController.clear();
        newPasswordController.clear();
        confirmPasswordController.clear();

        // Show success message
        Get.snackbar(
          'Success',
          'Password changed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
          margin: const EdgeInsets.all(10),
          duration: const Duration(seconds: 2),
        );

        // Navigate back after a short delay
        await Future.delayed(const Duration(seconds: 1));
        Get.back();
      }

    } catch (e) {
      _showError('Failed to change password. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void _showError(String message) {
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

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onClose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}