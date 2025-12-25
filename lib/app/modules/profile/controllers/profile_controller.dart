// lib/app/modules/profile/controllers/profile_controller.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/user_model.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';

class ProfileController extends GetxController {
  static ProfileController get to => Get.find<ProfileController>();

  final AuthService _authService = Get.find<AuthService>();
  final ImagePicker _imagePicker = ImagePicker();

  // ═══════════════════════ OBSERVABLES ═════════════════════════════════════

  final RxBool isLoading = false.obs;
  final RxBool isEditing = false.obs;
  final Rx<File?> selectedAvatar = Rx<File?>(null);

  // Text Controllers
  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final locationController = TextEditingController();
  final countyController = TextEditingController();
  final genderController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  // Privacy selection
  final RxString selectedPrivacy = 'public'.obs;
  final RxString selectedGender = 'male'.obs;

  // ═══════════════════════ GETTERS ═════════════════════════════════════════

  UserModel? get currentUser => _authService.currentUser.value;
  bool get isLoggedIn => _authService.isLoggedIn.value;
  String get userName => currentUser?.displayName ?? 'User';

  /// Full avatar URL (with base URL prepended if needed)
  String? get userAvatar => currentUser?.avatar;

  /// Check if user has avatar
  bool get hasUserAvatar => currentUser?.hasAvatar ?? false;

