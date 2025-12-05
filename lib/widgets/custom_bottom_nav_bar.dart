import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/theme/app_colors.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85.h,
      decoration: BoxDecoration(
        color: const Color(0xFFEBEBEB).withOpacity(0.95), // Light, semi-transparent background
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem('assets/icons/home.png', 0),
          _buildNavItem('assets/icons/discover.png', 1),
          _buildCenterButton('assets/icons/live.png', 2),
          _buildNavItem('assets/icons/message.png', 3),
          _buildNavItem('assets/icons/profile.png', 4),
        ],
      ),
    );
  }

  Widget _buildNavItem(String iconPath, int index) {
    final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onItemTapped(index),
      child: Container(
        color: Colors.transparent,
        padding: EdgeInsets.all(10.w),
        child: Image.asset(
          iconPath,
          width: 28.w,
          height: 28.w,
          color: isSelected ? AppColors.primary : Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildCenterButton(String iconPath, int index) {
    // final isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => onItemTapped(2),
      child: SizedBox(
        width: 64.w,
        height: 64.w,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer Ring / Frame
            Container(
              width: 64.w,
              height: 64.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                  width: 4.w,
                ),
                color: Colors.transparent,
              ),
            ),
            // Inner Solid Circle
            Container(
              width: 50.w,
              height: 50.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Image.asset(
                  iconPath,
                  width: 24.w,
                  height: 24.w,
                  color: AppColors.primary, // Tint the icon with primary color
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
