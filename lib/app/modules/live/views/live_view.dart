import 'dart:ui';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/live_controller.dart';

class LiveView extends StatelessWidget {
  const LiveView({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize controller
    final controller = Get.put(LiveController());

    return WillPopScope(
      onWillPop: controller.onWillPop,
      child: Scaffold(
        body: Obx(() {
          if (controller.isLive.value) {
            return _LiveStreamingView(controller: controller);
          } else {
            return _PreLiveView(controller: controller);
          }
        }),
      ),
    );
  }
}

// ==================== PRE-LIVE VIEW ====================
class _PreLiveView extends StatelessWidget {
  final LiveController controller;

  const _PreLiveView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera Preview - IMPROVED with RepaintBoundary and Key
        Obx(() {
          if (controller.isInitialized.value) {
            return Container(
              color: Colors.black,
              child: RepaintBoundary(
                child: AgoraVideoView(
                  key: const ValueKey('preview_camera'),
                  controller: VideoViewController(
                    rtcEngine: controller.engine,
                    canvas: const VideoCanvas(
                      uid: 0,
                      renderMode: RenderModeType.renderModeHidden,
                      sourceType: VideoSourceType.videoSourceCamera,
                    ),
                  ),
                ),
              ),
            );
          } else {
            return Container(
              color: Colors.black,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            );
          }
        }),

