// lib/app/modules/live/views/live_viewer_view.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../data/models/live_comment_model.dart';
import '../controllers/live_viewer_controller.dart';

class LiveViewerView extends StatelessWidget {
  const LiveViewerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LiveViewerController>();

    return WillPopScope(
      onWillPop: controller.onWillPop,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Obx(() {
          if (controller.isLoading.value && !controller.isConnected.value) {
            return _buildLoadingState();
          }

          if (controller.errorMessage.value.isNotEmpty && !controller.isConnected.value) {
            return _buildErrorState(controller);
          }

          return _buildViewerUI(controller);
        }),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Color(0xFF850615)),
          SizedBox(height: 20.h),
          Text(
            'Connecting to live stream...',
            style: TextStyle(color: Colors.white, fontSize: 16.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(LiveViewerController controller) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.red[400], size: 64.sp),
            SizedBox(height: 16.h),
            Text(
              'Connection Failed',
              style: TextStyle(color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 14.sp),
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF850615)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewerUI(LiveViewerController controller) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Video Player
        _buildVideoPlayer(controller),

        // Gradient overlays
        _buildGradients(),

        // Top bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _buildTopBar(controller),
        ),

        // Stream ended overlay
        Obx(() {
          if (controller.isStreamEnded.value) {
            return _buildStreamEndedOverlay();
          }
          return const SizedBox.shrink();
        }),

        // Floating hearts
        Positioned(
          right: 16.w,
          bottom: 140.h,
          child: _buildFloatingHearts(controller),
        ),

        // Comments
        Positioned(
          left: 0,
          right: 80.w,
          bottom: 80.h,
          child: _buildCommentsSection(controller),
        ),

