import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class SignupController extends GetxController {
  final idController = TextEditingController(text: '6312584523');
  final nicknameController = TextEditingController(text: 'Addam Riddel');

  final nicknameError = ''.obs;
  final selectedRegion = 'Bangladesh'.obs;
  final selectedGender = 'Male'.obs;
  final isLoading = false.obs;

  void selectGender(String gender) {
    selectedGender.value = gender;
  }

  void showRegionPicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Color(0xFF2D1B23),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Text('🇧🇩', style: TextStyle(fontSize: 24)),
              title: const Text('Bangladesh', style: TextStyle(color: Colors.white)),
              onTap: () {
                selectedRegion.value = 'Bangladesh';
                Get.back();
              },
            ),
            ListTile(
              leading: const Text('🇮🇳', style: TextStyle(fontSize: 24)),
              title: const Text('India', style: TextStyle(color: Colors.white)),
              onTap: () {
                selectedRegion.value = 'India';
                Get.back();
              },
            ),
            ListTile(
              leading: const Text('🇵🇰', style: TextStyle(fontSize: 24)),
              title: const Text('Pakistan', style: TextStyle(color: Colors.white)),
              onTap: () {
                selectedRegion.value = 'Pakistan';
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  bool _validateInputs() {
    nicknameError.value = '';

    if (nicknameController.text.isEmpty) {
      nicknameError.value = 'Please enter your nickname';
      return false;
    }

    return true;
  }

  void signup() async {
    if (!_validateInputs()) return;

    isLoading.value = true;

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    isLoading.value = false;

    // Navigate to phone verification on success
    Get.toNamed(AppRoutes.PHONE_VERIFICATION);
    Get.snackbar(
      'Success',
      'Account created successfully!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withValues(alpha: 0.2),
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    idController.dispose();
    nicknameController.dispose();
    super.onClose();
  }
}
