import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';

class ProfileHeader extends StatelessWidget {
  final UserModel user;
  final VoidCallback onEdit;

  const ProfileHeader({
    super.key,
    required this.user,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF8B1538),
            Color(0xFF6B1329),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30.r),
          bottomRight: Radius.circular(30.r),
        ),
      ),
      child: Stack(
        children: [
          // Background image - centered behind the avatar
          Positioned(
            top: 90.h,
            left: 20,
            right: 20,
            bottom: 0,
            child: Center(
              child: Opacity(
                opacity: 0.15,
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 950.w,
                  height: 350.h,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Container();
                  },
                ),
              ),
            ),
          ),

          // Main content
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                SizedBox(height: 10.h),

                // Top navigation bar
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back button
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 24.sp),
                        onPressed: () => Get.back(),
                        padding: EdgeInsets.zero,
                      ),

                      // Edit and More buttons with Family badge
                      Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit_outlined, color: Colors.white, size: 26.sp),
                                onPressed: onEdit,
                              ),
                              IconButton(
                                icon: Icon(Icons.more_horiz, color: Colors.white, size: 28.sp),
                                onPressed: () {},
                              ),
                            ],
                          ),
                          // Family badge
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: const Color(0xFF8B1538),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: Colors.white, width: 2.5),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.people, color: Colors.white, size: 18.sp),
                                SizedBox(width: 5.w),
                                Text(
                                  'Family',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Profile avatar section
                Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    // Main avatar container
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        width: 120.w,
                        height: 120.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFFFD700),
                              Color(0xFFFF8C00),
                              Color(0xFFE24A4A),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 25,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(5.w),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF3D0A1A),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(3.w),
                              child: ClipOval(
                                child: _buildAvatar(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Camera icon
                    Positioned(
                      bottom: 5.h,
                      right: 20,
                      child: GestureDetector(
                        onTap: onEdit,
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withOpacity(0.6),
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 22.sp,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 20.h),

                // ID section with copy button
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        children: [
                          // Pakistan flag (or make it dynamic based on user country)
                          Container(
                            width: 18.w,
                            height: 14.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFF037734),
                              borderRadius: BorderRadius.circular(2.r),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.circle,
                                color: Colors.red,
                                size: 10.sp,
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'ID:${user.id ?? 'N/A'}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10.w),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: user.id?.toString() ?? 'N/A'));
                        Get.snackbar(
                          'Copied',
                          'ID copied to clipboard',
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 2),
                          backgroundColor: Colors.white.withOpacity(0.9),
                          colorText: Colors.black,
                          margin: EdgeInsets.all(16.w),
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6.r),
                        ),
                        child: Icon(Icons.copy, color: Colors.white, size: 18.sp),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 14.h),

                // User name
                Text(
                  user.name ?? 'User',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26.sp,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),

                SizedBox(height: 16.h),

                // Level badges
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLevelBadge('Lv1', Icons.shield_outlined, const Color(0xFF4A90E2)),
                    SizedBox(width: 10.w),
                    _buildLevelBadge('Lv1', Icons.favorite, const Color(0xFFE24A4A)),
                    SizedBox(width: 10.w),
                    Container(
                      padding: EdgeInsets.all(1.w),
                      decoration: BoxDecoration(
                        color: _getGenderColor(user.gender),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _getGenderColor(user.gender).withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        _getGenderIcon(user.gender),
                        color: Colors.white,
                        size: 24.sp,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 18.h),

                // Bio section
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Bio : ',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Roboto',
                          ),
                        ),
                        TextSpan(
                          text: user.bio ?? 'No bio yet.',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.95),
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w400,
                            fontFamily: 'Roboto',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 25.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    if (user.avatar != null && user.avatar!.isNotEmpty) {
      return Image.network(
        user.avatar!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildDefaultAvatar();
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
              color: Colors.white,
              strokeWidth: 2,
            ),
          );
        },
      );
    }
    return _buildDefaultAvatar();
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: const Color(0xFF3D0A1A),
      child: Center(
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Icon(
              Icons.person,
              size: 70.sp,
              color: Colors.white30,
            );
          },
        ),
      ),
    );
  }

  Widget _buildLevelBadge(String level, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16.sp),
          SizedBox(width: 5.w),
          Text(
            level,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getGenderColor(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
        return const Color(0xFF4ECDC4);
      case 'female':
        return const Color(0xFFFF6B9D);
      default:
        return const Color(0xFF9B59B6);
    }
  }

  IconData _getGenderIcon(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'male':
        return Icons.male;
      case 'female':
        return Icons.female;
      default:
        return Icons.transgender;
    }
  }
}