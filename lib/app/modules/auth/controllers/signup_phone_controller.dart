// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../../routes/app_routes.dart';
// import '../../../services/auth_service.dart';
//
// class SignupPhoneController extends GetxController {
//   final AuthService _authService = Get.find<AuthService>();
//
//   final phoneController = TextEditingController();
//   final pinController = TextEditingController();
//   final countryCode = '+880'.obs;
//
//   final isLoading = false.obs;
//   final isOtpSent = false.obs;
//   final resendTimer = 60.obs;
//   Timer? _timer;
//
//   void showCountryPicker() {
//     Get.bottomSheet(
//       Container(
//         padding: const EdgeInsets.all(20),
//         decoration: const BoxDecoration(
//           color: Color(0xFF2D1B23),
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(20),
//             topRight: Radius.circular(20),
//           ),
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             ListTile(
//               leading: const Text('🇧🇩', style: TextStyle(fontSize: 24)),
//               title: const Text('Bangladesh (+880)', style: TextStyle(color: Colors.white)),
//               onTap: () {
//                 countryCode.value = '+880';
//                 Get.back();
//               },
//             ),
//             ListTile(
//               leading: const Text('🇮🇳', style: TextStyle(fontSize: 24)),
//               title: const Text('India (+91)', style: TextStyle(color: Colors.white)),
//               onTap: () {
//                 countryCode.value = '+91';
//                 Get.back();
//               },
//             ),
//             ListTile(
//               leading: const Text('🇵🇰', style: TextStyle(fontSize: 24)),
//               title: const Text('Pakistan (+92)', style: TextStyle(color: Colors.white)),
//               onTap: () {
//                 countryCode.value = '+92';
//                 Get.back();
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Future<void> sendOtp() async {
//     if (phoneController.text.isEmpty) {
//       Get.snackbar(
//         'Error',
//         'Please enter your phone number',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//       return;
//     }
//
//     isLoading.value = true;
//
//     final fullPhone = '${countryCode.value}${phoneController.text.trim()}';
//     final success = await _authService.requestOtp(fullPhone);
//
//     isLoading.value = false;
//
//     if (success) {
//       isOtpSent.value = true;
//       startResendTimer();
//       pinController.clear();
//       Get.snackbar(
//         'OTP Sent',
//         'Verification code sent to $fullPhone',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     }
//   }
//
//   void startResendTimer() {
//     resendTimer.value = 60;
//     _timer?.cancel();
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (resendTimer.value > 0) {
//         resendTimer.value--;
//       } else {
//         timer.cancel();
//       }
//     });
//   }
//
//   void resendOtp() {
//     sendOtp();
//   }
//
//   Future<void> verifyOtp() async {
//     String otp = pinController.text;
//     if (otp.length != 6) {
//       Get.snackbar(
//         'Error',
//         'Please enter the complete 6-digit code',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//       return;
//     }
//
//     isLoading.value = true;
//
//     final fullPhone = '${countryCode.value}${phoneController.text.trim()}';
//     final success = await _authService.verifyOtp(phone: fullPhone, code: otp, );
//
//     isLoading.value = false;
//
//     if (success) {
//       Get.offAllNamed(AppRoutes.HOME);
//       Get.snackbar('Success', 'Phone number verified!');
//     }
//   }
//
//   @override
//   void onClose() {
//     phoneController.dispose();
//     pinController.dispose();
//     _timer?.cancel();
//     super.onClose();
//   }
// }
