import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/modules/live/views/live_streaming_view.dart';
import '../controllers/live_controller.dart';

class LiveView extends StatelessWidget {
  const LiveView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LiveController());

    return WillPopScope(
      onWillPop: controller.onWillPop,
      child: Scaffold(
        body: Obx(() {
          // Show error state if there's an error
          if (controller.errorMessage.value.isNotEmpty &&
              !controller.isInitialized.value) {
            return _ErrorView(
              message: controller.errorMessage.value,
              onRetry: () {
                controller.errorMessage.value = '';
                Get.delete<LiveController>();
                Get.put(LiveController());
              },
            );
          }

          if (controller.isLive.value) {
            return LiveStreamingView(controller: controller);
          } else {
            return _PreLiveView(controller: controller);
          }
        }),
      ),
    );
  }
}

// ==================== ERROR VIEW ====================
class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 64.sp,
              ),
              SizedBox(height: 16.h),
              Text(
                'Initialization Error',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14.sp,
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 12.h,
                      ),
                    ),
                    child: const Text('Go Back'),
                  ),
                  SizedBox(width: 16.w),
                  ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF850615),
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 12.h,
                      ),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ],
          ),
        ),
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
        // Background
        Container(
          decoration: const BoxDecoration(
            color: Colors.black,
            image: DecorationImage(
              image: AssetImage('assets/images/live_image.png'),
              fit: BoxFit.cover,
              opacity: 0.6,
            ),
          ),
        ),

        // Main UI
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
                      SizedBox(height: 6.h),
                      _buildCameraFlipButton(),
                      SizedBox(height: 10.h),
                      _buildRoomLayout(),
                      SizedBox(height: 10.h),
                      _buildSeatSelection(),
                      SizedBox(height: 10.h),
                      _buildBeautyAndGoLiveRow(context),
                      SizedBox(height: 10.h),
                      _buildLiveModeOptions(),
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
            return _buildLoadingOverlay();
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.7),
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
              const CircularProgressIndicator(
                color: Color(0xFF850615),
                strokeWidth: 3,
              ),
              SizedBox(height: 20.h),
              Text(
                'Starting Live Stream...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Connecting to server',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
        ),
      ),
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
          // Thumbnail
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
            onPressed: () => _showExitConfirmation(context),
          ),
        ],
      ),
    );
  }

  void _showExitConfirmation(BuildContext context) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Exit?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Are you sure you want to exit the live setup?',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14.sp,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 14.sp,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              Get.back();
            },
            child: Text(
              'Exit',
              style: TextStyle(
                color: const Color(0xFF850615),
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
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
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            shape: BoxShape.circle,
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

  Widget _buildRoomLayout() {
    return Obx(() {
      final seatCount = controller.selectedSeats.value;

      int rows, cols;
      double roomHeight;

      switch (seatCount) {
        case 4:
          rows = 2;
          cols = 2;
          roomHeight = 350.h;
          break;
        case 6:
          rows = 2;
          cols = 3;
          roomHeight = 350.h;
          break;
        case 9:
          rows = 3;
          cols = 3;
          roomHeight = 360.h;
          break;
        default:
          rows = 2;
          cols = 2;
          roomHeight = 350.h;
      }

      return Container(
        height: roomHeight,
        width: double.infinity,
        padding: EdgeInsets.all(8.w),
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: 8.w,
            crossAxisSpacing: 8.w,
            childAspectRatio: 1.0,
          ),
          itemCount: seatCount,
          itemBuilder: (context, index) {
            return _buildSeatItem(index);
          },
        ),
      );
    });
  }

  Widget _buildSeatItem(int index) {
    final isHost = index == 0;

    return GetBuilder<LiveController>(
      id: 'preview',
      builder: (ctrl) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4.r),
            border: Border.all(
              color: isHost
                  ? const Color(0xFF850615)
                  : Colors.white.withValues(alpha: 0.2),
              width: isHost ? 2 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Stack(
              children: [
                // Camera preview for host
                if (isHost &&
                    ctrl.isInitialized.value &&
                    ctrl.previewViewWidget != null)
                  Positioned.fill(
                    child: ctrl.previewViewWidget!,
                  ),

                // Background for host when camera not initialized
                if (isHost &&
                    (!ctrl.isInitialized.value ||
                        ctrl.previewViewWidget == null))
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.grey[900]!,
                            Colors.grey[800]!,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              'Initializing camera...',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Camera off indicator for host
                if (isHost && ctrl.isCameraOff.value)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.8),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.videocam_off,
                              color: Colors.white60,
                              size: 40.sp,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              'Camera Off',
                              style: TextStyle(
                                color: Colors.white60,
                                fontSize: 12.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // Empty seat icon for non-host seats
                if (!isHost)
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.event_seat,
                          color: Colors.white.withValues(alpha: 0.4),
                          size: 40.sp,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Empty',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 10.sp,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Host badge
                if (isHost)
                  Positioned(
                    top: 8.h,
                    left: 8.w,
                    child: Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF8C0B1A), Color(0xFFB91C3A)],
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF850615).withValues(alpha: 0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.mic,
                            color: Colors.white,
                            size: 10.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'HOST',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Seat number
                Positioned(
                  top: 8.h,
                  right: 8.w,
                  child: Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                // Mute indicator for host
                if (isHost)
                  Positioned(
                    bottom: 8.h,
                    left: 8.w,
                    child: Obx(() => Container(
                      padding: EdgeInsets.all(6.w),
                      decoration: BoxDecoration(
                        color: controller.isMuted.value
                            ? Colors.red.withValues(alpha: 0.8)
                            : Colors.black.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        controller.isMuted.value
                            ? Icons.mic_off
                            : Icons.mic,
                        color: Colors.white,
                        size: 14.sp,
                      ),
                    )),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSeatSelection() {
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildSeatOption(4, 2, 2),
        _buildSeatOption(6, 2, 3),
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
          _buildGridIcon(rows, cols, isSelected),
          SizedBox(height: 8.h),
          Text(
            '$count seats',
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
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
              color: isSelected ? Colors.white : Colors.white60,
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
          _buildBeautyButton(),
          SizedBox(width: 12.w),
          // Camera Toggle Button
          _buildCameraToggleButton(),
          SizedBox(width: 12.w),
          // Go Live Button
          Expanded(child: _buildGoLiveButton()),
        ],
      ),
    );
  }

  Widget _buildBeautyButton() {
    return GestureDetector(
      onTap: controller.toggleBeauty,
      child: Obx(() => Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: controller.isBeautyEnabled.value
              ? const Color(0xFF850615)
              : Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          border: Border.all(
            color: controller.isBeautyEnabled.value
                ? const Color(0xFFB91C3A)
                : Colors.white.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Icon(
          Icons.face_retouching_natural,
          color: Colors.white,
          size: 24.sp,
        ),
      )),
    );
  }

  Widget _buildCameraToggleButton() {
    return GestureDetector(
      onTap: controller.toggleCamera,
      child: Obx(() => Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: controller.isCameraOff.value
              ? Colors.red.withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
          border: Border.all(
            color: controller.isCameraOff.value
                ? Colors.red
                : Colors.white.withValues(alpha: 0.3),
            width: 2,
          ),
        ),
        child: Icon(
          controller.isCameraOff.value
              ? Icons.videocam_off
              : Icons.videocam,
          color: Colors.white,
          size: 24.sp,
        ),
      )),
    );
  }

  Widget _buildGoLiveButton() {
    return Obx(() {
      final isReady = controller.isInitialized.value &&
          controller.liveTitle.value.isNotEmpty &&
          !controller.isLoading.value;

      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 50.h,
        decoration: BoxDecoration(
          gradient: isReady
              ? const LinearGradient(
            colors: [Color(0xFF8C0B1A), Color(0xFFB91C3A)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          )
              : LinearGradient(
            colors: [Colors.grey[700]!, Colors.grey[600]!],
          ),
          borderRadius: BorderRadius.circular(25.r),
          boxShadow: isReady
              ? [
            BoxShadow(
              color: const Color(0xFF800412).withValues(alpha: 0.4),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isReady ? controller.goLive : null,
            borderRadius: BorderRadius.circular(25.r),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.sensors,
                    color: Colors.white,
                    size: 22.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Go Live',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildLiveModeOptions() {
    return Obx(() => Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildModeOption('Live', Icons.videocam, 'Standard live'),
        _buildModeOption('Multi Live', Icons.groups_rounded, 'With guests'),
        _buildModeOption('Audio Live', Icons.graphic_eq_rounded, 'Voice only'),
      ],
    ));
  }

  Widget _buildModeOption(String mode, IconData icon, String subtitle) {
    final isSelected = controller.selectedLiveMode.value == mode;
    return GestureDetector(
      onTap: () => controller.setLiveMode(mode),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? Colors.white.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.1),
              border: Border.all(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            mode,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
          if (isSelected)
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 10.sp,
              ),
            ),
        ],
      ),
    );
  }
}