        // Bottom bar
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _buildBottomBar(controller),
        ),

        // Loading overlay
        Obx(() {
          if (controller.isLoading.value && controller.isConnected.value) {
            return Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildVideoPlayer(LiveViewerController controller) {
    return GetBuilder<LiveViewerController>(
      id: 'playerView',
      builder: (ctrl) {
        if (ctrl.playViewWidget != null) {
          return ctrl.playViewWidget!;
        }

        return Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.live_tv, color: Colors.white24, size: 80.sp),
                SizedBox(height: 16.h),
                Text(
                  'Waiting for stream...',
                  style: TextStyle(color: Colors.white54, fontSize: 16.sp),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGradients() {
    return Column(
      children: [
        Container(
          height: 120.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
            ),
          ),
        ),
        const Spacer(),
        Container(
          height: 200.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStreamEndedOverlay() {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.stop_circle_outlined, color: Colors.white54, size: 80.sp),
            SizedBox(height: 16.h),
            Text(
              'Stream Ended',
              style: TextStyle(color: Colors.white, fontSize: 24.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            Text(
              'The host has ended the live stream',
              style: TextStyle(color: Colors.white70, fontSize: 14.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(LiveViewerController controller) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            // Host info
            _buildHostInfo(controller),
            const Spacer(),
            // Stats
            _buildStats(controller),
            SizedBox(width: 12.w),
            // Close button
            GestureDetector(
              onTap: () => controller.leaveLive(),
              child: Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.white, size: 22.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHostInfo(LiveViewerController controller) {
    return Obx(() {
      final stream = controller.streamInfo.value;

      return Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(25.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 18.r,
              backgroundColor: const Color(0xFF850615),
              backgroundImage: stream?.hostAvatar != null ? NetworkImage(stream!.hostAvatar!) : null,
              child: stream?.hostAvatar == null
                  ? Text(
                (stream?.hostName ?? 'H')[0].toUpperCase(),
                style: TextStyle(color: Colors.white, fontSize: 14.sp, fontWeight: FontWeight.bold),
              )
                  : null,
            ),
            SizedBox(width: 10.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.sensors, color: Colors.white, size: 10.sp),
                          SizedBox(width: 3.w),
                          Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 9.sp, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  stream?.hostName ?? 'Host',
                  style: TextStyle(color: Colors.white, fontSize: 13.sp, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildStats(LiveViewerController controller) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.visibility, color: Colors.white70, size: 14.sp),
          SizedBox(width: 4.w),
          Obx(() => Text(
            '${controller.viewerCount.value}',
            style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w500),
          )),
          SizedBox(width: 12.w),
          Icon(Icons.favorite, color: Colors.red, size: 14.sp),
          SizedBox(width: 4.w),
          Obx(() => Text(
            '${controller.totalLikes.value}',
            style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.w500),
          )),
        ],
      ),
    );
  }

  Widget _buildFloatingHearts(LiveViewerController controller) {
    return SizedBox(
      width: 60.w,
      height: 250.h,
      child: Obx(() => Stack(
        clipBehavior: Clip.none,
        children: controller.floatingLikes.map((like) {
          return _FloatingHeart(key: ValueKey(like.id), startX: like.startX, color: like.color);
        }).toList(),
      )),
    );
  }

  Widget _buildCommentsSection(LiveViewerController controller) {
    return SizedBox(
      height: 180.h,
      child: ShaderMask(
        shaderCallback: (Rect bounds) {
          return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.white, Colors.white],
            stops: const [0.0, 0.2, 1.0],
          ).createShader(bounds);
        },
        blendMode: BlendMode.dstIn,
        child: Obx(() {
          if (controller.comments.isEmpty) {
            return Center(
              child: Text(
                'No comments yet',
                style: TextStyle(color: Colors.white38, fontSize: 14.sp),
              ),
            );
          }

          return ListView.builder(
            controller: controller.commentScrollController,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            itemCount: controller.comments.length,
            itemBuilder: (context, index) {
              final comment = controller.comments[index];
              return _buildCommentItem(comment);
            },
          );
        }),
      ),
    );
  }

  Widget _buildCommentItem(LiveCommentModel comment) {
    Color bgColor;
    switch (comment.type) {
      case CommentType.join:
        bgColor = Colors.green.withValues(alpha: 0.3);
        break;
      case CommentType.leave:
        bgColor = Colors.grey.withValues(alpha: 0.3);
        break;
      case CommentType.system:
        bgColor = Colors.amber.withValues(alpha: 0.3);
        break;
      case CommentType.gift:
        bgColor = Colors.purple.withValues(alpha: 0.4);
        break;
      default:
        bgColor = Colors.black.withValues(alpha: 0.5);
    }

    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 12.r,
            backgroundColor: _getAvatarColor(comment.userName),
            child: Text(
              comment.userName.isNotEmpty ? comment.userName[0].toUpperCase() : '?',
              style: TextStyle(color: Colors.white, fontSize: 10.sp, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${comment.userName} ',
                    style: TextStyle(
                      color: comment.type == CommentType.gift ? Colors.amber : Colors.white70,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(
                    text: comment.message,
                    style: TextStyle(color: Colors.white, fontSize: 13.sp),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getAvatarColor(String name) {
    final colors = [Colors.red, Colors.pink, Colors.purple, Colors.indigo, Colors.blue, Colors.teal, Colors.green, Colors.orange];
    return colors[name.hashCode.abs() % colors.length];
  }

  Widget _buildBottomBar(LiveViewerController controller) {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        child: Row(
          children: [
            // Comment input
            Expanded(child: _buildCommentInput(controller)),
            SizedBox(width: 10.w),
            // Gift button
            GestureDetector(
              onTap: controller.showGiftBottomSheet,
              child: Container(
                width: 44.w,
                height: 44.h,
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.amber, width: 1.5),
                ),
                child: Icon(Icons.card_giftcard, color: Colors.amber, size: 22.sp),
              ),
            ),
            SizedBox(width: 8.w),
            // Like button
            GestureDetector(
              onTap: controller.sendLike,
              child: Container(
                width: 44.w,
                height: 44.h,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)]),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: Colors.red.withValues(alpha: 0.4), blurRadius: 8)],
                ),
                child: Icon(Icons.favorite, color: Colors.white, size: 22.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput(LiveViewerController controller) {
    return Container(
      height: 44.h,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.commentController,
              style: TextStyle(color: Colors.white, fontSize: 14.sp),
              decoration: InputDecoration(
                hintText: 'Say something...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14.sp),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              ),
              onSubmitted: (_) => controller.sendComment(),
            ),
          ),
          Obx(() => GestureDetector(
            onTap: controller.isSendingComment.value ? null : controller.sendComment,
            child: Container(
              width: 36.w,
              height: 36.h,
              margin: EdgeInsets.only(right: 4.w),
              decoration: const BoxDecoration(
                color: Color(0xFF850615),
                shape: BoxShape.circle,
              ),
              child: controller.isSendingComment.value
                  ? Padding(
                padding: EdgeInsets.all(10.w),
                child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
                  : Icon(Icons.send, color: Colors.white, size: 16.sp),
            ),
          )),
        ],
      ),
    );
  }
}

class _FloatingHeart extends StatefulWidget {
  final double startX;
  final Color color;

  const _FloatingHeart({super.key, this.startX = 0, this.color = Colors.red});

  @override
  State<_FloatingHeart> createState() => _FloatingHeartState();
}

class _FloatingHeartState extends State<_FloatingHeart> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _position;
  late Animation<double> _scale;
  late Animation<double> _horizontal;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);

    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.6, 1.0, curve: Curves.easeOut)),
    );

    _position = Tween<double>(begin: 0, end: -220).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.5, end: 1.2), weight: 20),
      TweenSequenceItem(tween: Tween<double>(begin: 1.2, end: 1.0), weight: 10),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 0.8), weight: 70),
    ]).animate(_controller);

    _horizontal = Tween<double>(
      begin: 0,
      end: (Random().nextDouble() - 0.5) * 40,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          bottom: -_position.value,
          left: 25.w + widget.startX + _horizontal.value,
          child: Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: _scale.value,
              child: Icon(Icons.favorite, color: widget.color, size: 28.sp),
            ),
          ),
        );
      },
    );
  }
}