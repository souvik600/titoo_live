import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:titoo_live/app/modules/bottom_nav/controllers/bottom_nav_controller.dart';
import 'package:get/get.dart';
import '../core/theme/app_colors.dart';
import 'dart:math' as math;

class CustomBottomNavBar extends GetView<BottomNavController> {
  const CustomBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 85.h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // The main navigation bar with curved notch
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              size: Size(double.infinity, 65.h),
              painter: NavBarPainter(
                color: const Color(0xFFD9D9D9),
                notchRadius: 40.w,
              ),
              child: SizedBox(
                height: 65.h,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildNavItem('assets/icons/home.png', 0),
                    _buildNavItem('assets/icons/discover.png', 1),
                    const SizedBox(width: 70), // Spacer for the center button
                    _buildNavItem('assets/icons/message.png', 3),
                    _buildNavItem('assets/icons/profile.png', 4),
                  ],
                ),
              ),
            ),
          ),
          // The floating center button
          Positioned(
            top: -1.h,
            left: 0,
            right: 0,
            child: Align(
              alignment: Alignment.topCenter,
              child: _buildCenterButton(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(String imagePath, int index) {
    return Obx(() {
      final isSelected = controller.selectedIndex.value == index;
      return GestureDetector(
        onTap: () => controller.changeTabIndex(index),
        behavior: HitTestBehavior.translucent,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 15.w),
          child: Image.asset(
            imagePath,
            width: 30.sp,
            height: 30.sp,
            color: isSelected ? AppColors.primary : const Color(0xFF8B2332).withOpacity(0.6),
          ),
        ),
      );
    });
  }

  Widget _buildCenterButton() {
    return GestureDetector(
      onTap: () => controller.changeTabIndex(2),
      child: Container(
        width: 45.w,
        height: 45.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFE8E8E8), // Light background
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // The inner play icon
            Image.asset(
              'assets/icons/live.png',
              width: 35.sp,
              height: 35.sp,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

// Custom painter for the navigation bar with curved notch
class NavBarPainter extends CustomPainter {
  final Color color;
  final double notchRadius;

  NavBarPainter({
    required this.color,
    required this.notchRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();

    final centerX = size.width / 2;
    final notchCenterY = 2.0; // Position of the notch center above the bar
    final notchMargin = -8.0; // Small margin around the button
    final effectiveNotchRadius = notchRadius + notchMargin;

    // Start from bottom left
    path.moveTo(0, size.height);

    // Left side going up
    path.lineTo(0, 20);

    // Top left corner
    path.quadraticBezierTo(0, 0, 20, 0);

    // Top edge to the left of the notch
    path.lineTo(centerX - effectiveNotchRadius - 20, 0);

    // Curve into the notch (left side)
    path.quadraticBezierTo(
      centerX - effectiveNotchRadius,
      0,
      centerX - effectiveNotchRadius,
      notchCenterY,
    );

    // The circular notch arc
    path.arcToPoint(
      Offset(centerX + effectiveNotchRadius, notchCenterY),
      radius: Radius.circular(effectiveNotchRadius),
      clockwise: false,
    );

    // Curve out of the notch (right side)
    path.quadraticBezierTo(
      centerX + effectiveNotchRadius,
      0,
      centerX + effectiveNotchRadius + 20,
      0,
    );

    // Top edge to the right
    path.lineTo(size.width - 20, 0);

    // Top right corner
    path.quadraticBezierTo(size.width, 0, size.width, 20);

    // Right side going down
    path.lineTo(size.width, size.height);

    // Bottom edge
    path.lineTo(0, size.height);

    path.close();

    // Draw shadow
    canvas.drawShadow(path, Colors.black.withOpacity(0.1), 4, false);

    // Draw the nav bar
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for dashed circle border
class DashedCirclePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashWidth;
  final double dashSpace;

  DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
    this.dashWidth = 5,
    this.dashSpace = 3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final circumference = 2 * math.pi * radius;
    final dashCount = (circumference / (dashWidth + dashSpace)).floor();

    for (int i = 0; i < dashCount; i++) {
      final startAngle = (i * (dashWidth + dashSpace) / radius);
      final sweepAngle = dashWidth / radius;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}