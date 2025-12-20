import 'dart:async';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

class LiveController extends GetxController {
  // --- STATE ---
  final isInitialized = false.obs;
  final isLive = false.obs;
  final isMuted = false.obs;
  final isCameraOff = false.obs;
  final isBeautyEnabled = false.obs;
  final liveTitle = ''.obs;
  final selectedSeats = 4.obs;
  final selectedLiveMode = 'Live'.obs;
  final viewerCount = 0.obs;
  final remoteUsers = <int>[].obs;
  final isLoading = false.obs;

  // --- AGORA ENGINE ---
  late RtcEngine _engine;
  RtcEngine get engine => _engine;

  // Replace with your Agora App ID
  static const String _agoraAppId = 'd34b325e546141f3a203c4873436d8d2';

  // Track if we're in the middle of a transition
  bool _isTransitioning = false;

  @override
  void onInit() {
    super.onInit();
    _initAgora();
  }

  Future<void> _initAgora() async {
    try {
      // Request and check permissions
      final micStatus = await Permission.microphone.request();
      final cameraStatus = await Permission.camera.request();

      if (micStatus != PermissionStatus.granted ||
          cameraStatus != PermissionStatus.granted) {
        Get.snackbar(
          'Permission Required',
          'Please grant camera and microphone permissions',
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
        return;
      }

      // Create engine
      _engine = createAgoraRtcEngine();

      // Initialize
      await _engine.initialize(const RtcEngineContext(
        appId: _agoraAppId,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ));

      debugPrint('✅ Agora Engine Initialized');

      // Set up event handlers
      _engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            debugPrint('✅ Successfully joined channel: ${connection.channelId}');
            isLive.value = true;
            isLoading.value = false;
            _isTransitioning = false;
          },
          onLeaveChannel: (connection, stats) {
            debugPrint('📤 Left channel');
            isLive.value = false;
            remoteUsers.clear();
            viewerCount.value = 0;
            _isTransitioning = false;
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            debugPrint('👤 User joined: $remoteUid');
            if (!remoteUsers.contains(remoteUid)) {
              remoteUsers.add(remoteUid);
              viewerCount.value = remoteUsers.length;
            }
          },
          onUserOffline: (connection, remoteUid, reason) {
            debugPrint('👋 User offline: $remoteUid');
            remoteUsers.remove(remoteUid);
            viewerCount.value = remoteUsers.length;
          },
          onError: (err, msg) {
            debugPrint('❌ Agora Error: $err, Message: $msg');

            // Only show error snackbar for critical errors
            if (err != ErrorCodeType.errOk) {
              Get.snackbar(
                'Error',
                'Live stream error: $msg',
                backgroundColor: Colors.red.withValues(alpha: 0.8),
                colorText: Colors.white,
              );
            }
            isLoading.value = false;
            _isTransitioning = false;
          },
        ),
      );

      // Configure video encoder
      await _engine.setVideoEncoderConfiguration(
        const VideoEncoderConfiguration(
          dimensions: VideoDimensions(width: 720, height: 1280),
          frameRate: 30,
          bitrate: 0,
          orientationMode: OrientationMode.orientationModeAdaptive,
        ),
      );

      // Enable video
      await _engine.enableVideo();

      // Set client role to broadcaster
      await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

      // ✅ FIX: Add delay before starting preview to prevent frame errors
      await Future.delayed(const Duration(milliseconds: 500));

      // Start preview
      await _engine.startPreview();

