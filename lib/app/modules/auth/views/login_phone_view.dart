import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:titoo_live/app/modules/auth/controllers/auth_controller.dart';
import 'package:titoo_live/app/modules/auth/controllers/phone_auth_controller.dart';
import 'package:titoo_live/core/theme/app_colors.dart';

class LoginPhoneView extends StatelessWidget {
  LoginPhoneView({super.key});

  final authController = Get.find<AuthController>();
  final phoneAuthController = Get.put(PhoneAuthController());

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
            phoneAuthController.resetState();
            authController.resetOtpStatus();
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
            child: Obx(() {
              if (phoneAuthController.isOtpSent.value) {
                return _buildOtpView();
              } else {
                return _buildPhoneInputView();
              }
            }),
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

          Text(
            'We will send an OTP verification to your number.',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textGray,
              height: 1.4,
            ),
          ),

          SizedBox(height: 40.h),

          _buildPhoneInputField(),

          Obx(() => phoneAuthController.phoneError.value.isNotEmpty
              ? Padding(
            padding: EdgeInsets.only(top: 8.h, left: 4.w),
            child: Text(
              phoneAuthController.phoneError.value,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.red.shade300,
              ),
            ),
          )
              : const SizedBox.shrink()),

          SizedBox(height: 40.h),

          Obx(() => ElevatedButton(
            onPressed: authController.otpStatus.value == OtpStatus.sending
                ? null
                : () => phoneAuthController.sendOtp(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor:
              AppColors.primary.withValues(alpha: 0.5),
              minimumSize: Size(double.infinity, 52.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: authController.otpStatus.value == OtpStatus.sending
                ? SizedBox(
              height: 24.h,
              width: 24.h,
              child: const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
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
                    phoneAuthController.countryCode.value,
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

          Container(
            width: 1,
            height: 30.h,
            color: Colors.white.withValues(alpha: 0.2),
          ),

          Expanded(
            child: TextField(
              controller: phoneAuthController.phoneController,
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
              onChanged: (_) => phoneAuthController.phoneError.value = '',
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
      border: Border.all(color: AppColors.accent, width: 2),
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
        border: Border.all(color: AppColors.accent, width: 1),
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),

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

          Obx(() => Text(
            'Enter the 6-digit code we sent to ${phoneAuthController.countryCode.value} ${phoneAuthController.phoneController.text}',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textGray,
              height: 1.4,
            ),
          )),

          SizedBox(height: 40.h),

          Center(
            child: Pinput(
              length: 6,
              controller: phoneAuthController.pinController,
              defaultPinTheme: defaultPinTheme,
              focusedPinTheme: focusedPinTheme,
              submittedPinTheme: submittedPinTheme,
              errorPinTheme: defaultPinTheme.copyDecorationWith(
                border: Border.all(color: Colors.red, width: 1),
              ),
              showCursor: true,
              onCompleted: (pin) => phoneAuthController.verifyOtp(),
              autofocus: true,
            ),
          ),

          SizedBox(height: 30.h),

          Center(
            child: Obx(() {
              if (phoneAuthController.resendTimer.value > 0) {
                return Text(
                  'Resend code in ${phoneAuthController.resendTimer.value}s',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textGray,
                  ),
                );
              } else {
                return TextButton(
                  onPressed: () => phoneAuthController.resendOtp(),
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

          Center(
            child: TextButton.icon(
              onPressed: () => phoneAuthController.changeNumber(),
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

          Obx(() => ElevatedButton(
            onPressed: authController.otpStatus.value == OtpStatus.verifying
                ? null
                : () => phoneAuthController.verifyOtp(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor:
              AppColors.primary.withValues(alpha: 0.5),
              minimumSize: Size(double.infinity, 52.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: authController.otpStatus.value == OtpStatus.verifying
                ? SizedBox(
              height: 24.h,
              width: 24.h,
              child: const CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
                : Text(
              'Confirm & Continue',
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

  // ═══════════════════════ COUNTRY PICKER ══════════════════════════════════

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
                  phoneAuthController.setCountryCode(countryCode.dialCode ?? '+880');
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
}