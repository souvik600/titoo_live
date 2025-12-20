import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/profile_controller.dart';

class EditProfileView extends GetView<ProfileController> {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF8B1538),
              Color(0xFF6B1329),
              Color(0xFF4A4A4A), // Gray bottom
            ],
            stops: [0.0, 0.3, 0.5],
          ),
        ),
        child: Column(
          children: [
            // Profile Header Section
            _buildProfileHeader(),

            // Form Section with Gray Background
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF4A4A4A),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(0.r),
                    topRight: Radius.circular(0.r),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField(
                        'Name',
                        controller.nameController,
                        maxLength: 18,
                      ),
                      SizedBox(height: 20.h),

                      _buildTextField(
                        'Bio',
                        controller.bioController,
                        maxLength: 40,
                        maxLines: 2,
                      ),
                      SizedBox(height: 20.h),

                      _buildTextField(
                        'Location',
                        controller.locationController,
                        maxLength: 30,
                      ),
                      SizedBox(height: 20.h),

                      _buildTextField(
                        'County/District',
                        controller.countyController,
                        maxLength: 30,
                      ),
                      SizedBox(height: 20.h),

                      _buildGenderField(),
                      SizedBox(height: 20.h),

                      _buildPrivacyField(),
                      SizedBox(height: 30.h),

                      // Save and Cancel Buttons
                      Row(
                        children: [
                          Expanded(
                            child: Obx(() => ElevatedButton(
                              onPressed: controller.isLoading.value
                                  ? null
                                  : controller.cancelEdit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.1),
                                foregroundColor: Colors.white,
                                minimumSize: Size(double.infinity, 50.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Obx(() => ElevatedButton(
                              onPressed: controller.isLoading.value
                                  ? null
                                  : controller.updateProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF8B1538),
                                foregroundColor: Colors.white,
                                minimumSize: Size(double.infinity, 50.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                elevation: 3,
                              ),
                              child: controller.isLoading.value
                                  ? SizedBox(
                                height: 20.h,
                                width: 20.w,
                                child: const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                                  : Text(
                                'Save Changes',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )),
                          ),
                        ],
                      ),

                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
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
          // Background pattern
          Positioned(
            top: 100.h,
            left: 0,
            right: 0,
            child: Center(
              child: Opacity(
                opacity: 0.15,
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 300.w,
                  height: 300.h,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(),
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Column(
              children: [
                SizedBox(height: 10.h),

                // Top navigation
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Colors.white, size: 24.sp),
                        onPressed: controller.cancelEdit,
                      ),
                      Text(
                        'Edit Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 48.w), // Balance the back button
                    ],
                  ),
                ),

                SizedBox(height: 10.h),

                // Avatar with image picker
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 140.w,
                      height: 140.h,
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
                            color: Colors.black.withValues(alpha: 0.4),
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
                          child: Obx(() {
                            return Padding(
                              padding: EdgeInsets.all(3.w),
                              child: ClipOval(
                                child: _buildAvatarImage(),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),

                    // Camera icon
                    Positioned(
                      bottom: 5.h,
                      right: 5.w,
                      child: GestureDetector(
                        onTap: controller.showAvatarPicker,
                        child: Container(
                          padding: EdgeInsets.all(10.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(Icons.camera_alt, color: Colors.black, size: 18.sp),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 16.h),

                // ID and Name
                Obx(() {
                  final user = controller.currentUser;
                  return Column(
                    children: [
                      // ID
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 16.w,
                                  height: 12.h,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF01411C),
                                    borderRadius: BorderRadius.circular(2.r),
                                  ),
                                  child: Center(
                                    child: Icon(Icons.star_rounded, color: Colors.white, size: 8.sp),
                                  ),
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'ID:${user?.id ?? 'N/A'}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 8.h),

                      // User name
                      Text(
                        user?.name ?? 'User',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                }),

                SizedBox(height: 12.h),

                // Level badges
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLevelBadge('Lv1', Icons.shield_outlined, const Color(0xFF4A90E2)),
                    SizedBox(width: 8.w),
                    _buildLevelBadge('Lv1', Icons.favorite, const Color(0xFFE24A4A)),
                    SizedBox(width: 8.w),
                    Obx(() {
                      final gender = controller.selectedGender.value;
                      return Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: _getGenderColor(gender),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _getGenderIcon(gender),
                          color: Colors.white,
                          size: 16.sp,
                        ),
                      );
                    }),
                  ],
                ),

                SizedBox(height: 20.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarImage() {
    // Check if there's a newly selected avatar
    if (controller.selectedAvatar.value != null) {
      return Image.file(
        controller.selectedAvatar.value!,
        fit: BoxFit.cover,
      );
    }

    // Otherwise show current user avatar or default
    final user = controller.currentUser;
    if (user?.avatar != null && user!.avatar!.isNotEmpty) {
      return Image.network(
        user.avatar!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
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
            return Icon(Icons.person, size: 60.sp, color: Colors.white30);
          },
        ),
      ),
    );
  }

  Widget _buildLevelBadge(String level, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14.sp),
          SizedBox(width: 4.w),
          Text(
            level,
            style: TextStyle(color: Colors.white, fontSize: 11.sp, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
      String label,
      TextEditingController textController, {
        int maxLength = 30,
        int maxLines = 1,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        StatefulBuilder(
          builder: (context, setState) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: textController,
                    maxLines: maxLines,
                    maxLength: maxLength,
                    style: TextStyle(color: Colors.white, fontSize: 16.sp),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.5)),
                      ),
                      hintStyle: const TextStyle(color: Colors.white54),
                      contentPadding: EdgeInsets.symmetric(vertical: 8.h),
                      counterText: '', // Hide default counter
                    ),
                    onChanged: (value) {
                      setState(() {}); // Update counter
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h, left: 8.w),
                  child: Text(
                    '(${textController.text.length}/$maxLength)',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildGenderField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 12.h),
        Obx(() {
          final selectedGender = controller.selectedGender.value;
          return Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    controller.selectedGender.value = 'male';
                    controller.genderController.text = 'male';
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 24.w,
                        height: 24.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedGender == 'male' ? Colors.white : Colors.white54,
                            width: 2,
                          ),
                        ),
                        child: selectedGender == 'male'
                            ? Center(
                          child: Container(
                            width: 14.w,
                            height: 14.h,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                          ),
                        )
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        'Male',
                        style: TextStyle(
                          color: selectedGender == 'male' ? Colors.white : Colors.white54,
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    controller.selectedGender.value = 'female';
                    controller.genderController.text = 'female';
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 24.w,
                        height: 24.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedGender == 'female' ? Colors.white : Colors.white54,
                            width: 2,
                          ),
                        ),
                        child: selectedGender == 'female'
                            ? Center(
                          child: Container(
                            width: 14.w,
                            height: 14.h,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                          ),
                        )
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        'Female',
                        style: TextStyle(
                          color: selectedGender == 'female' ? Colors.white : Colors.white54,
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    controller.selectedGender.value = 'other';
                    controller.genderController.text = 'other';
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 24.w,
                        height: 24.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selectedGender == 'other' ? Colors.white : Colors.white54,
                            width: 2,
                          ),
                        ),
                        child: selectedGender == 'other'
                            ? Center(
                          child: Container(
                            width: 14.w,
                            height: 14.h,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                          ),
                        )
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        'Other',
                        style: TextStyle(
                          color: selectedGender == 'other' ? Colors.white : Colors.white54,
                          fontSize: 16.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
        SizedBox(height: 12.h),
        Divider(color: Colors.white.withValues(alpha: 0.3), height: 1.h),
      ],
    );
  }

  Widget _buildPrivacyField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile Privacy',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 12.h),
        Obx(() {
          final selectedPrivacy = controller.selectedPrivacy.value;
          return Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.selectedPrivacy.value = 'public',
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: selectedPrivacy == 'public'
                          ? Colors.white.withValues(alpha: 0.2)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: selectedPrivacy == 'public'
                            ? Colors.white.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.public,
                          color: selectedPrivacy == 'public' ? Colors.white : Colors.white54,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Public',
                          style: TextStyle(
                            color: selectedPrivacy == 'public' ? Colors.white : Colors.white54,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.selectedPrivacy.value = 'private',
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
                    decoration: BoxDecoration(
                      color: selectedPrivacy == 'private'
                          ? Colors.white.withValues(alpha: 0.2)
                          : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: selectedPrivacy == 'private'
                            ? Colors.white.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.lock,
                          color: selectedPrivacy == 'private' ? Colors.white : Colors.white54,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Private',
                          style: TextStyle(
                            color: selectedPrivacy == 'private' ? Colors.white : Colors.white54,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }

  Color _getGenderColor(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return const Color(0xFF4ECDC4);
      case 'female':
        return const Color(0xFFFF6B9D);
      default:
        return const Color(0xFF9B59B6);
    }
  }

  IconData _getGenderIcon(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return Icons.male;
      case 'female':
        return Icons.female;
      default:
        return Icons.transgender;
    }
  }
}