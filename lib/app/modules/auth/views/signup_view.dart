import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../controllers/signup_controller.dart';
import '../../../../widgets/custom_text_field.dart';

class SignupView extends GetView<SignupController> {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // App Bar
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 20.sp),
                        onPressed: () => Get.back(),
                      ),
                      Text(
                        'Sign up',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Column(
                      children: [
                        SizedBox(height: 20.h),


                        // ID Field
                        CustomTextField(
                          controller: controller.idController,
                          hintText: 'ID',
                          readOnly: true,
                          fillColor: Colors.white.withValues(alpha: 0.05),
                        ),
                        
                        SizedBox(height: 16.h),

                        // Nickname Field
                        Obx(() => CustomTextField(
                          controller: controller.nicknameController,
                          hintText: 'Nickname',
                          errorText: controller.nicknameError.value.isEmpty 
                              ? null 
                              : controller.nicknameError.value,
                          onChanged: (_) => controller.nicknameError.value = '',
                        )),

                        SizedBox(height: 16.h),

                        // Region Selector
                        InkWell(
                          onTap: controller.showRegionPicker,
                          borderRadius: BorderRadius.circular(12.r),
                          child: Container(
                            height: 56.h, // Adjusted height to match CustomTextField default
                            padding: EdgeInsets.symmetric(horizontal: 20.w),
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
                                Text(
                                  'Region',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 16.sp,
                                  ),
                                ),
                                const Spacer(),
                                Obx(() => Row(
                                  children: [
                                    // Flag logic would be better in controller, keeping it simple here
                                    if (controller.selectedRegion.value == 'Bangladesh')
                                      Text('🇧🇩', style: TextStyle(fontSize: 20.sp)),
                                    if (controller.selectedRegion.value == 'India')
                                      Text('🇮🇳', style: TextStyle(fontSize: 20.sp)),
                                    if (controller.selectedRegion.value == 'Pakistan')
                                      Text('🇵🇰', style: TextStyle(fontSize: 20.sp)),
                                    
                                    SizedBox(width: 8.w),
                                    
                                    Text(
                                      controller.selectedRegion.value,
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                )),
                                SizedBox(width: 8.w),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.white.withValues(alpha: 0.5),
                                  size: 16.sp,
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 16.h),

                        // Gender Selector
                        Container(
                          height: 56.h,
                          padding: EdgeInsets.symmetric(horizontal: 20.w),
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
                              Text(
                                'Gender',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 16.sp,
                                ),
                              ),
                              const Spacer(),
                              Obx(() => Row(
                                children: [
                                  _buildGenderOption(
                                    'Male',
                                    controller.selectedGender.value == 'Male',
                                    () => controller.selectGender('Male'),
                                  ),
                                  SizedBox(width: 24.w),
                                  _buildGenderOption(
                                    'Female',
                                    controller.selectedGender.value == 'Female',
                                    () => controller.selectGender('Female'),
                                  ),
                                ],
                              )),
                            ],
                          ),
                        ),

                        SizedBox(height: 40.h),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 52.h,
                          child: ElevatedButton(
                            onPressed: controller.signup,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B2332),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: Obx(() => controller.isLoading.value
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text(
                                    'Submit',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                            ),
                          ),
                        ),

                        SizedBox(height: 20.h),
                        
                        // Terms Text
                        Opacity(
                          opacity: 0.7,
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.white,
                                height: 1.5,
                              ),
                              children: const [
                                TextSpan(text: 'By logging in,you confirm you\'re over 18 years old and\nagree to our '),
                                TextSpan(
                                  text: 'Terms and Condition',
                                  style: TextStyle(
                                    color: Color(0xFFE63946), // Accent red
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                                TextSpan(text: '.'),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 30.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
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
                color: isSelected ? const Color(0xFFE63946) : Colors.white.withValues(alpha: 0.5),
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
                        color: Color(0xFFE63946),
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: 8.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.5),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
