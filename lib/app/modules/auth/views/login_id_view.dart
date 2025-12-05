import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../widgets/custom_button.dart';
import '../../../../widgets/custom_text_field.dart';
import '../controllers/login_controller.dart';

class LoginIdView extends GetView<LoginController> {
  const LoginIdView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),

      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),


         SafeArea(
           child: SingleChildScrollView(
             padding: EdgeInsets.symmetric(horizontal: 24.w),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 SizedBox(height: 20.h),
                 Text(
                   'Log-in with user id',
                   style: TextStyle(
                     fontSize: 24.sp,
                     fontWeight: FontWeight.bold,
                     color: AppColors.textWhite,
                   ),
                 ),

                 SizedBox(height: 8.h),

                 Text(
                   'TO access your account',
                   style: TextStyle(
                     fontSize: 14.sp,
                     color: AppColors.textGray,
                   ),
                 ),

                 SizedBox(height: 40.h),

                 // Username field
                 Obx(() => CustomTextField(
                   controller: controller.userIdController,
                   hintText: 'Enter your user id',
                   keyboardType: TextInputType.text,
                   errorText: controller.userIdError.value.isEmpty
                       ? null
                       : controller.userIdError.value,
                 )),

                 SizedBox(height: 16.h),

                 // Password field
                 Obx(() => CustomTextField(
                   controller: controller.passwordController,
                   hintText: 'Enter password',
                   obscureText: controller.isPasswordHidden.value,
                   errorText: controller.passwordError.value.isEmpty
                       ? null
                       : controller.passwordError.value,
                   suffixIcon: IconButton(
                     icon: Icon(
                       controller.isPasswordHidden.value
                           ? Icons.visibility_outlined
                           : Icons.visibility_off_outlined,
                       color: AppColors.textGray,
                     ),
                     onPressed: controller.togglePasswordVisibility,
                   ),
                 )),

                 SizedBox(height: 12.h),

                 Text(
                   'you can login with phone number,user id or google',
                   style: TextStyle(
                     fontSize: 12.sp,
                     color: AppColors.textGray,
                   ),
                 ),

                 SizedBox(height: 40.h),

                 // Sign-in button
                 Obx(() => CustomButton(
                   text: 'Sign-in',
                   onPressed: controller.login,
                   isLoading: controller.isLoading.value,
                 )),

                 SizedBox(height: 20.h),

                 // Sign up link
                 Center(
                   child: TextButton(
                     onPressed: controller.goToSignup,
                     child: RichText(
                       text: TextSpan(
                         style: TextStyle(
                           fontSize: 14.sp,
                           color: AppColors.textGray,
                         ),
                         children: const [
                           TextSpan(text: 'Don\'t have an account? '),
                           TextSpan(
                             text: 'Sign up',
                             style: TextStyle(
                               color: AppColors.accent,
                               fontWeight: FontWeight.w600,
                             ),
                           ),
                         ],
                       ),
                     ),
                   ),
                 ),

                 SizedBox(height: 40.h),
               ],
             ),
           ),
         ),
        ],
      ),
    );
  }
}
