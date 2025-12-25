import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../controllers/wallet_controller.dart';

class WalletView extends GetView<WalletController> {
  const WalletView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Balance', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.diamondBalance.value == 0) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCards(),
              SizedBox(height: 30.h),
              Text(
                'Exchange Diamonds to beans',
                style: TextStyle(fontSize: 16.sp, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10.h),
              _buildCurrentBalance(),
              SizedBox(height: 20.h),
              _buildExchangeOptions(),
              SizedBox(height: 160.h),
              _buildTermsAndApply(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeaderCards() {
    return Row(
      children: [
        Expanded(
          child: _buildLargeMenuItem('Diamond Store', 'assets/images/diamond_store_bg.png'),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _buildLargeMenuItem('Income Ballance', 'assets/images/income_balance_bg.png'),
        ),
      ],
    );
  }

  Widget _buildLargeMenuItem(String title, String imagePath) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
      ),
      child: Center(
        child: Text(title, style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCurrentBalance() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const Icon(Icons.diamond, color: Colors.redAccent, size: 24),
            SizedBox(width: 8.w),
            Obx(() => Text('${controller.diamondBalance.value}', style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold))),
          ],
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            children: [
              Obx(() => Text('${controller.beanBalance.value}', style: const TextStyle(color: Colors.white))),
              SizedBox(width: 4.w),
              Image.asset('assets/icons/bean.png', width: 16.w), // Bean icon
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExchangeOptions() {
    return Column(
      children: List.generate(controller.exchangeOptions.length, (index) {
        final option = controller.exchangeOptions[index];
        return GestureDetector(
          onTap: () => controller.selectExchange(index),
          child: Obx(() => Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text('${option['beans']}', style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    SizedBox(width: 8.w),
                    Image.asset('assets/icons/bean.png', width: 20.w),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    children: [
                      Text('${option['diamonds']}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      SizedBox(width: 4.w),
                      const Icon(Icons.diamond, color: Colors.red, size: 16),
                    ],
                  ),
                )
              ],
            ),
          )),
        );
      }),
    );
  }

  Widget _buildTermsAndApply() {
    return Column(
      children: [
        Row(
          children: [
            Obx(() => Checkbox(
              value: controller.hasAgreedToTerms.value,
              onChanged: controller.toggleTerms,
              activeColor: AppColors.accent,
              checkColor: Colors.black,
            )),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                  children: [
                    const TextSpan(text: 'Agree to our '),
                    TextSpan(
                      text: 'terms and conditions',
                      style: const TextStyle(color: AppColors.accent, decoration: TextDecoration.underline),
                      recognizer: TapGestureRecognizer()..onTap = () {
                        // Handle tap on terms
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        ElevatedButton(
          onPressed: controller.applyExchange,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryDark,
            minimumSize: Size(double.infinity, 52.h),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
          ),
          child: Obx(() => controller.isLoading.value 
              ? const CircularProgressIndicator() 
              : const Text('Apply', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
        ),
      ],
    );
  }
}
