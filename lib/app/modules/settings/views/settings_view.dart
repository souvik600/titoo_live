import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/modules/profile/controllers/profile_controller.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../views/blocked_users_view.dart';

class SettingsView extends GetView<ProfileController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
              child: Column(
                children: [
                  // Custom Header
                  Row(
                    children: [
                      IconButton(
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                        onPressed: () => Get.back(),
                      ),
                      Text(
                        'Setting',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  _buildSettingsItem(Icons.password, 'Create password', onTap: () {
                    Get.toNamed('/create-password');
                  }),
                  _buildSettingsItem(Icons.password, 'Change Password', onTap: () {
                    Get.toNamed('/change-password');
                  }),
                  _buildSettingsItem(Icons.link, 'Linked Accounts', onTap: () {
                    Get.toNamed('/linked-accounts');
                  }),
                  _buildSettingsItem(Icons.rate_review, 'Review Us', onTap: () {
                    // Implement review functionality
                  }),
                  _buildSettingsItem(Icons.help_outline, 'Help & Feedback', onTap: () {
                    // Implement help functionality
                  }),
                  _buildSettingsItem(Icons.block, 'Blocked Users', onTap: () {
                    BlockedUsersView.show();
                  }),
                  _buildSettingsItem(Icons.logout, 'Logout', onTap: () {
                    _showLogoutDialog(context);
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem(IconData icon, String title, {required VoidCallback onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: Colors.white70, size: 24.sp),
      title: Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 16.sp),
      onTap: onTap,
    );
  }

  void _showLogoutDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF6D4C41),
        title: const Text(
          'Logout',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.logout();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}