        // Blur effect overlay
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            color: Colors.black.withValues(alpha: 0.25),
          ),
        ),

        // Main UI - FIXED
        SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.vertical,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      _buildTopBar(context),
                      SizedBox(height: 10.h),
                      _buildCameraFlipButton(),
                      SizedBox(height: 200.h),
                      _buildSeatSelection(),
                      SizedBox(height: 20.h),
                      _buildBeautyAndGoLiveRow(context),
                      SizedBox(height: 20.h),
                      _buildLiveModeOptions(),
                      SizedBox(height: 30.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Loading Overlay
        Obx(() {
          if (controller.isLoading.value) {
            return Container(
              color: Colors.black.withValues(alpha: 0.5),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 16),
                    Text(
                      'Starting live stream...',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          // Thumbnail - Static Icon
          Container(
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF8C0B1A), Color(0xFF8B1524)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.videocam,
              color: Colors.white,
              size: 30.sp,
            ),
          ),
          SizedBox(width: 12.w),
          // Text field
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Live Title',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4.h),
                TextField(
                  onChanged: controller.setLiveTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.sp,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Type room title...',
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 15.sp,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          // Close button
          IconButton(
            icon: Icon(Icons.close, color: Colors.white, size: 24.sp),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraFlipButton() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: controller.flipCamera,
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(
            Icons.flip_camera_ios,
            color: Colors.white,
            size: 28.sp,
          ),
        ),
      ),
    );
  }

  Widget _buildSeatSelection() {
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSeatOption(4, 2, 2),
        SizedBox(width: 20.w),
        _buildSeatOption(6, 2, 3),
        SizedBox(width: 20.w),
        _buildSeatOption(9, 3, 3),
      ],
    ));
  }

  Widget _buildSeatOption(int count, int rows, int cols) {
    final isSelected = controller.selectedSeats.value == count;
    return GestureDetector(
      onTap: () => controller.setSeatCount(count),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.9)
                  : Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: _buildGridIcon(rows, cols, isSelected),
          ),
          SizedBox(height: 8.h),
          Text(
            '$count seats',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridIcon(int rows, int cols, bool isSelected) {
    return SizedBox(
      width: 32.w,
      height: 32.w,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisSpacing: 3.w,
          crossAxisSpacing: 3.w,
        ),
        itemCount: rows * cols,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: isSelected ? Colors.black : Colors.white,
              borderRadius: BorderRadius.circular(2.r),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBeautyAndGoLiveRow(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Row(
        children: [
          // Beauty Filter Button
          GestureDetector(
            onTap: controller.toggleBeauty,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(() => Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: controller.isBeautyEnabled.value
                          ? const Color(0xFF850615)
                          : Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.face_retouching_natural,
                      color: controller.isBeautyEnabled.value
                          ? Colors.white
                          : Colors.black,
                      size: 18.sp,
                    ),
                  )),
                  SizedBox(height: 4.h),
                  Text(
                    'Beauty',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 12.w),
          // Go Live Button
          Expanded(
            child: Container(
              height: 56.h,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF8C0B1A), Color(0xFF8B1524)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF800412).withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: controller.goLive,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Center(
                    child: Text(
                      'Go Live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveModeOptions() {
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildModeOption('Live', Icons.videocam),
        _buildModeOption('Multi Live', Icons.groups_rounded),
        _buildModeOption('Audio Live', Icons.graphic_eq_rounded),
      ],
    ));
  }

  Widget _buildModeOption(String mode, IconData icon) {
    final isSelected = controller.selectedLiveMode.value == mode;
    return GestureDetector(
      onTap: () => controller.setLiveMode(mode),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? const Color(0xFF850615)
                  : Colors.black.withValues(alpha: 0.5),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 28.sp,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            mode,
            style: TextStyle(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== LIVE STREAMING VIEW ====================
class _LiveStreamingView extends StatelessWidget {
  final LiveController controller;

  const _LiveStreamingView({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Main Video View - IMPROVED with RepaintBoundary and Key
        Obx(() {
          if (controller.selectedLiveMode.value == 'Audio Live') {
            return Container(
              color: Colors.black,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: EdgeInsets.all(30.w),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF8C0B1A), Color(0xFF8B1524)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Icon(
                        Icons.graphic_eq_rounded,
                        size: 60.sp,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'Audio Live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return Container(
            color: Colors.black,
            child: RepaintBoundary(
              child: AgoraVideoView(
                key: const ValueKey('live_camera'),
                controller: VideoViewController(
                  rtcEngine: controller.engine,
                  canvas: const VideoCanvas(
                    uid: 0,
                    renderMode: RenderModeType.renderModeHidden,
                    sourceType: VideoSourceType.videoSourceCamera,
                  ),
                ),
              ),
            ),
          );
        }),

        // Top Bar
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                Row(
                  children: [
                    // Live indicator
                    Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, color: Colors.white, size: 10.sp),
                          SizedBox(width: 6.w),
                          Text(
                            'LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),

                    // Viewer count
                    Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.visibility,
                              color: Colors.white, size: 16.sp),
                          SizedBox(width: 6.w),
                          Obx(() => Text(
                            '${controller.viewerCount.value}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          )),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),

                    // Live Title
                    Expanded(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Obx(() => Text(
                          controller.liveTitle.value,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.sp,
                          ),
                          overflow: TextOverflow.ellipsis,
                        )),
                      ),
                    ),
                    SizedBox(width: 12.w),

                    // Close button
                    GestureDetector(
                      onTap: () async {
                        final result = await controller.onWillPop();
                        if (result) {
                          Get.back();
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child:
                        Icon(Icons.close, color: Colors.white, size: 20.sp),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Right Side Controls
        Positioned(
          right: 16.w,
          top: MediaQuery.of(context).size.height * 0.35,
          child: Column(
            children: [
              _buildControlButton(
                icon: Icons.flip_camera_ios,
                onTap: controller.flipCamera,
              ),
              SizedBox(height: 16.h),
              Obx(() => _buildControlButton(
                icon: controller.isCameraOff.value
                    ? Icons.videocam_off
                    : Icons.videocam,
                onTap: controller.toggleCamera,
                isActive: controller.isCameraOff.value,
              )),
              SizedBox(height: 16.h),
              Obx(() => _buildControlButton(
                icon: controller.isMuted.value ? Icons.mic_off : Icons.mic,
                onTap: controller.toggleMute,
                isActive: controller.isMuted.value,
              )),
              SizedBox(height: 16.h),
              Obx(() => _buildControlButton(
                icon: Icons.face_retouching_natural,
                onTap: controller.toggleBeauty,
                isActive: controller.isBeautyEnabled.value,
              )),
            ],
          ),
        ),

        // Bottom Controls
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.7),
                ],
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  // Chat/Comment input
                  Expanded(
                    child: Container(
                      height: 48.h,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.chat_bubble_outline,
                              color: Colors.white54, size: 20.sp),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: TextField(
                              style: TextStyle(
                                  color: Colors.white, fontSize: 14.sp),
                              decoration: InputDecoration(
                                hintText: 'Say something...',
                                hintStyle: TextStyle(
                                    color: Colors.white54, fontSize: 14.sp),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),

                  // End Live Button
                  GestureDetector(
                    onTap: () async {
                      final result = await controller.onWillPop();
                      if (result) {
                        Get.back();
                      }
                    },
                    child: Container(
                      height: 48.h,
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      child: Center(
                        child: Text(
                          'End',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Multi-Live Grid (for Multi Live mode)
        Obx(() {
          if (controller.selectedLiveMode.value == 'Multi Live') {
            return Positioned(
              right: 16.w,
              bottom: 100.h,
              child: _buildRemoteUsersGrid(),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isActive ? Colors.red : Colors.black.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 24.sp),
      ),
    );
  }

  Widget _buildRemoteUsersGrid() {
    return Obx(() {
      if (controller.remoteUsers.isEmpty) {
        return const SizedBox.shrink();
      }

      return SizedBox(
        width: 100.w,
        height: 200.h,
        child: ListView.builder(
          itemCount: controller.remoteUsers.length,
          itemBuilder: (context, index) {
            final uid = controller.remoteUsers[index];
            return Container(
              width: 100.w,
              height: 100.h,
              margin: EdgeInsets.only(bottom: 8.h),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6.r),
                child: RepaintBoundary(
                  child: AgoraVideoView(
                    key: ValueKey('remote_$uid'),
                    controller: VideoViewController.remote(
                      rtcEngine: controller.engine,
                      canvas: VideoCanvas(
                        uid: uid,
                        renderMode: RenderModeType.renderModeHidden,
                      ),
                      connection: RtcConnection(
                        channelId: controller.liveTitle.value
                            .replaceAll(' ', '_')
                            .toLowerCase(),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }
}