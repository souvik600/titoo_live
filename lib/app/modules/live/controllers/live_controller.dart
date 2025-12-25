// lib/app/modules/live/controllers/live_controller.dart

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:zego_express_engine/zego_express_engine.dart';
import '../../../data/models/live_comment_model.dart';
import '../../../data/models/live_stats_model.dart';
import '../../../services/api_service.dart';
import '../../../services/auth_service.dart';
import '../../../services/storage_service.dart';
import '../config/zego_config.dart';
import '../widgets/live_summary_dialog.dart';

class LiveController extends GetxController {
  // ═══════════════════════ SERVICES ════════════════════════════════════════

  final ApiService _apiService = ApiService.to;
  final StorageService _storageService = StorageService.to;

  // ═══════════════════════ STATE ═══════════════════════════════════════════

  final isInitialized = false.obs;
  final isLive = false.obs;
  final isMuted = false.obs;
  final isCameraOff = false.obs;
  final isBeautyEnabled = false.obs;
  final liveTitle = ''.obs;
  final selectedSeats = 4.obs;
  final selectedLiveMode = 'Live'.obs;
  final viewerCount = 0.obs;
  final remoteUsers = <String>[].obs;
  final isLoading = false.obs;
  final isFrontCamera = true.obs;
  final errorMessage = ''.obs;

  // ═══════════════════════ API LIVE DATA ═══════════════════════════════════

  String? _apiLiveId;
  final Rx<Map<String, dynamic>?> currentLiveData = Rx<Map<String, dynamic>?>(null);

  // ═══════════════════════ COMMENTS ════════════════════════════════════════

  final RxList<LiveCommentModel> comments = <LiveCommentModel>[].obs;
  final RxBool isCommentFieldFocused = false.obs;
  final TextEditingController commentController = TextEditingController();
  final ScrollController commentScrollController = ScrollController();
  final RxBool isSendingComment = false.obs;

  // ═══════════════════════ LIKES ═══════════════════════════════════════════

  final RxInt totalLikes = 0.obs;
  final RxList<LikeAnimation> floatingLikes = <LikeAnimation>[].obs;
  Timer? _likeDebounceTimer;
  int _pendingLikes = 0;

  // ═══════════════════════ GIFTS ═══════════════════════════════════════════

  final RxList<Map<String, dynamic>> availableGifts = <Map<String, dynamic>>[].obs;
  final RxBool isSendingGift = false.obs;

  // ═══════════════════════ TIMER ═══════════════════════════════════════════

  final Rx<Duration> liveDuration = Duration.zero.obs;
  Timer? _liveTimer;
  DateTime? _liveStartTime;

  // ═══════════════════════ STATS ═══════════════════════════════════════════

  final Rx<LiveStatsModel> liveStats = LiveStatsModel().obs;
  int _peakViewers = 0;

  // ═══════════════════════ ZEGO ════════════════════════════════════════════

  String? _roomID;
  String? _streamID;
  late String _userID;
  late String _userName;

  int? _previewViewID;
  Widget? previewViewWidget;

  final remoteViewWidgets = <String, Widget>{}.obs;
  bool _isTransitioning = false;

  // ═══════════════════════ GETTERS ═════════════════════════════════════════