      isInitialized.value = true;
      debugPrint('✅ Agora fully initialized and preview started');

    } catch (e) {
      debugPrint('❌ Error initializing Agora: $e');
      Get.snackbar(
        'Initialization Error',
        'Failed to initialize camera: $e',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> goLive() async {
    // Prevent multiple simultaneous calls
    if (_isTransitioning || isLoading.value) {
      debugPrint('⚠️ Transition already in progress');
      return;
    }

    if (liveTitle.value.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a live title',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    if (!isInitialized.value) {
      Get.snackbar(
        'Error',
        'Camera not initialized yet. Please wait...',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    _isTransitioning = true;
    isLoading.value = true;

    try {
      debugPrint('🚀 Starting live stream...');
      debugPrint('📱 Live Mode: ${selectedLiveMode.value}');

      // ✅ CRITICAL FIX: Stop preview before joining to prevent frame sync errors
      await _engine.stopPreview();
      debugPrint('⏸️ Preview stopped');

      // Wait for preview to fully stop
      await Future.delayed(const Duration(milliseconds: 300));

      // Configure based on live mode
      if (selectedLiveMode.value == 'Audio Live') {
        debugPrint('🎵 Audio-only mode');
        await _engine.enableLocalVideo(false);
        await _engine.enableLocalAudio(true);
      } else {
        debugPrint('🎥 Video mode');
        await _engine.enableLocalVideo(true);
        await _engine.enableLocalAudio(true);
      }

      // Generate channel name
      String channelName = liveTitle.value
          .replaceAll(' ', '_')
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9_]'), '');

      if (channelName.isEmpty) {
        channelName = 'live_${DateTime.now().millisecondsSinceEpoch}';
      }

      debugPrint('📺 Channel Name: $channelName');

      // Join channel with proper options
      final options = ChannelMediaOptions(
        autoSubscribeVideo: true,
        autoSubscribeAudio: true,
        publishCameraTrack: selectedLiveMode.value != 'Audio Live',
        publishMicrophoneTrack: true,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      );

      debugPrint('🔗 Joining channel...');

      await _engine.joinChannel(
        token: '',
        channelId: channelName,
        uid: 0,
        options: options,
      );

      debugPrint('✅ Join channel request sent');

      // ✅ CRITICAL FIX: Restart preview after joining with delay
      await Future.delayed(const Duration(milliseconds: 300));

      if (selectedLiveMode.value != 'Audio Live') {
        await _engine.startPreview();
        debugPrint('▶️ Preview restarted');
      }

    } catch (e, stackTrace) {
      debugPrint('❌ Error going live: $e');
      debugPrint('Stack trace: $stackTrace');

      isLoading.value = false;
      isLive.value = false;
      _isTransitioning = false;

      // Try to restart preview on error
      try {
        await _engine.startPreview();
      } catch (previewError) {
        debugPrint('❌ Failed to restart preview: $previewError');
      }

      Get.snackbar(
        'Error',
        'Failed to start live stream: ${e.toString()}',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    }
  }

  Future<void> endLive() async {
    if (_isTransitioning) {
      debugPrint('⚠️ Transition already in progress');
      return;
    }

    _isTransitioning = true;

    try {
      debugPrint('🛑 Ending live stream...');

      // Leave channel
      await _engine.leaveChannel();

      // ✅ FIX: Add delay before restarting preview to prevent frame errors
      await Future.delayed(const Duration(milliseconds: 500));

      isLive.value = false;
      remoteUsers.clear();
      viewerCount.value = 0;

      // Re-enable video if it was disabled
      await _engine.enableLocalVideo(true);

      // Restart preview for next session
      await _engine.startPreview();
      debugPrint('▶️ Preview restarted for next session');

      debugPrint('✅ Live ended');

    } catch (e) {
      debugPrint('❌ Error ending live: $e');
    } finally {
      _isTransitioning = false;
    }
  }

  // --- UI ACTIONS ---
  void setLiveMode(String mode) {
    selectedLiveMode.value = mode;
    debugPrint('🎥 Live mode set to: $mode');
  }

  void setSeatCount(int count) {
    selectedSeats.value = count;
    debugPrint('💺 Seat count set to: $count');
  }

  void setLiveTitle(String title) {
    liveTitle.value = title;
  }

  Future<void> toggleBeauty() async {
    try {
      isBeautyEnabled.value = !isBeautyEnabled.value;

      await _engine.setBeautyEffectOptions(
        enabled: isBeautyEnabled.value,
        options: const BeautyOptions(
          lighteningContrastLevel: LighteningContrastLevel.lighteningContrastNormal,
          lighteningLevel: 0.7,
          smoothnessLevel: 0.5,
          rednessLevel: 0.1,
          sharpnessLevel: 0.3,
        ),
      );

      Get.snackbar(
        'Beauty Filter',
        isBeautyEnabled.value ? 'Enabled' : 'Disabled',
        backgroundColor: Colors.black.withValues(alpha: 0.7),
        colorText: Colors.white,
        duration: const Duration(seconds: 1),
      );
    } catch (e) {
      debugPrint('❌ Beauty filter error: $e');
    }
  }

  Future<void> flipCamera() async {
    try {
      await _engine.switchCamera();
      debugPrint('📷 Camera flipped');
    } catch (e) {
      debugPrint('❌ Error flipping camera: $e');
    }
  }

  Future<void> toggleMute() async {
    try {
      isMuted.value = !isMuted.value;
      await _engine.muteLocalAudioStream(isMuted.value);
      debugPrint('🎤 Mute: ${isMuted.value}');
    } catch (e) {
      debugPrint('❌ Error toggling mute: $e');
    }
  }

  Future<void> toggleCamera() async {
    try {
      isCameraOff.value = !isCameraOff.value;
      await _engine.enableLocalVideo(!isCameraOff.value);
      debugPrint('📹 Camera: ${!isCameraOff.value}');
    } catch (e) {
      debugPrint('❌ Error toggling camera: $e');
    }
  }

  Future<bool> onWillPop() async {
    if (isLive.value) {
      final result = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text(
            'End Live?',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to end your live stream?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Cancel', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () async {
                await endLive();
                Get.back(result: true);
              },
              child: const Text('End Live', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      return result ?? false;
    }
    return true;
  }

  @override
  void onClose() async {
    debugPrint('🧹 Cleaning up LiveController...');

    try {
      // Stop everything properly
      if (isLive.value) {
        await _engine.leaveChannel();
      }

      await _engine.stopPreview();
      await Future.delayed(const Duration(milliseconds: 200));
      await _engine.release();

      debugPrint('✅ Cleanup completed');
    } catch (e) {
      debugPrint('❌ Error during cleanup: $e');
    }

    super.onClose();
  }
}