import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/user_model.dart';
import '../../../services/auth_service.dart';


class BlockedUsersController extends GetxController {
  // ═══════════════════════ OBSERVABLES ═════════════════════════════════════

  final RxList<String> blockedUserIds = <String>[].obs;
  final RxList<UserModel> blockedUsers = <UserModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    loadBlockedUsers();
  }

  // ═══════════════════════ LOAD BLOCKED USERS ══════════════════════════════

  Future<void> loadBlockedUsers() async {
    try {
      isLoading.value = true;

      // Get blocked user IDs from current user
      final user = AuthService.to.user;
      if (user?.blacklist != null) {
        blockedUserIds.value = user!.blacklist!;
      }

      // If there are blocked users, fetch their details
      if (blockedUserIds.isNotEmpty) {
        await fetchBlockedUserDetails();
      } else {
        blockedUsers.clear();
      }

    } catch (e) {
      _showError('Failed to load blocked users');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchBlockedUserDetails() async {
    try {
      // Fetch user details for each blocked user ID
      // You'll need to add this method to your ApiService
      // final response = await ApiService.to.getUsersByIds(blockedUserIds);

      // For now, create dummy data based on IDs
      blockedUsers.clear();
      for (String userId in blockedUserIds) {
        // In real implementation, fetch from API
        // final user = await ApiService.to.getUserById(userId);
        // blockedUsers.add(user);

        // Dummy data for now
        blockedUsers.add(UserModel(
          id: userId,
          name: 'User $userId',
          avatarUrl: null,
          bio: null,
          gender: null,
          county: null,
          location: null,
          email: null,
          phone: null,
        ));
      }

    } catch (e) {
      print('Error fetching blocked user details: $e');
    }
  }

  // ═══════════════════════ UNBLOCK USER ════════════════════════════════════

  Future<void> unblockUser(String userId) async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: const Color(0xFF6D4C41),
        title: const Text(
          'Unblock User',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to unblock this user?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(foregroundColor: Colors.green),
            child: const Text('Unblock'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      isLoading.value = true;

      // Call AuthService to unblock user
      final success = await AuthService.to.removeFromBlacklist(userId);

      if (success) {
        // Remove from local lists
        blockedUserIds.remove(userId);
        blockedUsers.removeWhere((user) => user.id == userId);

        _showSuccess('User unblocked successfully');

        // If no more blocked users, close the bottom sheet
        if (blockedUsers.isEmpty) {
          Get.back();
        }
      } else {
        _showError('Failed to unblock user');
      }

    } catch (e) {
      _showError('Failed to unblock user: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ BLOCK USER (for adding) ═════════════════════════

  Future<void> blockUser(String userId) async {
    try {
      isLoading.value = true;

      final success = await AuthService.to.addToBlacklist(userId);

      if (success) {
        await loadBlockedUsers();
        _showSuccess('User blocked successfully');
      } else {
        _showError('Failed to block user');
      }

    } catch (e) {
      _showError('Failed to block user');
    } finally {
      isLoading.value = false;
    }
  }

  // ═══════════════════════ REFRESH ═════════════════════════════════════════

  Future<void> refresh() async {
    await loadBlockedUsers();
  }

  // ═══════════════════════ HELPERS ═════════════════════════════════════════

  void _showSuccess(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade100,
      colorText: Colors.green.shade900,
      margin: const EdgeInsets.all(10),
      duration: const Duration(seconds: 2),
    );
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade100,
      colorText: Colors.red.shade900,
      margin: const EdgeInsets.all(10),
    );
  }
}