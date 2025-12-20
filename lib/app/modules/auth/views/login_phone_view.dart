import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:titoo_live/app/modules/auth/controllers/auth_controller.dart';
import 'package:titoo_live/core/theme/app_colors.dart';

class LoginPhoneView extends GetView<AuthController> {
  LoginPhoneView({super.key});

  final _phoneController = TextEditingController();
  final _pinController = TextEditingController();

  final RxBool _isOtpSent = false.obs;
  final RxInt _resendTimer = 0.obs;
  final RxString _countryCode = '+880'.obs;
  final RxString _phoneError = ''.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            controller.resetOtpStatus();
            Get.back();
          },
        ),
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
            child: Column(
              children: [
                Expanded(
                  child: Obx(() {
                    if (_isOtpSent.value) {
                      return _buildOtpView();
                    } else {
                      return _buildPhoneInputView();
                    }
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════ PHONE INPUT VIEW ════════════════════════════════

  Widget _buildPhoneInputView() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),

          // Title
          Text(
            'Enter your mobile number',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textWhite,
              letterSpacing: -0.5,
            ),
          ),

          SizedBox(height: 8.h),

          // Subtitle
          Text(
            'We will send an OTP verification to your number.',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textGray,
              height: 1.4,
            ),
          ),

          SizedBox(height: 40.h),

          // Phone Input Field
          _buildPhoneInputField(),

          // Error Message
          Obx(() => _phoneError.value.isNotEmpty
              ? Padding(
            padding: EdgeInsets.only(top: 8.h, left: 4.w),
            child: Text(
              _phoneError.value,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.red.shade300,
              ),
            ),
          )
              : const SizedBox.shrink()),

          SizedBox(height: 40.h),

          // Send Code Button
          Obx(() => ElevatedButton(
            onPressed: controller.otpStatus.value == OtpStatus.sending
                ? null
                : _handleSendOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
              minimumSize: Size(double.infinity, 52.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: controller.otpStatus.value == OtpStatus.sending
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
              'Send Code',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          )),

          SizedBox(height: 30.h),
        ],
      ),
    );
  }

  Widget _buildPhoneInputField() {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Country Code Picker
          InkWell(
            onTap: _showCountryPicker,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12.r),
              bottomLeft: Radius.circular(12.r),
            ),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  Obx(() => Text(
                    _countryCode.value,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: AppColors.textWhite,
                      fontWeight: FontWeight.w500,
                    ),
                  )),
                  Icon(
                    Icons.arrow_drop_down,
                    color: AppColors.textGray,
                    size: 24.sp,
                  ),
                ],
              ),
            ),
          ),

          // Divider
          Container(
            width: 1,
            height: 30.h,
            color: Colors.white.withValues(alpha: 0.2),
          ),

          // Phone Number Input
          Expanded(
            child: TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textWhite,
              ),
              decoration: InputDecoration(
                hintText: 'Phone number',
                hintStyle: TextStyle(
                  fontSize: 16.sp,
                  color: AppColors.textGray.withValues(alpha: 0.5),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(15),
              ],
              onChanged: (_) => _phoneError.value = '',
            ),
          ),
        ],
      ),
    );
  }



  // ═══════════════════════ OTP VIEW ════════════════════════════════════════

  Widget _buildOtpView() {
    final defaultPinTheme = PinTheme(
      width: 48.w,
      height: 56.h,
      textStyle: TextStyle(
        fontSize: 24.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.textWhite,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(
        color: AppColors.accent,
        width: 2,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.accent.withValues(alpha: 0.2),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration?.copyWith(
        color: AppColors.accent.withValues(alpha: 0.1),
        border: Border.all(
          color: AppColors.accent,
          width: 1,
        ),
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),

          // Header Icon
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(
              Icons.verified_user_rounded,
              color: AppColors.accent,
              size: 32.sp,
            ),
          ),

          SizedBox(height: 24.h),

          // Title
          Text(
            'Confirm your number',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textWhite,
              letterSpacing: -0.5,
            ),
          ),

          SizedBox(height: 8.h),

          // Subtitle
          Text(
            'Enter the 6-digit code we sent to ${_countryCode.value} ${_phoneController.text}',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textGray,
              height: 1.4,
            ),
          ),

          SizedBox(height: 40.h),

          // PIN Input
          Center(
            child: Pinput(
              length: 6,
              controller: _pinController,
              defaultPinTheme: defaultPinTheme,
              focusedPinTheme: focusedPinTheme,
              submittedPinTheme: submittedPinTheme,
              errorPinTheme: defaultPinTheme.copyDecorationWith(
                border: Border.all(color: Colors.red, width: 1),
              ),
              showCursor: true,
              onCompleted: (pin) => _handleVerifyOtp(),
              validator: (value) {
                if (value == null || value.length != 6) {
                  return 'Please enter complete OTP';
                }
                return null;
              },
            ),
          ),

          SizedBox(height: 30.h),

          // Resend Timer
          Center(
            child: Obx(() {
              if (_resendTimer.value > 0) {
                return Text(
                  'Resend code in ${_resendTimer.value}s',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textGray,
                  ),
                );
              } else {
                return TextButton(
                  onPressed: _handleResendOtp,
                  child: Text(
                    'Resend Code',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }
            }),
          ),

          SizedBox(height: 20.h),

          // Change Number Button
          Center(
            child: TextButton.icon(
              onPressed: _handleChangeNumber,
              icon: Icon(
                Icons.edit_outlined,
                color: AppColors.textGray,
                size: 18.sp,
              ),
              label: Text(
                'Change Phone Number',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textGray,
                ),
              ),
            ),
          ),

          SizedBox(height: 30.h),

          // Verify Button
          Obx(() => ElevatedButton(
            onPressed: controller.otpStatus.value == OtpStatus.verifying
                ? null
                : _handleVerifyOtp,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
              minimumSize: Size(double.infinity, 52.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: controller.otpStatus.value == OtpStatus.verifying
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
              'Confirm & Continue',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          )),
        ],
      ),
    );
  }

  // ═══════════════════════ HELPER METHODS ══════════════════════════════════

  void _showCountryPicker() {
    Get.dialog(
      Dialog(
        backgroundColor: AppColors.primaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                child: Text(
                  'Select Country Code',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textWhite,
                  ),
                ),
              ),
              Divider(color: Colors.white.withValues(alpha: 0.2)),
              CountryCodePicker(
                onChanged: (countryCode) {
                  _countryCode.value = countryCode.dialCode ?? '+880';
                  Get.back();
                },
                initialSelection: 'BD',
                favorite: const ['+880', 'BD', '+1', 'US', '+91', 'IN'],
                showCountryOnly: false,
                showOnlyCountryWhenClosed: false,
                alignLeft: false,
                textStyle: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 16.sp,
                ),
                dialogTextStyle: TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 16.sp,
                ),
                dialogBackgroundColor: AppColors.primaryDark,
                barrierColor: Colors.black54,
                backgroundColor: AppColors.primaryDark,
                searchDecoration: InputDecoration(
                  hintText: 'Search country',
                  hintStyle: const TextStyle(color: AppColors.textGray),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.05),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSendOtp() async {
    _phoneError.value = '';

    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      _phoneError.value = 'Please enter your phone number';
      return;
    }

    if (phone.length < 8) {
      _phoneError.value = 'Please enter a valid phone number';
      return;
    }

    final fullPhone = _countryCode.value + phone;

    final success = await controller.requestOtp(fullPhone);

    if (success) {
      _isOtpSent.value = true;
      _startResendTimer();
    }
  }

  Future<void> _handleVerifyOtp() async {
    final otp = _pinController.text;

    if (otp.length != 6) {
      Get.snackbar(
        'Error',
        'Please enter complete OTP',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return;
    }

    final fullPhone = _countryCode.value + _phoneController.text.trim();

    final success = await controller.verifyOtp(
      phone: fullPhone,
      code: otp,
    );

    if (success) {
      _phoneController.clear();
      _pinController.clear();
      // Navigation handled in controller
    }
  }

  Future<void> _handleResendOtp() async {
    final fullPhone = _countryCode.value + _phoneController.text.trim();
    final success = await controller.requestOtp(fullPhone);

    if (success) {
      _pinController.clear();
      _resendTimer.value = 60;
      _startResendTimer();
    }
  }

  void _handleChangeNumber() {
    _isOtpSent.value = false;
    _pinController.clear();
    controller.resetOtpStatus();
  }

  void _startResendTimer() {
    _resendTimer.value = 60;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (_resendTimer.value > 0) {
        _resendTimer.value--;
        return true;
      }
      return false;
    });
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _pinController.dispose();
  }
}