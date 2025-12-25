import 'dart:async';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'auth_controller.dart';

class PhoneAuthController extends GetxController {
  final AuthController _authController = AuthController.to;

  // Controllers
  final phoneController = TextEditingController();
  final pinController = TextEditingController();

  // State
  final RxBool isOtpSent = false.obs;
  final RxInt resendTimer = 0.obs;
  final RxString countryCode = '+880'.obs;
  final RxString phoneError = ''.obs;

  Timer? _timer;

  @override
  void onClose() {
    phoneController.dispose();
    pinController.dispose();
    _timer?.cancel();
    super.onClose();
  }

  // ═══════════════════════ SEND OTP ═══════════════════════════════════════

  Future<void> sendOtp() async {
    phoneError.value = '';

    final phone = phoneController.text.trim();

    // Validation
    if (phone.isEmpty) {
      phoneError.value = 'Please enter your phone number';
      return;
    }

    if (phone.length < 8) {
      phoneError.value = 'Please enter a valid phone number';
      return;
    }

    final fullPhone = countryCode.value + phone;
    debugPrint('📱 Sending OTP to: $fullPhone');

    final success = await _authController.requestOtp(fullPhone);

    if (success) {
      isOtpSent.value = true;
      startResendTimer();
    } else {
      phoneError.value = _authController.errorMessage.value;
    }
  }

  // ═══════════════════════ VERIFY OTP ══════════════════════════════════════

  Future<void> verifyOtp() async {
    final otp = pinController.text;

    if (otp.length != 6) {
      Get.snackbar(
        'Error',
        'Please enter complete 6-digit OTP',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(10),
      );
      return;
    }

    final fullPhone = countryCode.value + phoneController.text.trim();
    debugPrint('🔐 Verifying OTP for: $fullPhone');

    final success = await _authController.verifyOtp(
      phone: fullPhone,
      code: otp,
    );

    if (success) {
      // Clear fields
      phoneController.clear();
      pinController.clear();
      resetState();
    } else {
      // Show error
      pinController.clear();
      Get.snackbar(
        'Verification Failed',
        _authController.errorMessage.value.isNotEmpty
            ? _authController.errorMessage.value
            : 'Invalid OTP. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(10),
      );
    }
  }

  // ═══════════════════════ RESEND OTP ══════════════════════════════════════

  Future<void> resendOtp() async {
    final fullPhone = countryCode.value + phoneController.text.trim();
    debugPrint('🔄 Resending OTP to: $fullPhone');

    final success = await _authController.requestOtp(fullPhone);

    if (success) {
      pinController.clear();
      startResendTimer();
      Get.snackbar(
        'Success',
        'OTP sent successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        colorText: Colors.green.shade900,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
    }
  }

  // ═══════════════════════ TIMER ═══════════════════════════════════════════

  void startResendTimer() {
    _timer?.cancel();
    resendTimer.value = 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendTimer.value > 0) {
        resendTimer.value--;
      } else {
        timer.cancel();
      }
    });
  }

  void stopTimer() {
    _timer?.cancel();
    resendTimer.value = 0;
  }

  // ═══════════════════════ STATE MANAGEMENT ════════════════════════════════

  void changeNumber() {
    isOtpSent.value = false;
    pinController.clear();
    stopTimer();
    _authController.resetOtpStatus();
  }

  void resetState() {
    isOtpSent.value = false;
    phoneError.value = '';
    pinController.clear();
    stopTimer();
  }

  void setCountryCode(String code) {
    countryCode.value = code;
  }
}