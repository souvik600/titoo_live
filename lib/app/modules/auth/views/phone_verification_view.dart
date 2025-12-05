import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import '../../../../core/theme/app_colors.dart';

import '../controllers/phone_verification_controller.dart';

class PhoneVerificationView extends GetView<PhoneVerificationController> {
  const PhoneVerificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // App Bar
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios,
                            color: Colors.white, size: 20.sp),
                        onPressed: () {
                          if (controller.isOtpSent.value) {
                            controller.isOtpSent.value = false;
                          } else {
                            Get.back();
                          }
                        },
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Obx(() {
                    if (controller.isOtpSent.value) {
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
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'We will send an OTP verification to your number.',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textGray,
            ),
          ),
          SizedBox(height: 40.h),
          // Phone Number Input
          Container(
            height: 56.h,
            decoration: BoxDecoration(
              // Background color removed as per request
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                // Country Code
                InkWell(
                  onTap: controller.showCountryPicker,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Row(
                      children: [
                        Center(
                          child: Text(
                            '🇧🇩',
                            style: TextStyle(fontSize: 20.sp),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Obx(() => Text(
                              controller.countryCode.value,
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: AppColors.textWhite,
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
                // Phone Number
                Expanded(
                  child: TextField(
                    controller: controller.phoneController,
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
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 40.h),
          // Send Code Button
          Obx(() => SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed:
                      controller.isLoading.value ? null : controller.sendOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B2332),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Send Code',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              )),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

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
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: const Color(0xFF8B2332), width: 1.5),
    );

    final submittedPinTheme = defaultPinTheme.copyDecorationWith(
      color: Colors.white.withValues(alpha: 0.05),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20.h),
          Text(
            'Confirm your number',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textWhite,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Enter the code we sent to your number.',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textGray,
            ),
          ),
          SizedBox(height: 40.h),

          // Pinput OTP Field
          Center(
            child: Pinput(
              length: 6,
              controller: controller.pinController,
              defaultPinTheme: defaultPinTheme,
              focusedPinTheme: focusedPinTheme,
              submittedPinTheme: submittedPinTheme,
              separatorBuilder: (index) => SizedBox(width: 10.w),
              // Spacing between boxes
              showCursor: true,
              onCompleted: (pin) => controller.verifyOtp(),
            ),
          ),

          SizedBox(height: 30.h),
          // Resend Code
          Center(
            child: Obx(() {
              if (controller.resendTimer.value > 0) {
                return Text(
                  'Resend code in ${controller.resendTimer.value}s',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textGray,
                  ),
                );
              } else {
                return TextButton(
                  onPressed: controller.resendOtp,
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
          SizedBox(height: 30.h),
          // Confirm Button
          Obx(() => SizedBox(
                width: double.infinity,
                height: 52.h,
                child: ElevatedButton(
                  onPressed:
                      controller.isLoading.value ? null : controller.verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B2332),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Confirm',
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              )),
        ],
      ),
    );
  }
}
