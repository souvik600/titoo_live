import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  final userIdController = TextEditingController();
  final passwordController = TextEditingController();

  final userIdError = ''.obs;
  final passwordError = ''.obs;
  final isPasswordHidden = true.obs;
  final isLoading = false.obs;

  void togglePasswordVisibility() {
    isPasswordHidden.value = !isPasswordHidden.value;
  }

  bool _validateInputs() {
    bool isValid = true;

    userIdError.value = '';
    passwordError.value = '';

    if (userIdController.text.isEmpty) {
      userIdError.value = 'Please enter your user ID';
      isValid = false;
    }

    if (passwordController.text.isEmpty) {
      passwordError.value = 'Please enter your password';
      isValid = false;
    } else if (passwordController.text.length < 6) {
      passwordError.value = 'Password must be at least 6 characters';
      isValid = false;
    }

    return isValid;
  }

  void login() async {
    if (!_validateInputs()) return;

    isLoading.value = true;

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    isLoading.value = false;

    // Navigate to home on success
    Get.offAllNamed(AppRoutes.HOME);
    Get.snackbar(
      'Success',
      'Login successful!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withValues(alpha: 0.2),
      colorText: Colors.white,
    );
  }

  void goToSignup() {
    Get.toNamed(AppRoutes.SIGNUP);
  }

  @override
  void onClose() {
    userIdController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}