  String? get apiLiveId => _apiLiveId;
  String? get roomID => _roomID;

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    _validateAndInit();
    _loadGifts();
  }

  @override
  void onClose() async {
    debugPrint('🧹 Cleaning up LiveController...');

    _liveTimer?.cancel();
    _likeDebounceTimer?.cancel();
    commentController.dispose();
    commentScrollController.dispose();

    try {
      if (isLive.value) {
        await _endLiveOnApi();
        await ZegoExpressEngine.instance.stopPublishingStream();
        if (_roomID != null) {
          await ZegoExpressEngine.instance.logoutRoom(_roomID!);
        }
      }

      await ZegoExpressEngine.instance.stopPreview();

      if (_previewViewID != null) {
        await ZegoExpressEngine.instance.destroyCanvasView(_previewViewID!);
      }

      await Future.delayed(const Duration(milliseconds: 200));
      await ZegoExpressEngine.destroyEngine();

      debugPrint('✅ Cleanup completed');
    } catch (e) {
      debugPrint('❌ Error during cleanup: $e');
    }

    super.onClose();
  }

  // ═══════════════════════ INITIALIZATION ══════════════════════════════════

  Future<void> _validateAndInit() async {
    try {
      ZegoConfig.validateConfig();
      _generateUserInfo();
      await _initZego();
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint('❌ Configuration Error: $e');

      Get.snackbar(
        'Configuration Error',
        e.toString(),
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
        duration: const Duration(seconds: 5),
      );
    }
  }

  void _generateUserInfo() {
    final authUser = AuthService.to.user;
    if (authUser != null) {
      _userID = authUser.id;
      _userName = authUser.displayName ?? 'User';
    } else {
      _userID = 'user_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
      _userName = 'Broadcaster_${Random().nextInt(1000)}';
    }
    debugPrint('👤 User ID: $_userID, Name: $_userName');
  }

  Future<void> _initZego() async {
    try {
      final micStatus = await Permission.microphone.request();
      final cameraStatus = await Permission.camera.request();

      if (micStatus != PermissionStatus.granted ||
          cameraStatus != PermissionStatus.granted) {
        Get.snackbar(
          'Permission Required',
          'Please grant camera and microphone permissions',
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return;
      }

      debugPrint('🔧 Initializing ZegoCloud...');

      ZegoEngineProfile profile = ZegoEngineProfile(
        ZegoConfig.appID,
        ZegoScenario.Broadcast,
        appSign: ZegoConfig.appSign,
      );

      await ZegoExpressEngine.createEngineWithProfile(profile);
      debugPrint('✅ ZegoExpressEngine Created');

      _setupEventHandlers();

      await ZegoExpressEngine.instance.setVideoConfig(
        ZegoVideoConfig.preset(ZegoVideoConfigPreset.Preset720P),
      );

      await ZegoExpressEngine.instance.enableHardwareEncoder(true);
      await _startPreview();

      isInitialized.value = true;
      debugPrint('✅ Zego fully initialized');
    } catch (e) {
      debugPrint('❌ Error initializing Zego: $e');
      errorMessage.value = 'Failed to initialize: $e';
    }
  }

  void _setupEventHandlers() {
    ZegoExpressEngine.onRoomStateUpdate = (roomID, state, errorCode, extendedData) {
      debugPrint('🏠 Room State: $state, Error: $errorCode');

      if (state == ZegoRoomState.Connected) {
        debugPrint('✅ Connected to room: $roomID');
        isLive.value = true;
        isLoading.value = false;
        _isTransitioning = false;
        _startLiveTimer();
      } else if (state == ZegoRoomState.Disconnected) {
        debugPrint('📤 Disconnected from room');
        if (errorCode != 0) {
          _addSystemComment('Connection lost. Reconnecting...');
        }
      }
    };

    ZegoExpressEngine.onRoomUserUpdate = (roomID, updateType, userList) {
      debugPrint('👥 User Update: $updateType, Count: ${userList.length}');

      for (var user in userList) {
        if (updateType == ZegoUpdateType.Add) {
          if (!remoteUsers.contains(user.userID)) {
            remoteUsers.add(user.userID);
            _addJoinComment(user.userID, user.userName);
          }
        } else {
          remoteUsers.remove(user.userID);
          _addLeaveComment(user.userName);
        }
      }

      viewerCount.value = remoteUsers.length;
      if (viewerCount.value > _peakViewers) {
        _peakViewers = viewerCount.value;
      }
    };

    ZegoExpressEngine.onRoomStreamUpdate = (roomID, updateType, streamList, extendedData) {
      debugPrint('📺 Stream Update: $updateType');

      for (var stream in streamList) {
        if (updateType == ZegoUpdateType.Add) {
          _startPlayStream(stream.streamID);
        } else {
          _stopPlayStream(stream.streamID);
        }
      }
    };

    ZegoExpressEngine.onPublisherStateUpdate = (streamID, state, errorCode, extendedData) {
      debugPrint('📡 Publisher State: $state, Error: $errorCode');

      if (state == ZegoPublisherState.Publishing) {
        isLoading.value = false;
      } else if (state == ZegoPublisherState.NoPublish && errorCode != 0) {
        Get.snackbar('Publish Error', 'Failed to publish. Error: $errorCode');
        isLoading.value = false;
        _isTransitioning = false;
      }
    };

    ZegoExpressEngine.onRoomOnlineUserCountUpdate = (roomID, count) {
      viewerCount.value = count > 0 ? count - 1 : 0;
      if (viewerCount.value > _peakViewers) {
        _peakViewers = viewerCount.value;
      }
    };

    ZegoExpressEngine.onIMRecvBroadcastMessage = (roomID, messageList) {
      for (var message in messageList) {
        _handleIncomingMessage(message);
      }
    };

    ZegoExpressEngine.onIMRecvCustomCommand = (roomID, fromUser, command) {
      _handleCustomCommand(fromUser, command);
    };
  }

  // ═══════════════════════ LOAD GIFTS ══════════════════════════════════════

  Future<void> _loadGifts() async {
    try {
      final response = await _apiService.getGifts();

      if (response.statusCode == 200) {
        final data = response.data;
        if (data['gifts'] != null) {
          availableGifts.value = List<Map<String, dynamic>>.from(data['gifts']);
        } else if (data is List) {
          availableGifts.value = List<Map<String, dynamic>>.from(data);
        }
        debugPrint('✅ Loaded ${availableGifts.length} gifts');
      }
    } catch (e) {
      debugPrint('❌ Error loading gifts: $e');
    }
  }

  // ═══════════════════════ PREVIEW ═════════════════════════════════════════

  Future<void> _startPreview() async {
    try {
      final widget = await ZegoExpressEngine.instance.createCanvasView((viewID) {
        _previewViewID = viewID;
        debugPrint('📷 Preview View ID created: $viewID');
      });

      if (widget != null) {
        previewViewWidget = widget;
        update(['preview']);
      }

      await Future.delayed(const Duration(milliseconds: 300));

      if (_previewViewID != null) {
        ZegoCanvas previewCanvas = ZegoCanvas(
          _previewViewID!,
          viewMode: ZegoViewMode.AspectFill,
        );

        await ZegoExpressEngine.instance.startPreview(canvas: previewCanvas);
        debugPrint('▶️ Preview started');
      }
    } catch (e) {
      debugPrint('❌ Error starting preview: $e');
    }
  }

  Future<void> _startPlayStream(String streamID) async {
    try {
      int? viewID;

      final widget = await ZegoExpressEngine.instance.createCanvasView((id) {
        viewID = id;
      });

      if (widget == null || viewID == null) return;

      ZegoCanvas playCanvas = ZegoCanvas(
        viewID!,
        viewMode: ZegoViewMode.AspectFill,
      );

      await ZegoExpressEngine.instance.startPlayingStream(streamID, canvas: playCanvas);

      remoteViewWidgets[streamID] = widget;
      update(['remoteViews']);
    } catch (e) {
      debugPrint('❌ Error playing stream $streamID: $e');
    }
  }

  Future<void> _stopPlayStream(String streamID) async {
    try {
      await ZegoExpressEngine.instance.stopPlayingStream(streamID);
      remoteViewWidgets.remove(streamID);
      update(['remoteViews']);
    } catch (e) {
      debugPrint('❌ Error stopping stream $streamID: $e');
    }
  }

  // ═══════════════════════ GO LIVE ═════════════════════════════════════════

  Future<void> goLive() async {
    if (_isTransitioning || isLoading.value) return;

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
        'Camera not initialized yet',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return;
    }

    _isTransitioning = true;
    isLoading.value = true;

    try {
      // Step 1: Try to end any existing live first
      await _tryEndExistingLive();

      // Step 2: Start live on API
      final apiSuccess = await _startLiveOnApi();

      if (!apiSuccess) {
        isLoading.value = false;
        _isTransitioning = false;
        return;
      }

      // Step 3: Setup Zego room
      _roomID = _apiLiveId ?? liveTitle.value
          .replaceAll(' ', '_')
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9_]'), '');

      if (_roomID!.isEmpty) {
        _roomID = 'live_${DateTime.now().millisecondsSinceEpoch}';
      }

      _streamID = '${_roomID}_${_userID}_stream';

      if (selectedLiveMode.value == 'Audio Live') {
        await ZegoExpressEngine.instance.enableCamera(false);
      } else {
        await ZegoExpressEngine.instance.enableCamera(true);
      }

      await ZegoExpressEngine.instance.muteMicrophone(false);

      ZegoUser user = ZegoUser(_userID, _userName);
      ZegoRoomConfig roomConfig = ZegoRoomConfig.defaultConfig();
      roomConfig.isUserStatusNotify = true;

      await ZegoExpressEngine.instance.loginRoom(_roomID!, user, config: roomConfig);
      await Future.delayed(const Duration(milliseconds: 500));
      await ZegoExpressEngine.instance.startPublishingStream(_streamID!);

      // Clear previous data
      comments.clear();
      totalLikes.value = 0;
      _peakViewers = 0;

      // Add welcome message
      _addSystemComment('Welcome to ${liveTitle.value}! 🎉');

      debugPrint('✅ Live started successfully');
      debugPrint('   API Live ID: $_apiLiveId');
      debugPrint('   Room ID: $_roomID');
      debugPrint('   Stream ID: $_streamID');

    } catch (e) {
      debugPrint('❌ Error going live: $e');

      await _endLiveOnApi();

      isLoading.value = false;
      isLive.value = false;
      _isTransitioning = false;

      Get.snackbar(
        'Error',
        'Failed to start live stream',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    }
  }

  /// Try to end any existing live before starting new one
  Future<void> _tryEndExistingLive() async {
    try {
      // Check if we have a stored live ID
      final storedLiveId = _storageService.getActiveLiveId();

      if (storedLiveId != null) {
        debugPrint('🔍 Found stored live ID: $storedLiveId, trying to end it...');

        final success = await _apiService.tryStopLive(storedLiveId);

        if (success) {
          debugPrint('✅ Successfully ended stored live');
        } else {
          debugPrint('⚠️ Could not end stored live (might already be ended)');
        }

        // Remove stored ID regardless
        await _storageService.removeActiveLiveId();
      }
    } catch (e) {
      debugPrint('⚠️ Error trying to end existing live: $e');
      // Continue anyway - the live might have ended already
    }
  }

  /// Start live on API with retry logic
  Future<bool> _startLiveOnApi() async {
    try {
      final type = selectedLiveMode.value == 'Audio Live' ? 'audio' : 'video';

      debugPrint('📡 Starting live on API...');
      debugPrint('   Type: $type');
      debugPrint('   Title: ${liveTitle.value}');

      final response = await _apiService.startLive(
        type: type,
        title: liveTitle.value,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        _apiLiveId = data['live']?['_id'] ??
            data['live']?['id'] ??
            data['liveId'] ??
            data['_id'] ??
            data['id'];

        currentLiveData.value = data['live'] ?? data;

        // Store the live ID locally
        if (_apiLiveId != null) {
          await _storageService.saveActiveLiveId(_apiLiveId!);
        }

        debugPrint('✅ Live started on API. Live ID: $_apiLiveId');
        return true;
      } else {
        final message = response.data['message'] ?? 'Failed to start live';

        // Check if it's the "already have active live" error
        if (_isAlreadyActiveLiveError(message)) {
          debugPrint('⚠️ Already have active live, showing dialog...');
          await _showAlreadyActiveLiveDialog();
          return false;
        }

        debugPrint('❌ API Error: $message');
        Get.snackbar(
          'Error',
          message,
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error starting live on API: $e');

      if (_isAlreadyActiveLiveError(e.toString())) {
        await _showAlreadyActiveLiveDialog();
        return false;
      }

      Get.snackbar(
        'Error',
        'Failed to connect to server',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return false;
    }
  }

  bool _isAlreadyActiveLiveError(String message) {
    final lowerMessage = message.toLowerCase();
    return lowerMessage.contains('already have an active live') ||
        lowerMessage.contains('active live') ||
        lowerMessage.contains('already have active');
  }

  /// Show dialog when user already has an active live
  Future<void> _showAlreadyActiveLiveDialog() async {
    final result = await Get.dialog<String>(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Active Live Session',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'You have an active live session that wasn\'t properly ended.',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tap "End & Retry" to end the previous session and try again.',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: 'cancel'),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white60),
            ),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: 'retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
            ),
            child: const Text('End & Retry'),
          ),
        ],
      ),
      barrierDismissible: false,
    );

    if (result == 'retry') {
      await _forceEndAndRetry();
    }
  }

  /// Force end all lives and retry
  Future<void> _forceEndAndRetry() async {
    try {
      isLoading.value = true;

      // Try to end stored live
      final storedLiveId = _storageService.getActiveLiveId();
      if (storedLiveId != null) {
        debugPrint('🛑 Ending stored live: $storedLiveId');
        await _apiService.tryStopLive(storedLiveId);
        await _storageService.removeActiveLiveId();
      }

      // Wait a moment for the server to process
      await Future.delayed(const Duration(seconds: 1));

      // Try starting again
      final success = await _startLiveOnApi();

      if (success) {
        // Continue with Zego setup
        await _continueWithZegoSetup();
      } else {
        isLoading.value = false;
        _isTransitioning = false;
      }
    } catch (e) {
      debugPrint('❌ Error in force end and retry: $e');
      isLoading.value = false;
      _isTransitioning = false;

      Get.snackbar(
        'Error',
        'Failed to end previous session. Please try again.',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    }
  }

  /// Continue with Zego setup after API success
  Future<void> _continueWithZegoSetup() async {
    try {
      _roomID = _apiLiveId ?? liveTitle.value
          .replaceAll(' ', '_')
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9_]'), '');

      if (_roomID!.isEmpty) {
        _roomID = 'live_${DateTime.now().millisecondsSinceEpoch}';
      }

      _streamID = '${_roomID}_${_userID}_stream';

      if (selectedLiveMode.value == 'Audio Live') {
        await ZegoExpressEngine.instance.enableCamera(false);
      } else {
        await ZegoExpressEngine.instance.enableCamera(true);
      }

      await ZegoExpressEngine.instance.muteMicrophone(false);

      ZegoUser user = ZegoUser(_userID, _userName);
      ZegoRoomConfig roomConfig = ZegoRoomConfig.defaultConfig();
      roomConfig.isUserStatusNotify = true;

      await ZegoExpressEngine.instance.loginRoom(_roomID!, user, config: roomConfig);
      await Future.delayed(const Duration(milliseconds: 500));
      await ZegoExpressEngine.instance.startPublishingStream(_streamID!);

      comments.clear();
      totalLikes.value = 0;
      _peakViewers = 0;

      _addSystemComment('Welcome to ${liveTitle.value}! 🎉');

    } catch (e) {
      debugPrint('❌ Error in Zego setup: $e');
      await _endLiveOnApi();

      isLoading.value = false;
      isLive.value = false;
      _isTransitioning = false;

      Get.snackbar(
        'Error',
        'Failed to start live stream',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
    }
  }

  // ═══════════════════════ END LIVE ════════════════════════════════════════

  Future<void> endLive() async {
    if (_isTransitioning) return;

    _isTransitioning = true;

    try {
      _stopLiveTimer();

      await ZegoExpressEngine.instance.stopPublishingStream();

      if (_roomID != null) {
        await ZegoExpressEngine.instance.logoutRoom(_roomID!);
      }

      for (var streamID in remoteViewWidgets.keys.toList()) {
        await _stopPlayStream(streamID);
      }

      await _endLiveOnApi();

      liveStats.value = LiveStatsModel(
        totalViews: viewerCount.value + remoteUsers.length,
        peakViewers: _peakViewers,
        totalLikes: totalLikes.value,
        totalComments: comments.where((c) => c.type == CommentType.text).length,
        duration: liveDuration.value,
      );

      isLive.value = false;
      remoteUsers.clear();
      viewerCount.value = 0;
      _roomID = null;
      _streamID = null;

      await ZegoExpressEngine.instance.enableCamera(true);

      if (_previewViewID != null) {
        ZegoCanvas previewCanvas = ZegoCanvas(
          _previewViewID!,
          viewMode: ZegoViewMode.AspectFill,
        );
        await ZegoExpressEngine.instance.startPreview(canvas: previewCanvas);
      }

      _showLiveSummary();

    } catch (e) {
      debugPrint('❌ Error ending live: $e');
    } finally {
      _isTransitioning = false;
    }
  }

  Future<void> _endLiveOnApi() async {
    if (_apiLiveId == null) {
      debugPrint('⚠️ No API live ID to stop');
      return;
    }

    try {
      debugPrint('📡 Stopping live on API. Live ID: $_apiLiveId');

      final response = await _apiService.stopLive(_apiLiveId!);

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Live stopped on API');
      } else {
        debugPrint('⚠️ API stop live response: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error stopping live on API: $e');
    } finally {
      // Always remove stored ID and clear local state
      await _storageService.removeActiveLiveId();
      _apiLiveId = null;
      currentLiveData.value = null;
    }
  }

  // ═══════════════════════ TIMER ═══════════════════════════════════════════

  void _startLiveTimer() {
    _liveStartTime = DateTime.now();
    liveDuration.value = Duration.zero;

    _liveTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_liveStartTime != null) {
        liveDuration.value = DateTime.now().difference(_liveStartTime!);
      }
    });
  }

  void _stopLiveTimer() {
    _liveTimer?.cancel();
    _liveTimer = null;
  }

  String get formattedDuration {
    final hours = liveDuration.value.inHours;
    final minutes = liveDuration.value.inMinutes.remainder(60);
    final seconds = liveDuration.value.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // ═══════════════════════ COMMENTS ════════════════════════════════════════

  void _handleIncomingMessage(ZegoBroadcastMessageInfo message) {
    try {
      final data = jsonDecode(message.message);

      if (data['type'] == 'comment') {
        final comment = LiveCommentModel(
          id: const Uuid().v4(),
          userId: message.fromUser.userID,
          userName: message.fromUser.userName,
          message: data['message'] ?? '',
          timestamp: DateTime.now(),
          type: CommentType.text,
        );
        _addComment(comment);
      } else if (data['type'] == 'like') {
        _handleRemoteLike(
          message.fromUser.userID,
          message.fromUser.userName,
          data['count'] ?? 1,
        );
      } else if (data['type'] == 'gift') {
        _addGiftComment(message.fromUser.userName, data['giftName'] ?? 'Gift');
      }
    } catch (e) {
      final comment = LiveCommentModel(
        id: const Uuid().v4(),
        userId: message.fromUser.userID,
        userName: message.fromUser.userName,
        message: message.message,
        timestamp: DateTime.now(),
        type: CommentType.text,
      );
      _addComment(comment);
    }
  }

  void _handleCustomCommand(ZegoUser fromUser, String command) {
    try {
      final data = jsonDecode(command);

      if (data['type'] == 'like') {
        _handleRemoteLike(
          fromUser.userID,
          fromUser.userName,
          data['count'] ?? 1,
        );
      } else if (data['type'] == 'gift') {
        _addGiftComment(fromUser.userName, data['giftName'] ?? 'Gift');
      }
    } catch (e) {
      debugPrint('❌ Error handling custom command: $e');
    }
  }

  void _addComment(LiveCommentModel comment) {
    comments.add(comment);

    if (comments.length > 100) {
      comments.removeAt(0);
    }

    _scrollToBottom();
  }

  void _addJoinComment(String userId, String userName) {
    final comment = LiveCommentModel(
      id: const Uuid().v4(),
      userId: userId,
      userName: userName,
      message: 'joined the live',
      timestamp: DateTime.now(),
      type: CommentType.join,
    );
    _addComment(comment);
  }

  void _addLeaveComment(String userName) {
    final comment = LiveCommentModel(
      id: const Uuid().v4(),
      userId: '',
      userName: userName,
      message: 'left the live',
      timestamp: DateTime.now(),
      type: CommentType.leave,
    );
    _addComment(comment);
  }

  void _addSystemComment(String message) {
    final comment = LiveCommentModel(
      id: const Uuid().v4(),
      userId: 'system',
      userName: 'System',
      message: message,
      timestamp: DateTime.now(),
      type: CommentType.system,
    );
    _addComment(comment);
  }

  void _addGiftComment(String userName, String giftName) {
    final comment = LiveCommentModel(
      id: const Uuid().v4(),
      userId: '',
      userName: userName,
      message: 'sent a $giftName 🎁',
      timestamp: DateTime.now(),
      type: CommentType.gift,
    );
    _addComment(comment);
  }

  void _handleRemoteLike(String userId, String userName, int count) {
    totalLikes.value += count;

    for (int i = 0; i < min(count, 5); i++) {
      Future.delayed(Duration(milliseconds: i * 100), () {
        _addFloatingLike();
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (commentScrollController.hasClients) {
        commentScrollController.animateTo(
          commentScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> sendComment() async {
    final message = commentController.text.trim();

    if (message.isEmpty) return;
    if (_roomID == null) return;

    isSendingComment.value = true;

    try {
      final comment = LiveCommentModel(
        id: const Uuid().v4(),
        userId: _userID,
        userName: _userName,
        message: message,
        timestamp: DateTime.now(),
        type: CommentType.text,
        isHost: true,
      );
      _addComment(comment);

      commentController.clear();

      final data = jsonEncode({
        'type': 'comment',
        'message': message,
        'user_id': _userID,
        'user_name': _userName,
      });

      await ZegoExpressEngine.instance.sendBroadcastMessage(_roomID!, data);

      if (_apiLiveId != null) {
        await _apiService.sendLiveComment(liveId: _apiLiveId!, message: message);
      }

    } catch (e) {
      debugPrint('❌ Error sending comment: $e');
    } finally {
      isSendingComment.value = false;
    }
  }

  // ═══════════════════════ LIKES ═══════════════════════════════════════════

  void sendLike() {
    _addFloatingLike();
    HapticFeedback.lightImpact();

    _pendingLikes++;

    _likeDebounceTimer?.cancel();
    _likeDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      _sendPendingLikes();
    });
  }

  void _sendPendingLikes() async {
    if (_pendingLikes <= 0 || _roomID == null) return;

    final likesToSend = _pendingLikes;
    _pendingLikes = 0;

    totalLikes.value += likesToSend;

    try {
      final data = jsonEncode({
        'type': 'like',
        'count': likesToSend,
      });

      await ZegoExpressEngine.instance.sendCustomCommand(_roomID!, data, []);

      if (_apiLiveId != null) {
        await _apiService.likeLive(_apiLiveId!);
      }

    } catch (e) {
      debugPrint('❌ Error sending likes: $e');
    }
  }

  void _addFloatingLike() {
    final like = LikeAnimation(
      id: const Uuid().v4(),
      startX: Random().nextDouble() * 60 - 30,
      color: _getRandomLikeColor(),
    );

    floatingLikes.add(like);

    Future.delayed(const Duration(milliseconds: 2000), () {
      floatingLikes.removeWhere((l) => l.id == like.id);
    });
  }

  Color _getRandomLikeColor() {
    final colors = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.orange,
      Colors.yellow,
      Colors.cyan,
    ];
    return colors[Random().nextInt(colors.length)];
  }

  // ═══════════════════════ SHARE ═══════════════════════════════════════════

  Future<void> shareLive() async {
    if (_roomID == null) return;

    try {
      final shareLink = 'https://yourapp.com/live/${_apiLiveId ?? _roomID}';
      final shareText = '🔴 LIVE NOW!\n\n'
          '${liveTitle.value}\n'
          'by $_userName\n\n'
          'Join now: $shareLink';

      await Share.share(shareText, subject: 'Join my live stream!');

      if (_apiLiveId != null) {
        await _apiService.shareLive(_apiLiveId!);
      }

    } catch (e) {
      debugPrint('❌ Error sharing: $e');
    }
  }

  void copyLiveLink() {
    if (_roomID == null) return;

    final shareLink = 'https://yourapp.com/live/${_apiLiveId ?? _roomID}';
    Clipboard.setData(ClipboardData(text: shareLink));

    if (_apiLiveId != null) {
      _apiService.shareLive(_apiLiveId!);
    }

    Get.snackbar(
      'Copied!',
      'Live link copied to clipboard',
      backgroundColor: Colors.green.withValues(alpha: 0.8),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  // ═══════════════════════ GIFT ════════════════════════════════════════════

  Future<bool> sendGiftToHost(String giftId) async {
    if (_apiLiveId == null) {
      Get.snackbar('Error', 'Not in a live session');
      return false;
    }

    isSendingGift.value = true;

    try {
      final response = await _apiService.sendLiveGift(
        liveId: _apiLiveId!,
        giftId: giftId,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final gift = availableGifts.firstWhereOrNull(
              (g) => g['_id'] == giftId || g['id'] == giftId,
        );
        final giftName = gift?['name'] ?? 'Gift';

        _addGiftComment(_userName, giftName);

        Get.snackbar(
          'Gift Sent! 🎁',
          'You sent a $giftName',
          backgroundColor: Colors.green.withValues(alpha: 0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        return true;
      } else {
        final message = response.data['message'] ?? 'Failed to send gift';
        Get.snackbar(
          'Error',
          message,
          backgroundColor: Colors.red.withValues(alpha: 0.8),
          colorText: Colors.white,
        );
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error sending gift: $e');
      Get.snackbar(
        'Error',
        'Failed to send gift',
        backgroundColor: Colors.red.withValues(alpha: 0.8),
        colorText: Colors.white,
      );
      return false;
    } finally {
      isSendingGift.value = false;
    }
  }

  void showGiftBottomSheet() {
    Get.bottomSheet(
      _buildGiftBottomSheet(),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Widget _buildGiftBottomSheet() {
    return Container(
      height: Get.height * 0.5,
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Send a Gift 🎁',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (availableGifts.isEmpty) {
                return const Center(
                  child: Text(
                    'No gifts available',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: availableGifts.length,
                itemBuilder: (context, index) {
                  final gift = availableGifts[index];
                  return _buildGiftItem(gift);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftItem(Map<String, dynamic> gift) {
    final giftId = gift['_id'] ?? gift['id'] ?? '';
    final name = gift['name'] ?? 'Gift';
    final cost = gift['cost'] ?? 0;
    final icon = gift['icon'] ?? '';

    return GestureDetector(
      onTap: () async {
        Get.back();
        await sendGiftToHost(giftId);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[700]!),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon.isNotEmpty)
              Image.network(
                icon,
                width: 40,
                height: 40,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.card_giftcard,
                  color: Colors.amber,
                  size: 40,
                ),
              )
            else
              const Icon(Icons.card_giftcard, color: Colors.amber, size: 40),
            const SizedBox(height: 4),
            Text(
              name,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 12),
                const SizedBox(width: 2),
                Text(
                  '$cost',
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════ CONTROLS ════════════════════════════════════════

  void setLiveMode(String mode) {
    selectedLiveMode.value = mode;
  }

  void setSeatCount(int count) {
    selectedSeats.value = count;
  }

  void setLiveTitle(String title) {
    liveTitle.value = title;
  }

  Future<void> toggleBeauty() async {
    try {
      isBeautyEnabled.value = !isBeautyEnabled.value;

      if (isBeautyEnabled.value) {
        await ZegoExpressEngine.instance.enableEffectsBeauty(true);
        ZegoEffectsBeautyParam beautyParam = ZegoEffectsBeautyParam(50, 30, 50, 30);
        await ZegoExpressEngine.instance.setEffectsBeautyParam(beautyParam);
      } else {
        await ZegoExpressEngine.instance.enableEffectsBeauty(false);
      }
    } catch (e) {
      debugPrint('❌ Beauty filter error: $e');
      isBeautyEnabled.value = false;
    }
  }

  Future<void> flipCamera() async {
    try {
      isFrontCamera.value = !isFrontCamera.value;
      await ZegoExpressEngine.instance.useFrontCamera(isFrontCamera.value);
    } catch (e) {
      debugPrint('❌ Error flipping camera: $e');
    }
  }

  Future<void> toggleMute() async {
    try {
      isMuted.value = !isMuted.value;
      await ZegoExpressEngine.instance.muteMicrophone(isMuted.value);
    } catch (e) {
      debugPrint('❌ Error toggling mute: $e');
    }
  }

  Future<void> toggleCamera() async {
    try {
      isCameraOff.value = !isCameraOff.value;
      await ZegoExpressEngine.instance.enableCamera(!isCameraOff.value);
    } catch (e) {
      debugPrint('❌ Error toggling camera: $e');
    }
  }

  // ═══════════════════════ DIALOGS ═════════════════════════════════════════

  void _showLiveSummary() {
    Get.dialog(
      LiveSummaryDialog(stats: liveStats.value),
      barrierDismissible: false,
    );
  }

  Future<bool> onWillPop() async {
    if (isLive.value) {
      final result = await Get.dialog<bool>(
        AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
}

class LikeAnimation {
  final String id;
  final double startX;
  final Color color;

  LikeAnimation({
    required this.id,
    this.startX = 0,
    this.color = Colors.red,
  });
}