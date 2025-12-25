// lib/modules/explore/controllers/explore_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/routes/app_routes.dart';
import '../../../data/models/live_stream_model.dart';
import '../../../routes/app_pages.dart';

class ExploreController extends GetxController {
  // ═══════════════════════ STATE ═══════════════════════════════════════════

  final RxList<LiveStreamModel> liveStreams = <LiveStreamModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString selectedCategory = 'All'.obs;

  final List<String> categories = [
    'All',
    'Gaming',
    'Music',
    'Talk Show',
    'Cooking',
    'Fitness',
    'Education',
  ];

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    fetchLiveStreams();
  }

  // ═══════════════════════ API METHODS ═════════════════════════════════════

  Future<void> fetchLiveStreams() async {
    isLoading.value = true;

    try {
      // TODO: Replace with your actual API call
      // Example: final response = await ApiService.getLiveStreams();

      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay

      // Mock data - Replace with actual API response
     // liveStreams.value = _getMockLiveStreams();

      debugPrint('✅ Fetched ${liveStreams.length} live streams');
    } catch (e) {
      debugPrint('❌ Error fetching live streams: $e');
      Get.snackbar(
        'Error',
        'Failed to load live streams',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshLiveStreams() async {
    isRefreshing.value = true;
    await fetchLiveStreams();
    isRefreshing.value = false;
  }

  // ═══════════════════════ NAVIGATION ══════════════════════════════════════

  void joinLiveStream(LiveStreamModel stream) {
    // Navigate to live viewer screen
    // Get.toNamed(
    //   AppRoutes.LIVE_VIEWER, // Create this route
    //   arguments: {
    //     'roomId': stream.roomId,
    //     'streamId': stream.streamId,
    //     'hostName': stream.userName,
    //     'title': stream.title,
    //   },
    // );
  }



  void filterByCategory(String category) {
    selectedCategory.value = category;
    // TODO: Filter streams by category
  }

  // ═══════════════════════ MOCK DATA ═══════════════════════════════════════

}