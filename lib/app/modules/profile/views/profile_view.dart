import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_view.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6B1329), // Dark maroon at top
              Color(0xFF4A0E1F), // Darker maroon
              Color(0xFF2D0813), // Very dark at bottom
            ],
          ),
        ),
        child: Obx(() {
          final user = controller.currentUser;

          if (user == null) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          return RefreshIndicator(
            onRefresh: controller.refreshProfile,
            color: const Color(0xFF8B1538),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // Profile Header with all the design elements (includes its own SafeArea)
                  ProfileHeader(
                    user: user,
                    onEdit: controller.navigateToEditProfile,
                  ),

                  SizedBox(height: 20.h),

                  // Stats Bar
                  _buildStatsBar(),

                  SizedBox(height: 20.h),

                  // Menu Grid
                  const ProfileMenuView(),

                  SizedBox(height: 20.h),

                  // Logout Button
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: ElevatedButton(
                      onPressed: controller.logout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.1),
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 50.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          side: BorderSide(color: Colors.white.withOpacity(0.2)),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'Log Out',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 100.h), // Space for bottom nav
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStatsBar() {
    return Obx(() {
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildStatItem('5', 'Friends'),
            _buildVerticalDivider(),
            _buildStatItem('${controller.userFollowers}', 'Followers'),
            _buildVerticalDivider(),
            _buildStatItem('${controller.userFollowing}', 'Following'),
            _buildVerticalDivider(),
            _buildStatItem('${controller.userCoins}', 'Total Sending', isGold: true),
          ],
        ),
      );
    });
  }

  Widget _buildStatItem(String count, String label, {bool isGold = false}) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                count,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isGold) ...[
                SizedBox(width: 4.w),
                Icon(
                  Icons.monetization_on,
                  color: const Color(0xFFFFD700),
                  size: 18.sp,
                ),
              ]
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            label,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 35.h,
      width: 1.5.w,
      color: Colors.grey.withOpacity(0.3),
      margin: EdgeInsets.symmetric(horizontal: 4.w),
    );
  }
}