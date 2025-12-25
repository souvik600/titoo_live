// lib/app/modules/live/views/live_streaming_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../data/models/live_comment_model.dart';
import '../controllers/live_controller.dart';
import '../widgets/floating_hearts_widget.dart';

class LiveStreamingView extends StatelessWidget {
  final LiveController controller;

  const LiveStreamingView({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera Preview / Stream View
        _buildStreamView(),

        // Gradient overlays
        _buildGradientOverlays(),

        // Top Bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _buildTopBar(),
        ),

        // Floating Hearts
        Positioned(
          right: 16.w,
          bottom: 150.h,
          child: FloatingHeartsWidget(controller: controller),
        ),

        // Comments Section
        Positioned(
          left: 0,
          right: 80.w,
          bottom: 80.h,
          child: _buildCommentsSection(),
        ),

        // Bottom Controls
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _buildBottomBar(),
        ),

        // Gift sending indicator
        Obx(() {
          if (controller.isSendingGift.value) {
            return _buildGiftSendingOverlay();
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildStreamView() {
    return GetBuilder<LiveController>(
      id: 'preview',
      builder: (ctrl) {
        if (ctrl.previewViewWidget != null) {
          return ctrl.previewViewWidget!;
        }
        return Container(
          color: Colors.black,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
        );
      },
    );
  }

  Widget _buildGradientOverlays() {
    return Column(
      children: [
        // Top gradient
        Container(
          height: 150.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.7),
                Colors.transparent,
              ],
            ),
          ),
        ),
        const Spacer(),
        // Bottom gradient
        Container(
          height: 250.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withValues(alpha: 0.8),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        child: Row(
          children: [
            // Host info
            _buildHostInfo(),
            const Spacer(),
            // Live stats
            _buildLiveStats(),
            SizedBox(width: 12.w),
            // Close button
            _buildCloseButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHostInfo() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          CircleAvatar(
            radius: 18.r,
            backgroundColor: const Color(0xFF850615),
            child: Icon(
              Icons.person,
              color: Colors.white,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 8.w),
          // Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // LIVE badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.sensors,
                          color: Colors.white,
                          size: 10.sp,
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 6.w),
                  // Duration
                  Obx(() => Text(
                    controller.formattedDuration,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11.sp,
                    ),
                  )),
                ],
              ),
              SizedBox(height: 2.h),
              // Title
              Obx(() => SizedBox(
                width: 100.w,
                child: Text(
                  controller.liveTitle.value,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiveStats() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Viewers
          Icon(
            Icons.visibility,
            color: Colors.white70,
            size: 14.sp,
          ),
          SizedBox(width: 4.w),
          Obx(() => Text(
            '${controller.viewerCount.value}',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          )),
          SizedBox(width: 12.w),
          // Likes
          Icon(
            Icons.favorite,
            color: Colors.red,
            size: 14.sp,
          ),
          SizedBox(width: 4.w),
          Obx(() => Text(
            _formatCount(controller.totalLikes.value),
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildCloseButton() {
    return GestureDetector(
      onTap: () => _showEndLiveDialog(),
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.8),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.close,
          color: Colors.white,
          size: 20.sp,
        ),
      ),
    );
  }

  void _showEndLiveDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.amber,
              size: 24.sp,
            ),
            SizedBox(width: 8.w),
            Text(
              'End Live?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to end your live stream?',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 16.h),
            // Stats preview
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    Icons.timer,
                    controller.formattedDuration,
                    'Duration',
                  ),
                  _buildStatItem(
                    Icons.visibility,
                    '${controller.viewerCount.value}',
                    'Viewers',
                  ),
                  _buildStatItem(
                    Icons.favorite,
                    '${controller.totalLikes.value}',
                    'Likes',
                  ),
                ],
              )),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Continue Live',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 14.sp,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              await controller.endLive();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'End Live',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18.sp),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white60,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildCommentsSection() {
    return Container(
      height: 200.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Obx(() {
        if (controller.comments.isEmpty) {
          return Center(
            child: Text(
              'No comments yet',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 14.sp,
              ),
            ),
          );
        }

        return ListView.builder(
          controller: controller.commentScrollController,
          itemCount: controller.comments.length,
          padding: EdgeInsets.zero,
          itemBuilder: (context, index) {
            return _buildCommentItem(controller.comments[index]);
          },
        );
      }),
    );
  }

  Widget _buildCommentItem(LiveCommentModel comment) {
    Color? backgroundColor;
    Color textColor = Colors.white;

    switch (comment.type) {
      case CommentType.join:
        backgroundColor = Colors.green.withValues(alpha: 0.3);
        break;
      case CommentType.leave:
        backgroundColor = Colors.orange.withValues(alpha: 0.3);
        break;
      case CommentType.system:
        backgroundColor = Colors.blue.withValues(alpha: 0.3);
        break;
      case CommentType.gift:
        backgroundColor = Colors.amber.withValues(alpha: 0.3);
        break;
      default:
        backgroundColor = Colors.black.withValues(alpha: 0.4);
    }

    return Container(
      margin: EdgeInsets.only(bottom: 6.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            radius: 14.r,
            backgroundColor: _getAvatarColor(comment.userName),
            child: Text(
              comment.userName.isNotEmpty ? comment.userName[0].toUpperCase() : '?',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.userName,
                      style: TextStyle(
                        color: comment.isHost ? const Color(0xFFFF6B6B) : Colors.amber,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (comment.isHost) ...[
                      SizedBox(width: 4.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: const Color(0xFF850615),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          'HOST',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  comment.message,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getAvatarColor(String name) {
    final colors = [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.blue,
      Colors.teal,
      Colors.green,
      Colors.orange,
    ];
    return colors[name.hashCode % colors.length];
  }

  Widget _buildBottomBar() {
    return SafeArea(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Row(
          children: [
            // Comment input
            Expanded(child: _buildCommentInput()),
            SizedBox(width: 12.w),
            // Control buttons
            _buildControlButton(
              icon: controller.isMuted.value ? Icons.mic_off : Icons.mic,
              color: controller.isMuted.value ? Colors.red : Colors.white,
              onTap: controller.toggleMute,
            ),
            SizedBox(width: 8.w),
            _buildControlButton(
              icon: controller.isCameraOff.value
                  ? Icons.videocam_off
                  : Icons.videocam,
              color: controller.isCameraOff.value ? Colors.red : Colors.white,
              onTap: controller.toggleCamera,
            ),
            SizedBox(width: 8.w),
            _buildControlButton(
              icon: Icons.flip_camera_ios,
              onTap: controller.flipCamera,
            ),
            SizedBox(width: 8.w),
            _buildControlButton(
              icon: Icons.card_giftcard,
              color: Colors.amber,
              onTap: controller.showGiftBottomSheet,
            ),
            SizedBox(width: 8.w),
            // Like button
            _buildLikeButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      height: 44.h,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.commentController,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
              ),
              decoration: InputDecoration(
                hintText: 'Say something...',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 14.sp,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 16.w),
              ),
              onSubmitted: (_) => controller.sendComment(),
            ),
          ),
          // Send button
          Obx(() => GestureDetector(
            onTap: controller.isSendingComment.value
                ? null
                : controller.sendComment,
            child: Container(
              width: 36.w,
              height: 36.h,
              margin: EdgeInsets.only(right: 4.w),
              decoration: BoxDecoration(
                color: const Color(0xFF850615),
                shape: BoxShape.circle,
              ),
              child: controller.isSendingComment.value
                  ? Padding(
                padding: EdgeInsets.all(10.w),
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
                  : Icon(
                Icons.send,
                color: Colors.white,
                size: 16.sp,
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    Color color = Colors.white,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40.w,
        height: 40.h,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: color,
          size: 20.sp,
        ),
      ),
    );
  }

  Widget _buildLikeButton() {
    return GestureDetector(
      onTap: controller.sendLike,
      child: Container(
        width: 44.w,
        height: 44.h,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.red.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.favorite,
          color: Colors.white,
          size: 22.sp,
        ),
      ),
    );
  }

  Widget _buildGiftSendingOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: Colors.amber),
              SizedBox(height: 16.h),
              Text(
                'Sending gift...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}