  String get userBio => currentUser?.displayBio ?? '';
  String get userEmail => currentUser?.displayEmail ?? '';
  String get userPhone => currentUser?.displayPhone ?? '';
  String get userLocation => currentUser?.displayLocation ?? '';
  String get userGender => currentUser?.displayGender ?? '';
  int get userCoins => currentUser?.coins ?? 0;
  int get userDiamonds => currentUser?.diamonds ?? 0;
  int get userFollowers => currentUser?.followers ?? 0;
  int get userFollowing => currentUser?.following ?? 0;
  bool get isVerified => currentUser?.isVerified ?? false;

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    _initializeControllers();
    _setupListeners();
    refreshProfile();
  }

  void _initializeControllers() {
    final user = currentUser;
    if (user != null) {
      _populateFields(user);
    }
  }

  void _setupListeners() {
    // Listen for user data changes
    ever(_authService.currentUser, (UserModel? user) {
      if (user != null) {
        debugPrint('═══════════════════════════════════════');
        debugPrint('📷 User Avatar URL (raw): ${user.avatarUrl}');
        debugPrint('📷 User Avatar URL (full): ${user.avatar}');
        debugPrint('═══════════════════════════════════════');

        if (!isEditing.value) {
          _populateFields(user);
        }
      }
    });
  }

  void _populateFields(UserModel user) {
    nameController.text = user.name ?? '';
    bioController.text = user.bio ?? '';
    locationController.text = user.location ?? '';
    countyController.text = user.county ?? '';
    genderController.text = user.gender ?? '';
    emailController.text = user.email ?? '';
    phoneController.text = user.phone ?? '';
    selectedPrivacy.value = user.privacy ?? 'public';
    selectedGender.value = user.gender ?? 'male';
  }

  @override
  void onClose() {
    nameController.dispose();
    bioController.dispose();
    locationController.dispose();
    countyController.dispose();
    genderController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.onClose();
  }

  // ═══════════════════════ NAVIGATION ══════════════════════════════════════

  void navigateToEditProfile() {
    isEditing.value = true;
    Get.toNamed(AppRoutes.EDIT_PROFILE);
  }

  void navigateToSettings() {
    Get.toNamed(AppRoutes.SETTINGS);
  }

  // ═══════════════════════ PROFILE ACTIONS ═════════════════════════════════

  Future<void> refreshProfile() async {
    isLoading.value = true;
    try {
      await _authService.fetchUserProfile();
    } catch (e) {
      debugPrint('Error refreshing profile: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile() async {
    if (!_validateInputs()) return;

    isLoading.value = true;

    try {
      bool success;

      if (selectedAvatar.value != null) {
        // Update with avatar
        success = await _authService.updateProfileWithAvatar(
          name: nameController.text.trim(),
          bio: bioController.text.trim(),
          location: locationController.text.trim(),
          county: countyController.text.trim(),
          gender: selectedGender.value,
          privacy: selectedPrivacy.value,
          avatar: selectedAvatar.value,
        );
      } else {
        // Update without avatar
        final dataToUpdate = {
          'name': nameController.text.trim(),
          'bio': bioController.text.trim(),
          'location': locationController.text.trim(),
          'county': countyController.text.trim(),
          'gender': selectedGender.value,
          'privacy': selectedPrivacy.value,
        };

        success = await _authService.updateProfile(dataToUpdate);
      }

      if (success) {
        isEditing.value = false;
        selectedAvatar.value = null;

        // Refresh profile to get updated data
        await refreshProfile();

        Get.snackbar(
          'Success',
          'Profile updated successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          colorText: Colors.green.shade900,
          margin: const EdgeInsets.all(10),
        );
        Get.back();
      }
    } catch (e) {
      debugPrint('Error updating profile: $e');
      Get.snackbar(
        'Error',
        'Failed to update profile',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoading.value = false;
    }
  }

  bool _validateInputs() {
    if (nameController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Name cannot be empty',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        colorText: Colors.red.shade900,
      );
      return false;
    }
    return true;
  }

  // ═══════════════════════ AVATAR PICKER ═══════════════════════════════════

  Future<void> pickAvatarFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        selectedAvatar.value = File(image.path);
        debugPrint('📷 Selected avatar from gallery: ${image.path}');
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
      Get.snackbar('Error', 'Failed to pick image');
    }
  }

  Future<void> pickAvatarFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );

      if (image != null) {
        selectedAvatar.value = File(image.path);
        debugPrint('📷 Selected avatar from camera: ${image.path}');
      }
    } catch (e) {
      debugPrint('Error capturing image: $e');
      Get.snackbar('Error', 'Failed to capture image');
    }
  }

  void showAvatarPicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Choose Profile Photo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.blue,
                child: Icon(Icons.camera_alt, color: Colors.white),
              ),
              title: const Text('Take a Photo'),
              onTap: () {
                Get.back();
                pickAvatarFromCamera();
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(Icons.photo_library, color: Colors.white),
              ),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Get.back();
                pickAvatarFromGallery();
              },
            ),
            if (selectedAvatar.value != null || hasUserAvatar)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.red,
                  child: Icon(Icons.delete, color: Colors.white),
                ),
                title: const Text('Remove Photo'),
                onTap: () {
                  Get.back();
                  selectedAvatar.value = null;
                },
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void removeSelectedAvatar() {
    selectedAvatar.value = null;
  }

  // ═══════════════════════ GENDER SELECTION ════════════════════════════════

  void showGenderPicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Gender',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildGenderOption('male', 'Male', Icons.male),
            _buildGenderOption('female', 'Female', Icons.female),
            _buildGenderOption('other', 'Other', Icons.transgender),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderOption(String value, String label, IconData icon) {
    return Obx(() => ListTile(
      leading: Icon(icon,
          color: selectedGender.value == value ? Colors.blue : Colors.grey),
      title: Text(label),
      trailing: selectedGender.value == value
          ? const Icon(Icons.check, color: Colors.blue)
          : null,
      onTap: () {
        selectedGender.value = value;
        genderController.text = value;
        Get.back();
      },
    ));
  }

  // ═══════════════════════ PRIVACY SELECTION ═══════════════════════════════

  void showPrivacyPicker() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Profile Privacy',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            _buildPrivacyOption('public', 'Public', Icons.public,
                'Anyone can see your profile'),
            _buildPrivacyOption('private', 'Private', Icons.lock,
                'Only followers can see your profile'),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyOption(
      String value, String label, IconData icon, String description) {
    return Obx(() => ListTile(
      leading: Icon(icon,
          color:
          selectedPrivacy.value == value ? Colors.blue : Colors.grey),
      title: Text(label),
      subtitle: Text(description, style: const TextStyle(fontSize: 12)),
      trailing: selectedPrivacy.value == value
          ? const Icon(Icons.check, color: Colors.blue)
          : null,
      onTap: () {
        selectedPrivacy.value = value;
        Get.back();
      },
    ));
  }

  // ═══════════════════════ LOGOUT ══════════════════════════════════════════

  void logout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _authService.logout();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════ CANCEL EDIT ═════════════════════════════════════

  void cancelEdit() {
    isEditing.value = false;
    selectedAvatar.value = null;
    // Restore original values
    final user = currentUser;
    if (user != null) {
      _populateFields(user);
    }
    Get.back();
  }
}