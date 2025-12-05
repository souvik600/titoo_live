import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeBanner extends StatelessWidget {
  const HomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      //margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      height: 130.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        image: const DecorationImage(
          image: AssetImage('assets/images/banner.png'),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          // Gradient Overlay for readability if image is too bright
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.2),
                ],
              ),
            ),
          ),

          // Left Badge (Star Hexagon)
          Positioned(
            left: 20.w,
            top: 20.h,
            bottom: 20.h,
            child: Container(
              width: 60.w,
              height: 70.h,
              decoration: const BoxDecoration(
                shape: BoxShape.circle, 
                color: Colors.transparent, 
              ),
              child: Image.asset('assets/icons/svip_badge.png'),
            ),
          ),

          // Center Text "SVIP-NEW"
          Center(
            child: Text(
              'SVIP-NEW',
              style: GoogleFonts.grenze(
                fontSize: 36.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFFFF8DC), // Light cream color
                shadows: [
                  Shadow(
                    offset: const Offset(2, 2),
                    blurRadius: 0,
                    color: Colors.brown.withValues(alpha: 0.8),
                  ),
                  Shadow(
                    offset: const Offset(-1, -1),
                    blurRadius: 0,
                    color: Colors.orange.withValues(alpha: 0.8),
                  ),
                ],
              ),
            ),
          ),

          // Buy Premium Button
          Positioned(
            right: 16.w,
            bottom: 16.h,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFFA500)], // Gold/Orange gradient
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                'Buy Premium',
                style: TextStyle(
                  color: const Color(0xFF4B0082), // Indigo text
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Pagination Dots
          Positioned(
            bottom: 10.h,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  width: 6.w,
                  height: 6.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == 2 ? Colors.white : Colors.white.withValues(alpha: 0.5),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
