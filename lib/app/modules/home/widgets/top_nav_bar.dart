import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../controllers/home_controller.dart';

class TopNavBar extends GetView<HomeController> {
  const TopNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [

          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildTopNavItem('Live', 0),
                  _buildTopNavItem('Party', 1),
                  _buildTopNavItem('PK', 2),
                  _buildTopNavItem('Nearby', 3),
                  _buildTopNavItem('Game', 4),
                ],
              ),
            ),
          ),

          SizedBox(width: 8.w),

          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildImageIcon('assets/icons/search.png', () {}),
              SizedBox(width: 12.w),
              _buildImageIcon('assets/icons/earth.png', () {}),
              SizedBox(width: 12.w),
              _buildImageIcon('assets/icons/madel.png', () {}),
              SizedBox(width: 12.w),
              _buildImageIcon('assets/icons/person.png', () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageIcon(String assetPath, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Image.asset(
        assetPath,
        width: 24.sp,
        height: 24.sp,
      ),
    );
  }

  Widget _buildTopNavItem(String title, int index) {
    return Obx(() {
      final isSelected = controller.selectedTopIndex.value == index;

      return GestureDetector(
        onTap: () => controller.changeTopTabIndex(index),
        child: Container(
          margin: EdgeInsets.only(right: 16.w),
          child: Text(
            title,
            style: GoogleFonts.grenze(
              fontSize: isSelected ? 20.sp : 16.sp,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : Colors.white70,
            ),
          ),
        ),
      );
    });
  }
}
