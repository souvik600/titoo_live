// lib/app/modules/live/controllers/live_viewer_controller.dart

import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import 'package:zego_express_engine/zego_express_engine.dart';
import '../../../data/models/live_comment_model.dart';
import '../../../data/models/live_stream_model.dart';
import '../../../services/api_service.dart';
import '../../../services/auth_service.dart';
import '../config/zego_config.dart';

class LiveViewerController extends GetxController {
  final ApiService _apiService = ApiService.to;

  // ═══════════════════════ STATE ═══════════════════════════════════════════

  final isInitialized = false.obs;
  final isConnected = false.obs;
  final isLoading = true.obs;
  final errorMessage = ''.obs;
  final isStreamEnded = false.obs;

  // Stream info
  String? liveId;
  final Rx<LiveStreamModel?> streamInfo = Rx<LiveStreamModel?>(null);
  Map<String, dynamic>? joinData;

  // User info
  late String _userID;
  late String _userName;

  // ═══════════════════════ COMMENTS ════════════════════════════════════════

  final RxList<LiveCommentModel> comments = <LiveCommentModel>[].obs;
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

  // ═══════════════════════ STATS ═══════════════════════════════════════════

  final RxInt viewerCount = 0.obs;

  // ═══════════════════════ ZEGO ════════════════════════════════════════════

  String? _roomID;
  int? _playViewID;
  Widget? playViewWidget;

  // ═══════════════════════ LIFECYCLE ═══════════════════════════════════════

  @override
  void onInit() {
    super.onInit();
    _getArguments();
    _generateUserInfo();
    _initViewer();
    _loadGifts();
  }

  @override
  void onClose() async {
    debugPrint('🧹 Cleaning up LiveViewerController...');

    _likeDebounceTimer?.cancel();
    commentController.dispose();
    commentScrollController.dispose();

    try {
      await _leaveRoom();

      if (_playViewID != null) {
        await ZegoExpressEngine.instance.destroyCanvasView(_playViewID!);
      }

      await ZegoExpressEngine.destroyEngine();
    } catch (e) {
      debugPrint('❌ Error during cleanup: $e');
    }

    super.onClose();
  }

  // ═══════════════════════ INITIALIZATION ══════════════════════════════════

  void _getArguments() {
    final args = Get.arguments;
    if (args != null && args is Map<String, dynamic>) {
      liveId = args['liveId'];

      if (args['stream'] != null) {
        if (args['stream'] is LiveStreamModel) {
          streamInfo.value = args['stream'];
        } else if (args['stream'] is Map<String, dynamic>) {
          streamInfo.value = LiveStreamModel.fromJson(args['stream']);
        }
      }

      joinData = args['joinData'];

      debugPrint('🎬 Viewer args - Live ID: $liveId');
    }
  }

  void _generateUserInfo() {
    final authUser = AuthService.to.user;
    if (authUser != null) {
      _userID = authUser.id;
      _userName = authUser.displayName ?? 'User';
    } else {
      _userID = 'viewer_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
      _userName = 'Viewer_${Random().nextInt(1000)}';
    }
    debugPrint('👤 Viewer: $_userID - $_userName');
  }

  Future<void> _initViewer() async {
    try {
      isLoading.value = true;

      // Request permissions
      await Permission.microphone.request();

      // Initialize Zego
      ZegoEngineProfile profile = ZegoEngineProfile(
        ZegoConfig.appID,
        ZegoScenario.Broadcast,
        appSign: ZegoConfig.appSign,
      );

      await ZegoExpressEngine.createEngineWithProfile(profile);
      debugPrint('✅ ZegoExpressEngine Created for Viewer');

      _setupEventHandlers();
      await _joinRoom();

      isInitialized.value = true;
    } catch (e) {
      debugPrint('❌ Error initializing viewer: $e');
      errorMessage.value = 'Failed to connect: $e';
      isLoading.value = false;
    }
  }

