import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/live_stream_model.dart';
import '../../../services/api_service.dart';

class LiveTabController extends GetxController {
  final ApiService _apiService = ApiService.to;


  final RxList<LiveStreamModel> liveStreams = <LiveStreamModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool hasMore = true.obs;
  final RxBool endpointAvailable = true.obs;

  // Pagination
  int _currentPage = 1;
  final int _limit = 20;

  // Filter
  final RxString selectedFilter = 'all'.obs;
  final RxString selectedCountry = ''.obs;


  @override
  void onInit() {
    super.onInit();
    fetchLiveStreams();
  }
  Future<void> fetchLiveStreams({bool refresh = false}) async {
    if (isLoading.value && !refresh) return;

    if (refresh) {
      _currentPage = 1;
      hasMore.value = true;
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }

    hasError.value = false;
    errorMessage.value = '';

    try {
      // Determine type filter
      String? typeFilter;
      if (selectedFilter.value == 'video') {
        typeFilter = 'video';
      } else if (selectedFilter.value == 'audio') {
        typeFilter = 'audio';
      }

      final response = await _apiService.getLiveStreams(
        page: _currentPage,
        limit: _limit,
        type: typeFilter,
        country: selectedCountry.value.isNotEmpty ? selectedCountry.value : null,
      );

      debugPrint('📡 Live streams response: ${response.statusCode}');
      debugPrint('📡 Response data type: ${response.data.runtimeType}');

      if (response.statusCode == 200) {
        final data = response.data;
        List<LiveStreamModel> streams = [];

        // Handle different response formats
        if (data is Map<String, dynamic>) {
          // Check for lives array
          if (data['lives'] != null && data['lives'] is List) {
            streams = (data['lives'] as List)
                .map((e) => LiveStreamModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
          // Check for streams array
          else if (data['streams'] != null && data['streams'] is List) {
            streams = (data['streams'] as List)
                .map((e) => LiveStreamModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
          // Check for data array
          else if (data['data'] != null && data['data'] is List) {
            streams = (data['data'] as List)
                .map((e) => LiveStreamModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
          // Check for results array
          else if (data['results'] != null && data['results'] is List) {
            streams = (data['results'] as List)
                .map((e) => LiveStreamModel.fromJson(e as Map<String, dynamic>))
                .toList();
          }
        }
        // Direct array response
        else if (data is List) {
          streams = data
              .map((e) => LiveStreamModel.fromJson(e as Map<String, dynamic>))
              .toList();
        }

        if (refresh || _currentPage == 1) {
          liveStreams.value = streams;
        } else {
          liveStreams.addAll(streams);
        }

        // Check if there are more items
        hasMore.value = streams.length >= _limit;
        _currentPage++;

        debugPrint('✅ Fetched ${streams.length} live streams');
      } else if (response.statusCode == 404) {
        // Endpoint doesn't exist
        endpointAvailable.value = false;
        debugPrint('⚠️ Live streams endpoint not available (404)');

        if (refresh || _currentPage == 1) {
          liveStreams.clear();
        }
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch live streams');
      }
    } catch (e) {
      debugPrint('❌ Error fetching live streams: $e');
      hasError.value = true;

      // Parse error message
      String error = e.toString();
      if (error.contains('404')) {
        errorMessage.value = 'Live streams feature not available yet';
        endpointAvailable.value = false;
      } else if (error.contains('SocketException') || error.contains('connection')) {
        errorMessage.value = 'No internet connection';
      } else {
        errorMessage.value = 'Failed to load live streams';
      }

      if (refresh || _currentPage == 1) {
        liveStreams.clear();
      }
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }


  Future<void> loadMore() async {
    if (!hasMore.value || isLoading.value || !endpointAvailable.value) return;
    await fetchLiveStreams();
  }

  Future<void> refresh() async {
    endpointAvailable.value = true; // Reset and try again
    await fetchLiveStreams(refresh: true);
  }

  void setFilter(String filter) {
    if (selectedFilter.value != filter) {
      selectedFilter.value = filter;
      fetchLiveStreams(refresh: true);
    }
  }

  void setCountryFilter(String country) {
    if (selectedCountry.value != country) {
      selectedCountry.value = country;
      fetchLiveStreams(refresh: true);
    }
  }

  void clearFilters() {
    selectedFilter.value = 'all';
    selectedCountry.value = '';
    fetchLiveStreams(refresh: true);
  }


  Future<void> joinLive(LiveStreamModel stream) async {
    try {
      debugPrint('🎬 Joining live: ${stream.id}');

      final response = await _apiService.joinLive(stream.id);

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Joined live successfully');

        // Navigate to viewer screen
        Get.toNamed(
          '/live/viewer',
          arguments: {
            'liveId': stream.id,
            'stream': stream,
            'joinData': response.data,
          },
        );
      } else {
        final message = response.data['message'] ?? 'Failed to join live';
        Get.snackbar(
          'Error',
          message,
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('❌ Error joining live: $e');
      Get.snackbar(
        'Error',
        'Failed to join live stream',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    }
  }


  bool get isEmpty => liveStreams.isEmpty && !isLoading.value;
  bool get hasStreams => liveStreams.isNotEmpty;
  int get streamCount => liveStreams.length;
}