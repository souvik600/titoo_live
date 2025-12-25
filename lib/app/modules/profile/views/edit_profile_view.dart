import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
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
              Color(0xFF4A4A4A),
            ],
            stops: [0.0, 0.3, 0.5],
          ),
        ),
        child: Column(
          children: [
            _buildProfileHeader(),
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
                      _buildActionButtons(),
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
                      SizedBox(width: 48.w),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),
                // Avatar with image picker
                _buildAvatarSection(),
                SizedBox(height: 16.h),
                // ID and Name
                _buildUserInfo(),
                SizedBox(height: 12.h),
                // Level badges
                _buildLevelBadges(),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Stack(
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
              child: Padding(
                padding: EdgeInsets.all(3.w),
                child: ClipOval(
                  child: Obx(() => _buildAvatarImage()),
                ),
              ),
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
    );
  }

  Widget _buildAvatarImage() {
    // Priority 1: Newly selected avatar from file picker
    if (controller.selectedAvatar.value != null) {
      return Image.file(
        controller.selectedAvatar.value!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    // Priority 2: Current user avatar from server
    final avatarUrl = controller.userAvatar;

    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      debugPrint('🖼️ Loading avatar from: $avatarUrl');

      return CachedNetworkImage(
        imageUrl: avatarUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) => Container(
          color: const Color(0xFF3D0A1A),
          child: Center(
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.w,
            ),
          ),
        ),
        errorWidget: (context, url, error) {
          debugPrint('❌ Avatar load error: $error for URL: $url');
          return _buildDefaultAvatar();
        },
      );
    }

    // Priority 3: Default avatar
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

  Widget _buildUserInfo() {
    return Obx(() {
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
                    if (user!.county != null && user.county!.isNotEmpty) ...[
                      Container(
                        width: 28.w,
                        height: 20.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3.r),
                          child: CountryFlag.fromCountryCode(
                            _getCountryCode(user.county!),
                          ),
                        ),
                      ),

                    ],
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
    });
  }

  Widget _buildLevelBadges() {
    return Row(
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
    );
  }
  String _getCountryCode(String countryName) {
    final countryMap = {
      'bangladesh': 'BD',
      'india': 'IN',
      'pakistan': 'PK',
      'united states': 'US',
      'usa': 'US',
      'united kingdom': 'GB',
      'uk': 'GB',
      'canada': 'CA',
      'australia': 'AU',
      'germany': 'DE',
      'france': 'FR',
      'italy': 'IT',
      'spain': 'ES',
      'japan': 'JP',
      'china': 'CN',
      'brazil': 'BR',
      'mexico': 'MX',
      'russia': 'RU',
      'south korea': 'KR',
      'indonesia': 'ID',
      'turkey': 'TR',
      'saudi arabia': 'SA',
      'netherlands': 'NL',
      'switzerland': 'CH',
      'sweden': 'SE',
      'poland': 'PL',
      'belgium': 'BE',
      'norway': 'NO',
      'austria': 'AT',
      'ireland': 'IE',
      'denmark': 'DK',
      'finland': 'FI',
      'portugal': 'PT',
      'greece': 'GR',
      'czech republic': 'CZ',
      'romania': 'RO',
      'vietnam': 'VN',
      'philippines': 'PH',
      'thailand': 'TH',
      'malaysia': 'MY',
      'singapore': 'SG',
      'egypt': 'EG',
      'south africa': 'ZA',
      'nigeria': 'NG',
      'argentina': 'AR',
      'colombia': 'CO',
      'chile': 'CL',
      'peru': 'PE',
      'venezuela': 'VE',
      'ukraine': 'UA',
      'new zealand': 'NZ',
    };

    String normalized = countryName.toLowerCase().trim();
    return countryMap[normalized] ?? 'BD'; // Default to Bangladesh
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
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: Obx(() => ElevatedButton(
            onPressed: controller.isLoading.value ? null : controller.cancelEdit,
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
            onPressed: controller.isLoading.value ? null : controller.updateProfile,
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
                      counterText: '',
                    ),
                    onChanged: (value) {
                      setState(() {});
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
              _buildGenderRadio('male', 'Male', selectedGender),
              _buildGenderRadio('female', 'Female', selectedGender),
              _buildGenderRadio('other', 'Other', selectedGender),
            ],
          );
        }),
        SizedBox(height: 12.h),
        Divider(color: Colors.white.withValues(alpha: 0.3), height: 1.h),
      ],
    );
  }

  Widget _buildGenderRadio(String value, String label, String selectedGender) {
    final isSelected = selectedGender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          controller.selectedGender.value = value;
          controller.genderController.text = value;
        },
        child: Row(
          children: [
            Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.white : Colors.white54,
                  width: 2,
                ),
              ),
              child: isSelected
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
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      ),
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
              _buildPrivacyOption('public', 'Public', Icons.public, selectedPrivacy),
              SizedBox(width: 12.w),
              _buildPrivacyOption('private', 'Private', Icons.lock, selectedPrivacy),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildPrivacyOption(String value, String label, IconData icon, String selectedPrivacy) {
    final isSelected = selectedPrivacy == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => controller.selectedPrivacy.value = value,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(8.r),
            border: Border.all(
              color: isSelected ? Colors.white.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.white54,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white54,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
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