  void _setupEventHandlers() {
    ZegoExpressEngine.onRoomStateUpdate = (roomID, state, errorCode, extendedData) {
      debugPrint('🏠 Viewer Room State: $state, Error: $errorCode');

      if (state == ZegoRoomState.Connected) {
        isConnected.value = true;
        isLoading.value = false;
        _addSystemComment('Connected to live stream! 🎉');
      } else if (state == ZegoRoomState.Disconnected) {
        isConnected.value = false;
        if (errorCode != 0) {
          _addSystemComment('Connection lost...');
        }
      }
    };

    ZegoExpressEngine.onRoomUserUpdate = (roomID, updateType, userList) {
      debugPrint('👥 Viewer Room User Update: $updateType');

      for (var user in userList) {
        if (updateType == ZegoUpdateType.Add) {
          _addJoinComment(user.userID, user.userName);
        } else {
          _addLeaveComment(user.userName);
        }
      }
    };

    ZegoExpressEngine.onRoomStreamUpdate = (roomID, updateType, streamList, extendedData) {
      debugPrint('📺 Viewer Stream Update: $updateType, Count: ${streamList.length}');

      for (var stream in streamList) {
        if (updateType == ZegoUpdateType.Add) {
          _startPlayStream(stream.streamID);
        } else {
          _stopPlayStream();
          // Stream ended
          if (streamList.isEmpty) {
            _handleStreamEnded();
          }
        }
      }
    };

    ZegoExpressEngine.onPlayerStateUpdate = (streamID, state, errorCode, extendedData) {
      debugPrint('▶️ Player State: $state, Error: $errorCode');

      if (state == ZegoPlayerState.Playing) {
        isLoading.value = false;
      } else if (state == ZegoPlayerState.NoPlay && errorCode != 0) {
        errorMessage.value = 'Failed to play stream';
      }
    };

    ZegoExpressEngine.onRoomOnlineUserCountUpdate = (roomID, count) {
      viewerCount.value = count;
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

  // ═══════════════════════ ROOM MANAGEMENT ═════════════════════════════════

  Future<void> _joinRoom() async {
    try {
      // Use liveId as roomID, or get from stream info
      _roomID = liveId ?? streamInfo.value?.id;

      if (_roomID == null || _roomID!.isEmpty) {
        throw Exception('No room ID available');
      }

      debugPrint('🚪 Joining room: $_roomID');

      ZegoUser user = ZegoUser(_userID, _userName);
      ZegoRoomConfig roomConfig = ZegoRoomConfig.defaultConfig();
      roomConfig.isUserStatusNotify = true;

      await ZegoExpressEngine.instance.loginRoom(_roomID!, user, config: roomConfig);
      debugPrint('✅ Logged into room: $_roomID');

    } catch (e) {
      debugPrint('❌ Error joining room: $e');
      errorMessage.value = 'Failed to join: $e';
      isLoading.value = false;
      rethrow;
    }
  }

  Future<void> _leaveRoom() async {
    if (_roomID == null) return;

    try {
      // Call API to leave
      if (liveId != null) {
        try {
          await _apiService.leaveLive(liveId!);
        } catch (e) {
          debugPrint('⚠️ API leave failed: $e');
        }
      }

      // Stop playing
      await _stopPlayStream();

      // Logout room
      await ZegoExpressEngine.instance.logoutRoom(_roomID!);
      debugPrint('✅ Left room: $_roomID');

    } catch (e) {
      debugPrint('❌ Error leaving room: $e');
    }
  }

  // ═══════════════════════ STREAM PLAYBACK ═════════════════════════════════

  Future<void> _startPlayStream(String streamID) async {
    try {
      debugPrint('▶️ Starting to play stream: $streamID');

      final widget = await ZegoExpressEngine.instance.createCanvasView((viewID) {
        _playViewID = viewID;
        debugPrint('📺 Play View ID: $viewID');
      });

      if (widget == null || _playViewID == null) {
        debugPrint('❌ Failed to create canvas view');
        return;
      }

      playViewWidget = widget;
      update(['playerView']);

      await Future.delayed(const Duration(milliseconds: 200));

      ZegoCanvas playCanvas = ZegoCanvas(
        _playViewID!,
        viewMode: ZegoViewMode.AspectFill,
      );

      await ZegoExpressEngine.instance.startPlayingStream(streamID, canvas: playCanvas);
      debugPrint('✅ Playing stream: $streamID');

      isLoading.value = false;

    } catch (e) {
      debugPrint('❌ Error playing stream: $e');
      errorMessage.value = 'Failed to play stream';
    }
  }

  Future<void> _stopPlayStream() async {
    try {
      if (_playViewID != null) {
        // Stop all playing streams
        await ZegoExpressEngine.instance.stopPlayingStream(_roomID ?? '');
        playViewWidget = null;
        update(['playerView']);
      }
    } catch (e) {
      debugPrint('❌ Error stopping stream: $e');
    }
  }

  void _handleStreamEnded() {
    isStreamEnded.value = true;
    _addSystemComment('The live stream has ended');

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.white),
            SizedBox(width: 12),
            Text('Stream Ended', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'The host has ended the live stream.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Get.back(); // Close dialog
              Get.back(); // Go back to live list
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF850615),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // ═══════════════════════ GIFTS ═══════════════════════════════════════════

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

  Future<bool> sendGift(String giftId) async {
    if (liveId == null) {
      Get.snackbar('Error', 'Not connected to live');
      return false;
    }

    isSendingGift.value = true;

    try {
      final response = await _apiService.sendLiveGift(
        liveId: liveId!,
        giftId: giftId,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final gift = availableGifts.firstWhereOrNull(
              (g) => g['_id'] == giftId || g['id'] == giftId,
        );
        final giftName = gift?['name'] ?? 'Gift';

        // Broadcast gift to room
        if (_roomID != null) {
          final data = jsonEncode({
            'type': 'gift',
            'giftName': giftName,
            'giftId': giftId,
            'userName': _userName,
          });
          await ZegoExpressEngine.instance.sendBroadcastMessage(_roomID!, data);
        }

        _addGiftComment(_userName, giftName);

        Get.snackbar(
          'Gift Sent! 🎁',
          'You sent a $giftName',
          backgroundColor: Colors.green.withOpacity(0.8),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),
        );

        return true;
      } else {
        final message = response.data['message'] ?? 'Failed to send gift';
        Get.snackbar('Error', message, backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
      }
    } catch (e) {
      debugPrint('❌ Error sending gift: $e');
      Get.snackbar('Error', 'Failed to send gift', backgroundColor: Colors.red.withOpacity(0.8), colorText: Colors.white);
    } finally {
      isSendingGift.value = false;
    }

    return false;
  }

  // ═══════════════════════ COMMENTS ════════════════════════════════════════

  void _handleIncomingMessage(ZegoBroadcastMessageInfo message) {
    try {
      final data = jsonDecode(message.message);

      if (data['type'] == 'comment') {
        _addComment(LiveCommentModel(
          id: const Uuid().v4(),
          userId: message.fromUser.userID,
          userName: message.fromUser.userName,
          message: data['message'] ?? '',
          timestamp: DateTime.now(),
          type: CommentType.text,
        ));
      } else if (data['type'] == 'like') {
        _handleRemoteLike(data['count'] ?? 1);
      } else if (data['type'] == 'gift') {
        _addGiftComment(
          data['userName'] ?? message.fromUser.userName,
          data['giftName'] ?? 'Gift',
        );
      }
    } catch (e) {
      // Plain text message
      _addComment(LiveCommentModel(
        id: const Uuid().v4(),
        userId: message.fromUser.userID,
        userName: message.fromUser.userName,
        message: message.message,
        timestamp: DateTime.now(),
        type: CommentType.text,
      ));
    }
  }

  void _handleCustomCommand(ZegoUser fromUser, String command) {
    try {
      final data = jsonDecode(command);
      if (data['type'] == 'like') {
        _handleRemoteLike(data['count'] ?? 1);
      } else if (data['type'] == 'end_stream') {
        _handleStreamEnded();
      }
    } catch (e) {
      debugPrint('❌ Error handling command: $e');
    }
  }

  void _addComment(LiveCommentModel comment) {
    comments.add(comment);
    if (comments.length > 100) comments.removeAt(0);
    _scrollToBottom();
  }

  void _addJoinComment(String userId, String userName) {
    _addComment(LiveCommentModel(
      id: const Uuid().v4(),
      userId: userId,
      userName: userName,
      message: 'joined',
      timestamp: DateTime.now(),
      type: CommentType.join,
    ));
  }

  void _addLeaveComment(String userName) {
    _addComment(LiveCommentModel(
      id: const Uuid().v4(),
      userId: '',
      userName: userName,
      message: 'left',
      timestamp: DateTime.now(),
      type: CommentType.leave,
    ));
  }

  void _addSystemComment(String message) {
    _addComment(LiveCommentModel(
      id: const Uuid().v4(),
      userId: 'system',
      userName: 'System',
      message: message,
      timestamp: DateTime.now(),
      type: CommentType.system,
    ));
  }

  void _addGiftComment(String userName, String giftName) {
    _addComment(LiveCommentModel(
      id: const Uuid().v4(),
      userId: '',
      userName: userName,
      message: 'sent a $giftName 🎁',
      timestamp: DateTime.now(),
      type: CommentType.gift,
    ));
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
    if (message.isEmpty || _roomID == null) return;

    isSendingComment.value = true;

    try {
      _addComment(LiveCommentModel(
        id: const Uuid().v4(),
        userId: _userID,
        userName: _userName,
        message: message,
        timestamp: DateTime.now(),
        type: CommentType.text,
      ));

      commentController.clear();

      final data = jsonEncode({'type': 'comment', 'message': message});
      await ZegoExpressEngine.instance.sendBroadcastMessage(_roomID!, data);

      if (liveId != null) {
        await _apiService.sendLiveComment(liveId: liveId!, message: message);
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
    _likeDebounceTimer = Timer(const Duration(milliseconds: 500), _sendPendingLikes);
  }

  void _sendPendingLikes() async {
    if (_pendingLikes <= 0 || _roomID == null) return;

    final likesToSend = _pendingLikes;
    _pendingLikes = 0;
    totalLikes.value += likesToSend;

    try {
      final data = jsonEncode({'type': 'like', 'count': likesToSend});
      await ZegoExpressEngine.instance.sendCustomCommand(_roomID!, data, []);

      if (liveId != null) {
        await _apiService.likeLive(liveId!);
      }
    } catch (e) {
      debugPrint('❌ Error sending likes: $e');
    }
  }

  void _handleRemoteLike(int count) {
    totalLikes.value += count;
    for (int i = 0; i < min(count, 5); i++) {
      Future.delayed(Duration(milliseconds: i * 100), () => _addFloatingLike());
    }
  }

  void _addFloatingLike() {
    final like = LikeAnimation(
      id: const Uuid().v4(),
      startX: Random().nextDouble() * 60 - 30,
      color: [Colors.red, Colors.pink, Colors.purple, Colors.orange, Colors.yellow][Random().nextInt(5)],
    );
    floatingLikes.add(like);
    Future.delayed(const Duration(milliseconds: 2000), () {
      floatingLikes.removeWhere((l) => l.id == like.id);
    });
  }

  // ═══════════════════════ ACTIONS ═════════════════════════════════════════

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
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (availableGifts.isEmpty) {
                return const Center(
                  child: Text('No gifts available', style: TextStyle(color: Colors.white70)),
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
                  final giftId = gift['_id'] ?? gift['id'] ?? '';
                  final name = gift['name'] ?? 'Gift';
                  final cost = gift['cost'] ?? 0;
                  final icon = gift['icon'] ?? '';

                  return GestureDetector(
                    onTap: () async {
                      Get.back();
                      await sendGift(giftId);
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
                            Image.network(icon, width: 36, height: 36,
                              errorBuilder: (_, __, ___) => const Icon(Icons.card_giftcard, color: Colors.amber, size: 36),
                            )
                          else
                            const Icon(Icons.card_giftcard, color: Colors.amber, size: 36),
                          const SizedBox(height: 4),
                          Text(name, style: const TextStyle(color: Colors.white, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.monetization_on, color: Colors.amber, size: 12),
                              const SizedBox(width: 2),
                              Text('$cost', style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Future<void> leaveLive() async {
    await _leaveRoom();
    Get.back();
  }

  Future<bool> onWillPop() async {
    await leaveLive();
    return false;
  }
}

class LikeAnimation {
  final String id;
  final double startX;
  final Color color;
  LikeAnimation({required this.id, this.startX = 0, this.color = Colors.red});
}