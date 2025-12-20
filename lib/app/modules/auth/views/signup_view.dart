import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:titoo_live/app/modules/auth/controllers/auth_controller.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../../../../widgets/custom_text_field.dart';

class SignupView extends GetView<AuthController> {
  SignupView({super.key});

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  final RxString _emailError = ''.obs;
  final RxString _passwordError = ''.obs;
  final RxString _confirmPasswordError = ''.obs;
  final RxString _nameError = ''.obs;
  final RxString _phoneError = ''.obs;
  final RxString _selectedGender = 'Male'.obs;
  final RxString _selectedCountryCode = '+880'.obs;
  final RxString _selectedCountry = 'BD'.obs;
  final RxBool _obscurePassword = true.obs;
  final RxBool _obscureConfirmPassword = true.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('Sign Up', style: TextStyle(color: Colors.white)),
      ),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),

          // Content
          SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.h),

                    // Header
                    Text(
                      'Create Account',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Fill in the details to get started',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14.sp,
                      ),
                    ),
                    SizedBox(height: 30.h),

                    // Email Field
                    Obx(() => CustomTextField(
                      controller: _emailController,
                      hintText: 'Email Address',
                      keyboardType: TextInputType.emailAddress,
                      errorText: _emailError.value.isEmpty ? null : _emailError.value,
                      onChanged: (_) => _emailError.value = '',
                    )),
                    SizedBox(height: 16.h),

                    // Password Field
                    Obx(() => CustomTextField(
                      controller: _passwordController,
                      hintText: 'Password',
                      obscureText: _obscurePassword.value,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.white70,
                        ),
                        onPressed: () => _obscurePassword.toggle(),
                      ),
                      errorText: _passwordError.value.isEmpty ? null : _passwordError.value,
                      onChanged: (_) => _passwordError.value = '',
                    )),
                    SizedBox(height: 16.h),

                    // Confirm Password Field
                    Obx(() => CustomTextField(
                      controller: _confirmPasswordController,
                      hintText: 'Confirm Password',
                      obscureText: _obscureConfirmPassword.value,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: Colors.white70,
                        ),
                        onPressed: () => _obscureConfirmPassword.toggle(),
                      ),
                      errorText: _confirmPasswordError.value.isEmpty
                          ? null
                          : _confirmPasswordError.value,
                      onChanged: (_) => _confirmPasswordError.value = '',
                    )),
                    SizedBox(height: 16.h),

                    // Nickname Field
                    Obx(() => CustomTextField(
                      controller: _nameController,
                      hintText: 'Nickname',
                      errorText: _nameError.value.isEmpty ? null : _nameError.value,
                      onChanged: (_) => _nameError.value = '',
                    )),
                    SizedBox(height: 16.h),

                    // Phone Number with Country Picker
                    Obx(() => CustomTextField(
                      controller: _phoneController,
                      hintText: 'Phone Number (e.g., 18...)',
                      keyboardType: TextInputType.phone,
                      prefixIcon: CountryCodePicker(
                        onChanged: (countryCode) {
                          _selectedCountryCode.value = countryCode.dialCode ?? '+880';
                          _selectedCountry.value = countryCode.code ?? 'BD';
                        },
                        initialSelection: 'BD',
                        favorite: const ['+880', 'BD'],
                        showCountryOnly: false,
                        showOnlyCountryWhenClosed: false,
                        alignLeft: false,
                        textStyle: TextStyle(color: Colors.white, fontSize: 16.sp),
                        dialogTextStyle: TextStyle(color: Colors.black, fontSize: 16.sp),
                        flagWidth: 24.w,
                        padding: EdgeInsets.zero,
                      ),
                      errorText: _phoneError.value.isEmpty ? null : _phoneError.value,
                      onChanged: (_) => _phoneError.value = '',
                    )),
                    SizedBox(height: 16.h),

                    // Gender Selector
                    _buildGenderSelector(),
                    SizedBox(height: 10.h),

                    // Password Requirements
                    _buildPasswordRequirements(),
                    SizedBox(height: 30.h),

                    // Terms and Conditions
                    _buildTermsAndConditions(),
                    SizedBox(height: 20.h),

                    // Sign Up Button
                    Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value ? null : _handleSignup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.primary.withOpacity(0.5),
                        minimumSize: Size(double.infinity, 52.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: controller.isLoading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                        'Sign Up',
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    )),
                    SizedBox(height: 20.h),

                    // Already have account
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14.sp,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Get.back(),
                            child: Text(
                              'Login',
                              style: TextStyle(
                                color: AppColors.accent,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 30.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Container(
      height: 56.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Gender',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 16.sp,
            ),
          ),
          Obx(() => Row(
            children: [
              _buildGenderOption(
                'Male',
                _selectedGender.value == 'Male',
                    () => _selectedGender.value = 'Male',
              ),
              SizedBox(width: 24.w),
              _buildGenderOption(
                'Female',
                _selectedGender.value == 'Female',
                    () => _selectedGender.value = 'Female',
              ),
            ],
          )),
        ],
      ),
    );
  }

  Widget _buildGenderOption(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? AppColors.accent : Colors.white54,
                width: 2,
              ),
            ),
            child: isSelected
                ? Center(
              child: Container(
                width: 10.w,
                height: 10.w,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent,
                ),
              ),
            )
                : null,
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white54,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordRequirements() {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password must contain:',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 6.h),
          _buildRequirement('At least 6 characters'),
          _buildRequirement('Mix of letters and numbers'),
        ],
      ),
    );
  }

  Widget _buildRequirement(String text) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.white54, size: 14.sp),
          SizedBox(width: 6.w),
          Text(
            text,
            style: TextStyle(color: Colors.white54, fontSize: 11.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsAndConditions() {
    return Row(
      children: [
        Icon(Icons.info_outline, color: Colors.white70, size: 16.sp),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            'By signing up, you confirm you\'re over 18 and agree to our Terms and Conditions',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11.sp,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleSignup() async {
    // Clear previous errors
    _emailError.value = '';
    _passwordError.value = '';
    _confirmPasswordError.value = '';
    _nameError.value = '';
    _phoneError.value = '';

    // Validate fields
    bool isValid = true;

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();

    if (email.isEmpty) {
      _emailError.value = 'Email is required';
      isValid = false;
    } else if (!GetUtils.isEmail(email)) {
      _emailError.value = 'Please enter a valid email';
      isValid = false;
    }

    if (password.isEmpty) {
      _passwordError.value = 'Password is required';
      isValid = false;
    } else if (password.length < 6) {
      _passwordError.value = 'Password must be at least 6 characters';
      isValid = false;
    }

    if (confirmPassword.isEmpty) {
      _confirmPasswordError.value = 'Please confirm your password';
      isValid = false;
    } else if (password != confirmPassword) {
      _confirmPasswordError.value = 'Passwords do not match';
      isValid = false;
    }

    if (name.isEmpty) {
      _nameError.value = 'Nickname is required';
      isValid = false;
    } else if (name.length < 3) {
      _nameError.value = 'Nickname must be at least 3 characters';
      isValid = false;
    }

    if (phone.isEmpty) {
      _phoneError.value = 'Phone number is required';
      isValid = false;
    } else if (phone.length < 8) {
      _phoneError.value = 'Please enter a valid phone number';
      isValid = false;
    }

    if (!isValid) return;

    // Combine country code with phone number
    final fullPhone = _selectedCountryCode.value + phone;

    // Call register method from AuthController
    final success = await controller.register(
      email: email,
      password: password,
      name: name,
      phone: fullPhone,
      county: _selectedCountry.value,
      gender: _selectedGender.value.toLowerCase(),
    );

    if (success) {
      // Clear form
      _emailController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();
      _nameController.clear();
      _phoneController.clear();
      // Navigation is handled in the AuthController
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
  }
}