// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:country_code_picker/country_code_picker.dart';
// import '../../../routes/app_routes.dart';
// import '../../../services/auth_service.dart';
//
// class SignupController extends GetxController {
//   final AuthService _authService = Get.find<AuthService>();
//
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   final nameController = TextEditingController();
//   final phoneController = TextEditingController();
//
//   final selectedRegion = 'Bangladesh'.obs;
//   final selectedGender = 'Male'.obs;
//   final countryCode = '+880'.obs;
//
//   final emailError = ''.obs;
//   final passwordError = ''.obs;
//   final nameError = ''.obs;
//   final phoneError = ''.obs;
//
//   final isLoading = false.obs;
//
//   void selectGender(String gender) {
//     selectedGender.value = gender;
//   }
//
//   // Callback for CountryCodePicker
//   void onCountryChange(CountryCode country) {
//     countryCode.value = country.dialCode ?? '+880';
//     selectedRegion.value = country.name ?? 'Bangladesh';
//   }
//
//   bool _validateInputs() {
//     bool isValid = true;
//     emailError.value = '';
//     passwordError.value = '';
//     nameError.value = '';
//     phoneError.value = '';
//
//     if (emailController.text.isEmpty || !GetUtils.isEmail(emailController.text)) {
//       emailError.value = 'Please enter a valid email';
//       isValid = false;
//     }
//
//     if (passwordController.text.length < 6) {
//       passwordError.value = 'Password must be at least 6 characters';
//       isValid = false;
//     }
//
//     if (nameController.text.isEmpty) {
//       nameError.value = 'Please enter your nickname';
//       isValid = false;
//     }
//
//     if (phoneController.text.isEmpty) {
//       phoneError.value = 'Please enter a phone number';
//       isValid = false;
//     }
//
//     return isValid;
//   }
//
//   Future<void> signup() async {
//     if (!_validateInputs()) return;
//
//     isLoading.value = true;
//
//     final fullPhone = '${countryCode.value}${phoneController.text.trim()}';
//
//     final success = await _authService.register(
//       email: emailController.text.trim(),
//       password: passwordController.text,
//       name: nameController.text.trim(),
//       county: selectedRegion.value,
//       gender: selectedGender.value,
//       phone: fullPhone,
//     );
//
//     isLoading.value = false;
//
//     if (success) {
//       Get.offAllNamed(AppRoutes.HOME);
//       Get.snackbar('Success', 'Account created successfully!');
//     }
//   }
//
//   @override
//   void onClose() {
//     emailController.dispose();
//     passwordController.dispose();
//     nameController.dispose();
//     phoneController.dispose();
//     super.onClose();
//   }
// }
