// import 'dart:async';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
// import 'package:get/get.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import '../../../services/auth_service.dart';
// import '../../../services/storage_service.dart';
// import '../../../routes/app_routes.dart';
//
// class LoginController extends GetxController {
//   static LoginController get to => Get.find<LoginController>();
//
//   final AuthService _authService = AuthService.to;
//   final StorageService _storageService = StorageService.to;
//
//   // ═══════════════════════ SOCIAL LOGIN INSTANCES ══════════════════════════
//
//   final GoogleSignIn _googleSignIn = GoogleSignIn(
//     scopes: [
//       'email',
//       'profile',
//     ],
//     // Add your web client ID for Android
//     // serverClientId: 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com',
//   );
//
//   // ═══════════════════════ TEXT CONTROLLERS ════════════════════════════════
//
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   final phoneController = TextEditingController();
//   final userIdController = TextEditingController();
//   final otpController = TextEditingController();
//
//   // ═══════════════════════ FORM KEYS ═══════════════════════════════════════
//
//   final emailFormKey = GlobalKey<FormState>();
//   final phoneFormKey = GlobalKey<FormState>();
//   final userIdFormKey = GlobalKey<FormState>();
//
//   // ═══════════════════════ OBSERVABLES ═════════════════════════════════════
//
//   final RxBool isLoading = false.obs;
//   final RxBool isGoogleLoading = false.obs;
//   final RxBool isFacebookLoading = false.obs;
//   final RxBool isAppleLoading = false.obs;
//   final RxBool isPasswordHidden = true.obs;
//   final RxBool rememberMe = false.obs;
//
//   // Login mode tracking
//   final RxInt currentLoginMode = 0.obs; // 0: email, 1: phone, 2: userId
//
//   // Error messages
//   final RxString emailError = ''.obs;
//   final RxString passwordError = ''.obs;
//   final RxString phoneError = ''.obs;
//   final RxString userIdError = ''.obs;
//   final RxString otpError = ''.obs;
//   final RxString generalError = ''.obs;
//
//   // OTP related
//   final RxBool isOtpSent = false.obs;
//   final RxInt otpCountdown = 0.obs;
//   final RxBool canResendOtp = true.obs;
//   final RxBool isRequestingOtp = false.obs;
//
//   // Timer reference for proper cleanup
//   Timer? _otpTimer;
//
//   // ═══════════════════════ GETTERS ═════════════════════════════════════════
//
//   bool get hasEmailError => emailError.value.isNotEmpty;
//   bool get hasPasswordError => passwordError.value.isNotEmpty;
//   bool get hasPhoneError => phoneError.value.isNotEmpty;
//   bool get hasUserIdError => userIdError.value.isNotEmpty;
//   bool get hasOtpError => otpError.value.isNotEmpty;
//   bool get isAnySocialLoading =>
//       isGoogleLoading.value || isFacebookLoading.value || isAppleLoading.value;
//
//   String get otpCountdownText {
//     if (otpCountdown.value <= 0) return '';
//     return 'Resend in ${otpCountdown.value}s';
//   }
//
//   // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════
//
//   @override
//   void onInit() {
//     super.onInit();
//     _loadRememberedCredentials();
//     _setupListeners();
//   }
//
//   @override
//   void onClose() {
//     _otpTimer?.cancel();
//     emailController.dispose();
//     passwordController.dispose();
//     phoneController.dispose();
//     userIdController.dispose();
//     otpController.dispose();
//     super.onClose();
//   }
//
//   void _setupListeners() {
//     emailController.addListener(() => emailError.value = '');
//     passwordController.addListener(() => passwordError.value = '');
//     phoneController.addListener(() {
//       phoneError.value = '';
//       if (isOtpSent.value) {
//         resetOtpState();
//       }
//     });
//     userIdController.addListener(() => userIdError.value = '');
//     otpController.addListener(() => otpError.value = '');
//   }
//
//   // ═══════════════════════ VALIDATION ══════════════════════════════════════
//
//   bool validateEmail() {
//     emailError.value = '';
//     final email = emailController.text.trim();
//
//     if (email.isEmpty) {
//       emailError.value = 'Email is required';
//       return false;
//     }
//
//     if (!GetUtils.isEmail(email)) {
//       emailError.value = 'Please enter a valid email';
//       return false;
//     }
//
//     return true;
//   }
//
//   bool validatePassword({int minLength = 6}) {
//     passwordError.value = '';
//     final password = passwordController.text;
//
//     if (password.isEmpty) {
//       passwordError.value = 'Password is required';
//       return false;
//     }
//
//     if (password.length < minLength) {
//       passwordError.value = 'Password must be at least $minLength characters';
//       return false;
//     }
//
//     return true;
//   }
//
//   bool validatePhone() {
//     phoneError.value = '';
//     final phone = phoneController.text.trim();
//
//     if (phone.isEmpty) {
//       phoneError.value = 'Phone number is required';
//       return false;
//     }
//
//     final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
//
//     if (digitsOnly.length < 10 || digitsOnly.length > 15) {
//       phoneError.value = 'Please enter a valid phone number';
//       return false;
//     }
//
//     return true;
//   }
//
//   bool validateUserId() {
//     userIdError.value = '';
//     final userId = userIdController.text.trim();
//
//     if (userId.isEmpty) {
//       userIdError.value = 'User ID is required';
//       return false;
//     }
//
//     if (userId.length < 3) {
//       userIdError.value = 'User ID must be at least 3 characters';
//       return false;
//     }
//
//     return true;
//   }
//
//   bool validateOtp() {
//     otpError.value = '';
//     final otp = otpController.text.trim();
//
//     if (otp.isEmpty) {
//       otpError.value = 'OTP is required';
//       return false;
//     }
//
//     if (otp.length != 6) {
//       otpError.value = 'OTP must be 6 digits';
//       return false;
//     }
//
//     if (!RegExp(r'^\d{6}$').hasMatch(otp)) {
//       otpError.value = 'OTP must contain only numbers';
//       return false;
//     }
//
//     return true;
//   }
//
//   // ═══════════════════════ EMAIL LOGIN ═════════════════════════════════════
//
//   Future<void> loginWithEmail() async {
//     clearErrors();
//
//     final isEmailValid = validateEmail();
//     final isPasswordValid = validatePassword();
//
//     if (!isEmailValid || !isPasswordValid) {
//       return;
//     }
//
//     isLoading.value = true;
//
//     try {
//       final success = await _authService.login(
//         email: emailController.text.trim(),
//         password: passwordController.text,
//       );
//
//       if (success) {
//         _handleRememberMe(emailController.text.trim());
//         _onLoginSuccess();
//       }
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   // ═══════════════════════ USER ID LOGIN ═══════════════════════════════════
//
//   Future<void> loginWithUserId() async {
//     clearErrors();
//
//     final isUserIdValid = validateUserId();
//     final isPasswordValid = validatePassword();
//
//     if (!isUserIdValid || !isPasswordValid) {
//       return;
//     }
//
//     isLoading.value = true;
//
//     try {
//       final success = await _authService.login(
//         email: userIdController.text.trim(),
//         password: passwordController.text,
//       );
//
//       if (success) {
//         _handleRememberMe(userIdController.text.trim(), isUserId: true);
//         _onLoginSuccess();
//       }
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   // ═══════════════════════ PHONE/OTP LOGIN ═════════════════════════════════
//
//   Future<void> requestOtp() async {
//     phoneError.value = '';
//
//     if (!validatePhone()) {
//       return;
//     }
//
//     isRequestingOtp.value = true;
//
//     try {
//       final success = await _authService.requestOtp(
//         phoneController.text.trim(),
//       );
//
//       if (success) {
//         isOtpSent.value = true;
//         _startOtpCountdown();
//         _showSuccess('OTP sent to your phone');
//       }
//     } finally {
//       isRequestingOtp.value = false;
//     }
//   }
//
//   Future<void> verifyOtpAndLogin() async {
//     otpError.value = '';
//
//     if (!validateOtp()) {
//       return;
//     }
//
//     isLoading.value = true;
//
//     try {
//       final success = await _authService.verifyOtp(
//         phone: phoneController.text.trim(),
//         code: otpController.text.trim(),
//       );
//
//       if (success) {
//         _onLoginSuccess();
//       }
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   Future<void> resendOtp() async {
//     if (!canResendOtp.value) return;
//     await requestOtp();
//   }
//
//   void _startOtpCountdown() {
//     _otpTimer?.cancel();
//     otpCountdown.value = 60;
//     canResendOtp.value = false;
//
//     _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       otpCountdown.value--;
//
//       if (otpCountdown.value <= 0) {
//         timer.cancel();
//         canResendOtp.value = true;
//       }
//     });
//   }
//
//   // ═══════════════════════ GOOGLE LOGIN ════════════════════════════════════
//
//   Future<void> loginWithGoogle() async {
//     if (isAnySocialLoading || isLoading.value) return;
//
//     isGoogleLoading.value = true;
//
//     try {
//       // Sign out first to ensure account picker shows
//       await _googleSignIn.signOut();
//
//       // Start Google Sign-In flow
//       final GoogleSignInAccount? googleAccount = await _googleSignIn.signIn();
//
//       if (googleAccount == null) {
//         // User cancelled the sign-in
//         debugPrint('Google Sign-In: User cancelled');
//         return;
//       }
//
//       // Get authentication details
//       final GoogleSignInAuthentication googleAuth =
//       await googleAccount.authentication;
//
//       final String? idToken = googleAuth.idToken;
//       final String? accessToken = googleAuth.accessToken;
//
//       if (idToken == null && accessToken == null) {
//         _showError('Failed to get Google authentication token');
//         return;
//       }
//
//       debugPrint('Google Sign-In successful');
//       debugPrint('Email: ${googleAccount.email}');
//       debugPrint('Display Name: ${googleAccount.displayName}');
//
//       // Send token to your backend
//       final success = await _authService.socialLogin(
//         'google',
//         idToken ?? accessToken!,
//       );
//
//       if (success) {
//         _onLoginSuccess();
//       } else {
//         _showError('Failed to authenticate with server');
//       }
//     } on Exception catch (e) {
//       _handleGoogleSignInError(e);
//     } finally {
//       isGoogleLoading.value = false;
//     }
//   }
//
//   void _handleGoogleSignInError(Exception error) {
//     String message = 'Google sign-in failed';
//
//     if (error.toString().contains('network_error')) {
//       message = 'Network error. Please check your internet connection.';
//     } else if (error.toString().contains('sign_in_canceled')) {
//       message = 'Sign-in was cancelled';
//     } else if (error.toString().contains('sign_in_failed')) {
//       message = 'Sign-in failed. Please try again.';
//     } else if (error.toString().contains('ApiException: 10')) {
//       message = 'Google Play Services error. Please update Google Play Services.';
//     } else if (error.toString().contains('ApiException: 12500')) {
//       message = 'Google Sign-In configuration error. Please contact support.';
//     } else {
//       message = 'Google sign-in failed: ${error.toString()}';
//     }
//
//     debugPrint('Google Sign-In Error: $error');
//     _showError(message);
//   }
//
//   // ═══════════════════════ FACEBOOK LOGIN ══════════════════════════════════
//
//   Future<void> loginWithFacebook() async {
//     if (isAnySocialLoading || isLoading.value) return;
//
//     isFacebookLoading.value = true;
//
//     try {
//       // Log out first to ensure fresh login
//       await FacebookAuth.instance.logOut();
//
//       // Start Facebook login flow
//       final LoginResult result = await FacebookAuth.instance.login(
//         permissions: ['email', 'public_profile'],
//         loginBehavior: LoginBehavior.dialogOnly,
//       );
//
//       switch (result.status) {
//         case LoginStatus.success:
//           final AccessToken accessToken = result.accessToken!;
//
//           debugPrint('Facebook Login successful');
//           debugPrint('Token: ${accessToken.token}');
//
//           // Get user data from Facebook
//           final userData = await FacebookAuth.instance.getUserData(
//             fields: "name,email,picture.width(200)",
//           );
//
//           debugPrint('Facebook User Data: $userData');
//
//           // Send token to your backend
//           final success = await _authService.socialLogin(
//             'facebook',
//             accessToken.token,
//           );
//
//           if (success) {
//             _onLoginSuccess();
//           } else {
//             _showError('Failed to authenticate with server');
//           }
//           break;
//
//         case LoginStatus.cancelled:
//           debugPrint('Facebook Login: User cancelled');
//           // Don't show error for user cancellation
//           break;
//
//         case LoginStatus.failed:
//           debugPrint('Facebook Login failed: ${result.message}');
//           _showError('Facebook login failed: ${result.message}');
//           break;
//
//         case LoginStatus.operationInProgress:
//           debugPrint('Facebook Login: Operation in progress');
//           break;
//       }
//     } on Exception catch (e) {
//       _handleFacebookLoginError(e);
//     } finally {
//       isFacebookLoading.value = false;
//     }
//   }
//
//   void _handleFacebookLoginError(Exception error) {
//     String message = 'Facebook login failed';
//
//     if (error.toString().contains('CONNECTION_FAILURE')) {
//       message = 'Network error. Please check your internet connection.';
//     } else if (error.toString().contains('CANCELLED')) {
//       // User cancelled - don't show error
//       return;
//     } else {
//       message = 'Facebook login failed: ${error.toString()}';
//     }
//
//     debugPrint('Facebook Login Error: $error');
//     _showError(message);
//   }
//
//   // ═══════════════════════ APPLE LOGIN ═════════════════════════════════════
//
//   // Future<void> loginWithApple() async {
//   //   if (isAnySocialLoading || isLoading.value) return;
//   //
//   //   // Check if Apple Sign-In is available
//   //   if (!Platform.isIOS && !Platform.isMacOS) {
//   //     _showError('Apple Sign-In is only available on iOS and macOS');
//   //     return;
//   //   }
//   //
//   //   final isAvailable = await SignInWithApple.isAvailable();
//   //   if (!isAvailable) {
//   //     _showError('Apple Sign-In is not available on this device');
//   //     return;
//   //   }
//   //
//   //   isAppleLoading.value = true;
//   //
//   //   try {
//   //     final credential = await SignInWithApple.getAppleIDCredential(
//   //       scopes: [
//   //         AppleIDAuthorizationScopes.email,
//   //         AppleIDAuthorizationScopes.fullName,
//   //       ],
//   //       webAuthenticationOptions: WebAuthenticationOptions(
//   //         clientId: 'your.bundle.identifier', // Your Service ID
//   //         redirectUri: Uri.parse(
//   //           'https://your-backend.com/api/auth/apple/callback',
//   //         ),
//   //       ),
//   //     );
//   //
//   //     debugPrint('Apple Sign-In successful');
//   //     debugPrint('User ID: ${credential.userIdentifier}');
//   //     debugPrint('Email: ${credential.email}');
//   //     debugPrint('Given Name: ${credential.givenName}');
//   //     debugPrint('Family Name: ${credential.familyName}');
//   //
//   //     final String? identityToken = credential.identityToken;
//   //     final String? authorizationCode = credential.authorizationCode;
//   //
//   //     if (identityToken == null) {
//   //       _showError('Failed to get Apple authentication token');
//   //       return;
//   //     }
//   //
//   //     // Send token to your backend
//   //     final success = await _authService.socialLogin(
//   //       'apple',
//   //       identityToken,
//   //     );
//   //
//   //     if (success) {
//   //       _onLoginSuccess();
//   //     } else {
//   //       _showError('Failed to authenticate with server');
//   //     }
//   //   } on SignInWithAppleAuthorizationException catch (e) {
//   //     _handleAppleSignInError(e);
//   //   } on Exception catch (e) {
//   //     debugPrint('Apple Sign-In Error: $e');
//   //     _showError('Apple sign-in failed: ${e.toString()}');
//   //   } finally {
//   //     isAppleLoading.value = false;
//   //   }
//   // }
//
//   // void _handleAppleSignInError(SignInWithAppleAuthorizationException error) {
//   //   String message = 'Apple sign-in failed';
//   //
//   //   switch (error.code) {
//   //     case AuthorizationErrorCode.canceled:
//   //     // User cancelled - don't show error
//   //       debugPrint('Apple Sign-In: User cancelled');
//   //       return;
//   //     case AuthorizationErrorCode.failed:
//   //       message = 'Apple sign-in failed. Please try again.';
//   //       break;
//   //     case AuthorizationErrorCode.invalidResponse:
//   //       message = 'Invalid response from Apple. Please try again.';
//   //       break;
//   //     case AuthorizationErrorCode.notHandled:
//   //       message = 'Apple sign-in not handled. Please try again.';
//   //       break;
//   //     case AuthorizationErrorCode.unknown:
//   //       message = 'An unknown error occurred. Please try again.';
//   //       break;
//   //     case AuthorizationErrorCode.notInteractive:
//   //       message = 'Interactive sign-in required.';
//   //       break;
//   //   }
//   //
//   //   debugPrint('Apple Sign-In Error: ${error.code} - ${error.message}');
//   //   _showError(message);
//   // }
//
//   // ═══════════════════════ SOCIAL LOGOUT ═══════════════════════════════════
//
//   Future<void> signOutFromSocialProviders() async {
//     try {
//       // Sign out from Google
//       if (await _googleSignIn.isSignedIn()) {
//         await _googleSignIn.signOut();
//       }
//
//       // Sign out from Facebook
//       await FacebookAuth.instance.logOut();
//
//       debugPrint('Signed out from all social providers');
//     } catch (e) {
//       debugPrint('Error signing out from social providers: $e');
//     }
//   }
//
//   // ═══════════════════════ REMEMBER ME ═════════════════════════════════════
//
//   void _handleRememberMe(String identifier, {bool isUserId = false}) {
//     if (rememberMe.value) {
//       _storageService.saveRememberEmail(identifier);
//     } else {
//       _storageService.removeRememberEmail();
//     }
//   }
//
//   void _loadRememberedCredentials() {
//     try {
//       final savedEmail = _storageService.getRememberEmail();
//       if (savedEmail != null && savedEmail.isNotEmpty) {
//         emailController.text = savedEmail;
//         rememberMe.value = true;
//       }
//     } catch (e) {
//       debugPrint('Error loading remembered credentials: $e');
//     }
//   }
//
//   // ═══════════════════════ NAVIGATION ══════════════════════════════════════
//
//   void goToSignup() {
//     clearAllFields();
//     Get.toNamed(AppRoutes.SIGNUP);
//   }
//
//   void goToForgotPassword() {
//     Get.toNamed(AppRoutes.PHONE_VERIFICATION);
//   }
//
//   void goToPhoneLogin() {
//     clearErrors();
//     currentLoginMode.value = 1;
//     Get.toNamed(AppRoutes.PHONE_LOGIN);
//   }
//
//   void goToIdLogin() {
//     clearErrors();
//     currentLoginMode.value = 2;
//     Get.toNamed(AppRoutes.LOGIN_ID);
//   }
//
//   void goToEmailLogin() {
//     clearErrors();
//     currentLoginMode.value = 0;
//     Get.toNamed(AppRoutes.LOGIN);
//   }
//
//   void goBack() {
//     Get.back();
//   }
//
//   // ═══════════════════════ UTILITIES ═══════════════════════════════════════
//
//   void togglePasswordVisibility() {
//     isPasswordHidden.value = !isPasswordHidden.value;
//   }
//
//   void toggleRememberMe() {
//     rememberMe.value = !rememberMe.value;
//   }
//
//   void clearErrors() {
//     emailError.value = '';
//     passwordError.value = '';
//     phoneError.value = '';
//     userIdError.value = '';
//     otpError.value = '';
//     generalError.value = '';
//   }
//
//   void clearAllFields() {
//     emailController.clear();
//     passwordController.clear();
//     phoneController.clear();
//     userIdController.clear();
//     otpController.clear();
//     clearErrors();
//     resetOtpState();
//   }
//
//   void resetOtpState() {
//     _otpTimer?.cancel();
//     isOtpSent.value = false;
//     otpController.clear();
//     otpCountdown.value = 0;
//     canResendOtp.value = true;
//   }
//
//   void _onLoginSuccess() {
//     _showSuccess('Login successful!');
//     clearAllFields();
//     Get.offAllNamed(AppRoutes.HOME);
//   }
//
//   // ═══════════════════════ SNACKBARS ═══════════════════════════════════════
//
//   void _showSuccess(String message) {
//     Get.snackbar(
//       'Success',
//       message,
//       snackPosition: SnackPosition.BOTTOM,
//       backgroundColor: Colors.green.shade100,
//       colorText: Colors.green.shade900,
//       duration: const Duration(seconds: 2),
//       margin: const EdgeInsets.all(10),
//       borderRadius: 10,
//       icon: const Icon(Icons.check_circle, color: Colors.green),
//     );
//   }
//
//   void _showError(String message) {
//     Get.snackbar(
//       'Error',
//       message,
//       snackPosition: SnackPosition.BOTTOM,
//       backgroundColor: Colors.red.shade100,
//       colorText: Colors.red.shade900,
//       duration: const Duration(seconds: 3),
//       margin: const EdgeInsets.all(10),
//       borderRadius: 10,
//       icon: const Icon(Icons.error, color: Colors.red),
//     );
//   }
//
//   void _showComingSoon(String feature) {
//     Get.snackbar(
//       'Coming Soon',
//       '$feature login will be available soon',
//       snackPosition: SnackPosition.BOTTOM,
//       backgroundColor: Colors.orange.shade100,
//       colorText: Colors.orange.shade900,
//       duration: const Duration(seconds: 2),
//       margin: const EdgeInsets.all(10),
//       borderRadius: 10,
//       icon: const Icon(Icons.info, color: Colors.orange),
//     );
//   }
// }