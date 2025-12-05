import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class PhoneVerificationController extends GetxController {
  // Phone Input State
  final phoneController = TextEditingController();
  final countryCode = '+880'.obs;

  // OTP State
  final pinController = TextEditingController();
  final isOtpSent = false.obs;
  final isLoading = false.obs;
  final resendTimer = 60.obs;

  Timer? _timer;

  void showCountryPicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Text('🇧🇩', style: TextStyle(fontSize: 24)),
              title: const Text('Bangladesh (+880)', style: TextStyle(color: Colors.white)),
              onTap: () {
                countryCode.value = '+880';
                Get.back();
              },
            ),
            ListTile(
              leading: const Text('🇮🇳', style: TextStyle(fontSize: 24)),
              title: const Text('India (+91)', style: TextStyle(color: Colors.white)),
              onTap: () {
                countryCode.value = '+91';
                Get.back();
              },
            ),
            ListTile(
              leading: const Text('🇵🇰', style: TextStyle(fontSize: 24)),
              title: const Text('Pakistan (+92)', style: TextStyle(color: Colors.white)),
              onTap: () {
                countryCode.value = '+92';
                Get.back();
              },
            ),
          ],
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
    );
  }

  void sendOtp() async {
    if (phoneController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your phone number',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.2),
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    await Future.delayed(const Duration(seconds: 2));
    isLoading.value = false;

    isOtpSent.value = true;
    startResendTimer();
    pinController.clear();

    Get.snackbar(
      'OTP Sent',
      'Verification code sent to ${countryCode.value}${phoneController.text}',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withValues(alpha: 0.2),
      colorText: Colors.white,
    );
  }

  void startResendTimer() {
    resendTimer.value = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendTimer.value > 0) {
        resendTimer.value--;
      } else {
        timer.cancel();
      }
    });
  }

  void resendOtp() {
    sendOtp();
  }

  void verifyOtp() async {
    String otp = pinController.text;
    if (otp.length != 6) {
      Get.snackbar(
        'Error',
        'Please enter the complete 6-digit code',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withValues(alpha: 0.2),
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    await Future.delayed(const Duration(seconds: 2));
    isLoading.value = false;

    Get.offAllNamed(AppRoutes.HOME);
    Get.snackbar('Success', 'Phone number verified!', snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    phoneController.dispose();
    pinController.dispose();
    _timer?.cancel();
    super.onClose();
  }
}
