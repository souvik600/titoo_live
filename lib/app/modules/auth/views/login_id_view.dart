import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/modules/auth/controllers/auth_controller.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import 'package:titoo_live/widgets/custom_button.dart';
import 'package:titoo_live/widgets/custom_text_field.dart';

class LoginIdView extends GetView<AuthController> {
  LoginIdView({super.key});

  final _formKey = GlobalKey<FormState>();
  final _userIdController = TextEditingController();
  final _passwordController = TextEditingController();

  final RxString _userIdError = ''.obs;
  final RxString _passwordError = ''.obs;
  final RxBool _isPasswordHidden = true.obs;
  final RxBool _rememberMe = false.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      resizeToAvoidBottomInset: true,
      appBar: _buildAppBar(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            // Background gradient
            Container(
              decoration: const BoxDecoration(
                gradient: AppColors.backgroundGradient,
              ),
            ),

            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20.h),

                      // Header Section
                      _buildHeader(),

                      SizedBox(height: 40.h),

                      // User ID Field
                      _buildUserIdField(),

                      SizedBox(height: 16.h),

                      // Password Field
                      _buildPasswordField(),

                      SizedBox(height: 12.h),

                      // Forgot Password Link
                      _buildForgotPasswordLink(),

                      SizedBox(height: 20.h),

                      // Remember Me Checkbox
                      _buildRememberMeCheckbox(),

                      SizedBox(height: 40.h),

                      // Sign-in Button
                      _buildSignInButton(),

                      SizedBox(height: 24.h),


                      // Sign Up Link
                      _buildSignUpLink(),

                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════ APP BAR ═════════════════════════════════════════

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      leading: IconButton(
        icon: Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 18.sp,
          ),
        ),
        onPressed: () {
          _clearErrors();
          Get.back();
        },
      ),
    );
  }

  // ═══════════════════════ HEADER ══════════════════════════════════════════

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Title
        Text(
          'Login with User ID',
          style: TextStyle(
            fontSize: 28.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textWhite,
            letterSpacing: -0.5,
          ),
        ),

        SizedBox(height: 8.h),

        // Subtitle
        Text(
          'Enter your unique user ID to access your account',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.textGray,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════ USER ID FIELD ═══════════════════════════════════

  Widget _buildUserIdField() {
    return Obx(() => CustomTextField(
      controller: _userIdController,
      hintText: 'Enter your user ID',
      keyboardType: TextInputType.text,
      textCapitalization: TextCapitalization.none,
      errorText: _userIdError.value.isEmpty ? null : _userIdError.value,
      prefixIcon: Icon(
        Icons.badge_outlined,
        color: _userIdError.value.isEmpty ? AppColors.textGray : Colors.red,
        size: 20.sp,
      ),
      onChanged: (_) => _userIdError.value = '',
      inputFormatters: [
        FilteringTextInputFormatter.deny(RegExp(r'\s')), // No spaces
        LengthLimitingTextInputFormatter(30),
      ],
    ));
  }

  // ═══════════════════════ PASSWORD FIELD ══════════════════════════════════

  Widget _buildPasswordField() {
    return Obx(() => CustomTextField(
      controller: _passwordController,
      hintText: 'Enter password',
      obscureText: _isPasswordHidden.value,
      errorText: _passwordError.value.isEmpty ? null : _passwordError.value,
      prefixIcon: Icon(
        Icons.lock_outline_rounded,
        color: _passwordError.value.isEmpty ? AppColors.textGray : Colors.red,
        size: 20.sp,
      ),
      suffixIcon: IconButton(
        icon: Icon(
          _isPasswordHidden.value
              ? Icons.visibility_outlined
              : Icons.visibility_off_outlined,
          color: AppColors.textGray,
          size: 20.sp,
        ),
        onPressed: () => _isPasswordHidden.toggle(),
        splashRadius: 20.r,
      ),
      onChanged: (_) => _passwordError.value = '',
    ));
  }

  // ═══════════════════════ FORGOT PASSWORD ═════════════════════════════════

  Widget _buildForgotPasswordLink() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: _goToForgotPassword,
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          'Forgot password?',
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.accent,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // ═══════════════════════ REMEMBER ME ═════════════════════════════════════

  Widget _buildRememberMeCheckbox() {
    return Obx(() => InkWell(
      onTap: () => _rememberMe.toggle(),
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22.w,
              height: 22.h,
              decoration: BoxDecoration(
                color: _rememberMe.value ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(6.r),
                border: Border.all(
                  color: _rememberMe.value ? AppColors.accent : AppColors.textGray,
                  width: 1.5,
                ),
              ),
              child: _rememberMe.value
                  ? Icon(
                Icons.check,
                color: Colors.white,
                size: 14.sp,
              )
                  : null,
            ),
            SizedBox(width: 10.w),
            Text(
              'Remember me',
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textGray,
              ),
            ),
          ],
        ),
      ),
    ));
  }

  // ═══════════════════════ SIGN IN BUTTON ══════════════════════════════════

  Widget _buildSignInButton() {
    return Obx(() => CustomButton(
      text: 'Sign In',
      isLoading: controller.isLoading.value,
      onPressed: controller.isLoading.value ? null : _handleLogin,
    ));
  }



  Future<void> _handleLogin() async {
    FocusScope.of(Get.context!).unfocus();

    // Clear previous errors
    _userIdError.value = '';
    _passwordError.value = '';

    final userId = _userIdController.text.trim();
    final password = _passwordController.text;

    // Validate inputs
    bool isValid = true;

    if (userId.isEmpty) {
      _userIdError.value = 'User ID is required';
      isValid = false;
    } else if (userId.length < 3) {
      _userIdError.value = 'User ID must be at least 3 characters';
      isValid = false;
    }

    if (password.isEmpty) {
      _passwordError.value = 'Password is required';
      isValid = false;
    } else if (password.length < 6) {
      _passwordError.value = 'Password must be at least 6 characters';
      isValid = false;
    }

    if (!isValid) return;

    // Call login method from AuthController
    // Note: If your API expects userId instead of email, you may need to modify
    // the AuthController.login method or create a loginWithUserId method
    final success = await controller.login(
      email: userId, // Using userId as email parameter
      password: password,
      rememberMe: _rememberMe.value,
    );

    if (success) {
      _userIdController.clear();
      _passwordController.clear();
      // Navigation is handled in the AuthController
    }
  }


  Widget _buildSignUpLink() {
    return Center(
      child: Obx(() => TextButton(
        onPressed: controller.isLoading.value ? null : () => Get.toNamed('/signup'),
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        ),
        child: RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textGray,
            ),
            children: [
              const TextSpan(text: "Don't have an account? "),
              const TextSpan(
                text: 'Sign up',
                style: TextStyle(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
      )),
    );
  }

  // ═══════════════════════ HELPER METHODS ══════════════════════════════════

  void _goToForgotPassword() {
    // TODO: Navigate to forgot password screen
    Get.snackbar(
      'Info',
      'Forgot password feature coming soon',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.shade100,
      colorText: Colors.blue.shade900,
    );
  }

  void _clearErrors() {
    _userIdError.value = '';
    _passwordError.value = '';
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _passwordController.dispose();
  }
}