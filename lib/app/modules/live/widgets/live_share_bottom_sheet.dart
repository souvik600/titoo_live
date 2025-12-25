// lib/modules/live/widgets/live_share_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/live_controller.dart';

class LiveShareBottomSheet extends StatelessWidget {
  final LiveController controller;

  const LiveShareBottomSheet({required this.controller, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 20.h),

            // Title
            Text(
              'Share Live Stream',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20.h),

            // Share options
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildShareOption(
                  icon: Icons.copy,
                  label: 'Copy Link',
                  color: Colors.blue,
                  onTap: () {
                    controller.copyLiveLink();
                    Get.back();
                  },
                ),
                _buildShareOption(
                  icon: Icons.share,
                  label: 'Share',
                  color: Colors.green,
                  onTap: () {
                    controller.shareLive();
                    Get.back();
                  },
                ),
                _buildShareOption(
                  icon: Icons.qr_code,
                  label: 'QR Code',
                  color: Colors.purple,
                  onTap: () {
                    _showQRCode(context);
                  },
                ),
                _buildShareOption(
                  icon: Icons.more_horiz,
                  label: 'More',
                  color: Colors.orange,
                  onTap: () {
                    controller.shareLive();
                    Get.back();
                  },
                ),
              ],
            ),
            SizedBox(height: 30.h),

            // Social media icons
            Text(
              'Share to',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSocialButton('assets/icons/whatsapp.png', 'WhatsApp', Colors.green),
                _buildSocialButton('assets/icons/facebook.png', 'Facebook', Colors.blue),
                _buildSocialButton('assets/icons/instagram.png', 'Instagram', Colors.pink),
                _buildSocialButton('assets/icons/twitter.png', 'Twitter', Colors.lightBlue),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton(String iconPath, String label, Color color) {
    return GestureDetector(
      onTap: () {
        controller.shareLive();
        Get.back();
      },
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.share, color: color, size: 24.sp), // Replace with actual social icons
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  void _showQRCode(BuildContext context) {
    Get.back();
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Scan to Join',
          style: TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 200.w,
              height: 200.w,
              color: Colors.white,
              child: Center(
                child: Icon(Icons.qr_code, size: 150.sp, color: Colors.black),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              controller.liveTitle.value,
              style: TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Close', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}