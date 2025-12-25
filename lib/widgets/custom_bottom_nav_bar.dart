import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../app/modules/bottom_nav/controllers/bottom_nav_controller.dart';
import '../core/theme/app_colors.dart';

class CustomBottomNavBar extends GetView<BottomNavController> {
  const CustomBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65.h,
      decoration: const BoxDecoration(
        color: Color(0xFFD9D9D9),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem('assets/icons/home.png', 0),
          _buildNavItem('assets/icons/discover.png', 1),
          _buildNavItem('assets/icons/live.png', 2),
          _buildNavItem('assets/icons/message.png', 3),
          _buildNavItem('assets/icons/profile.png', 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(String imagePath, int index) {
    return Obx(() {
      final isSelected = controller.selectedIndex.value == index;
      return GestureDetector(
        onTap: () => controller.changeTabIndex(index),
        child: Image.asset(
          imagePath,
          width: 28.sp,
          height: 28.sp,
          color: isSelected
              ? AppColors.primary
              : const Color(0xFF8B2332).withValues(alpha: 0.6),
        ),
      );
    });
  }
}
