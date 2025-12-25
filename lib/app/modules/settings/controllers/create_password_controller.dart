import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CreatePasswordController extends GetxController {
  // ═══════════════════════ TEXT CONTROLLERS ════════════════════════════════

  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // ═══════════════════════ OBSERVABLES ═════════════════════════════════════

  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // User ID passed from previous screen (OTP verification)
  final String userId;

  CreatePasswordController({required this.userId});

  // ═══════════════════════ GETTERS ═════════════════════════════════════════

  bool get isFormValid {
    return passwordController.text.isNotEmpty &&
        confirmPasswordController.text.isNotEmpty &&
        passwordController.text == confirmPasswordController.text &&
        passwordController.text.length >= 6;
  }

  // ═══════════════════════ ACTIONS ═════════════════════════════════════════

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  Future<void> createPassword() async {
    if (!isFormValid) {
      _showError('Please fill all fields correctly');
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showError('Passwords do not match');
      return;
    }

    if (passwordController.text.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Call your API to set the new password
      // You'll need to add this method to your ApiService
      // final response = await ApiService.to.createPassword(
      //   userId: userId,
      //   password: passwordController.text,
      // );

      // For now, simulate success
      await Future.delayed(const Duration(seconds: 1));

      Get.snackbar(
        'Success',
        'Password created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
        margin: const EdgeInsets.all(10),
      );

      // Navigate to login or home
      Get.offAllNamed('/login');

    } catch (e) {
      _showError('Failed to create password. Please try again.');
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
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}