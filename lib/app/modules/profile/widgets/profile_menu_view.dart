import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';

class ProfileMenuView extends GetView<ProfileController> {
  const ProfileMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          // Diamond Store & Income Balance - Large Cards
          Row(
            children: [
              Expanded(
                child: _buildLargeMenuItem(
                  'Diamond Store',
                  'assets/images/diamond_store_bg.png',
                      () {
                    // Navigate to Diamond Store
                    // Get.toNamed(AppRoutes.DIAMOND_STORE);
                    Get.snackbar('Info', 'Diamond Store coming soon!');
                  },
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _buildLargeMenuItem(
                  'Income Balance',
                  'assets/images/income_balance_bg.png',
                      () {
                    // Navigate to Income Balance
                    // Get.toNamed(AppRoutes.INCOME_BALANCE);
                    Get.snackbar('Info', 'Income Balance coming soon!');
                  },
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // 3x3 Grid Menu Items
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 1.0,
            children: [
              _buildGridItem(
                icon: Icons.live_tv,
                label: 'Apply for host',
                iconAsset: 'assets/icons/host.png',
                onTap: () {
                  // Navigate to Apply Host
                  Get.snackbar('Info', 'Apply for Host coming soon!');
                },
              ),
              _buildGridItem(
                icon: Icons.business_center,
                label: 'Apply for agency',
                iconAsset: 'assets/icons/agancy.png',
                onTap: () {
                  // Navigate to Apply Agency
                  Get.snackbar('Info', 'Apply for Agency coming soon!');
                },
              ),
              _buildGridItem(
                icon: Icons.payment,
                label: 'Google Recharge',
                iconAsset: 'assets/icons/google_recharge.png',
                onTap: () {
                  // Navigate to Google Recharge
                  Get.snackbar('Info', 'Google Recharge coming soon!');
                },
              ),
              _buildGridItem(
                icon: Icons.visibility,
                label: 'Recently Visitors',
                iconAsset: 'assets/icons/visitors.png',
                onTap: () {
                  // Navigate to Visitors
                  Get.snackbar('Info', 'Recently Visitors coming soon!');
                },
              ),
              _buildGridItem(
                icon: Icons.military_tech,
                label: 'User Level',
                iconAsset: 'assets/icons/level.png',
                onTap: () {
                  // Navigate to User Level
                  Get.snackbar('Info', 'User Level coming soon!');
                },
              ),
              _buildGridItem(
                icon: Icons.family_restroom,
                label: 'Family',
                iconAsset: 'assets/icons/family.png',
                onTap: () {
                  // Navigate to Family
                  Get.snackbar('Info', 'Family coming soon!');
                },
              ),
              _buildGridItem(
                icon: Icons.workspace_premium,
                label: 'SVIP',
                iconAsset: 'assets/icons/svip.png',
                onTap: () {
                  // Navigate to SVIP
                  Get.snackbar('Info', 'SVIP coming soon!');
                },
              ),
              _buildGridItem(
                icon: Icons.store,
                label: 'Mall',
                iconAsset: 'assets/icons/mall.png',
                onTap: () {
                  // Navigate to Mall
                  Get.snackbar('Info', 'Mall coming soon!');
                },
              ),
              _buildGridItem(
                icon: Icons.support_agent,
                label: 'Support Team',
                iconAsset: 'assets/icons/support.png',
                onTap: () {
                  // Navigate to Support
                  Get.snackbar('Info', 'Support Team coming soon!');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLargeMenuItem(
      String title, String imagePath, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        height: 80.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Background Image
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF6C0E28),
                          const Color(0xFFA10A2F),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Blur + Dark Overlay
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 1.0, sigmaY: 1.0),
                child: Container(
                  color: Colors.black.withOpacity(0.25),
                ),
              ),

              // Text
              Center(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridItem({
    required IconData icon,
    required String label,
    String? iconAsset,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.topRight,
          colors: [
            Color(0xFF6C0E28),
            Color(0xFFA10A2F),
          ],
        ),
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: onTap ?? () {},
          child: Padding(
            padding: EdgeInsets.all(8.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Try to load custom icon asset, fallback to Material icon
                if (iconAsset != null)
                  Image.asset(
                    iconAsset,
                    width: 40.w,
                    height: 40.h,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(icon, color: Colors.white, size: 40.sp);
                    },
                  )
                else
                  Icon(icon, color: Colors.white, size: 40.sp),

                SizedBox(height: 8.h),

                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}