import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../services/api_service.dart';

class UserProfileController extends GetxController {
  final ApiService _apiService = Get.find<ApiService>();

  // ═══════════════════════ OBSERVABLES ═════════════════════════════════════

  final RxBool isLoading = false.obs;
  final Rx<UserModel?> user = Rx<UserModel?>(null);
  final RxString errorMessage = ''.obs;

  // ═══════════════════════ GETTERS ═════════════════════════════════════════

  String get userId => Get.arguments?['userId'] ?? '';

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    if (userId.isNotEmpty) {
      fetchUserProfile();
    }
  }

  // ═══════════════════════ FETCH PROFILE ═══════════════════════════════════

  Future<void> fetchUserProfile() async {
    if (userId.isEmpty) {
      errorMessage.value = 'Invalid user ID';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await _apiService.getUserProfile(userId);

      if (response.statusCode == 200) {
        final data = response.data;
        final userData = data['user'] ?? data;
        user.value = UserModel.fromJson(userData);
      } else {
        errorMessage.value = 'Failed to load profile';
      }
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      errorMessage.value = 'Error loading profile';

      // Load dummy data for testing
      _loadDummyUser();
    } finally {
      isLoading.value = false;
    }
  }

  void _loadDummyUser() {
    user.value = UserModel(
      id: userId,
      name: 'Test User',
      bio: 'This is a test bio for the user profile.',
      avatarUrl: 'https://picsum.photos/200/200?random=user',
      countryCode: 'KE',
      country: 'Kenya',
      followers: 1250,
      following: 380,
      coins: 5000,
      diamonds: 150,
      isVerified: true,
    );
  }

  // ═══════════════════════ ACTIONS ═════════════════════════════════════════

  void followUser() {
    // Implement follow/unfollow logic
    Get.snackbar('Follow', 'Following ${user.value?.name}');
  }

  void sendGift() {
    // Navigate to gift sending screen
    Get.snackbar('Gift', 'Send gift to ${user.value?.name}');
  }

  void sendMessage() {
    // Navigate to chat
    Get.snackbar('Message', 'Chat with ${user.value?.name}');
  }

  void reportUser() {
    Get.dialog(
      AlertDialog(
        title: const Text('Report User'),
        content: const Text('Are you sure you want to report this user?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Reported', 'User has been reported');
            },
            child: const Text('Report', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void blockUser() {
    Get.dialog(
      AlertDialog(
        title: const Text('Block User'),
        content: const Text('Are you sure you want to block this user?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Blocked', 'User has been blocked');
              Get.back(); // Close profile
            },
            child: const Text('Block', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}