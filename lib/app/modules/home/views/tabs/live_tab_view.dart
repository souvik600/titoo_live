import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../controllers/live_tab_controller.dart';
import '../../widgets/live_stream_grid_item.dart';
import '../../../../data/models/live_stream_model.dart';

class LiveTabView extends StatelessWidget {
  const LiveTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LiveTabController());

    return Column(
      children: [

        // Live Streams Grid
        Expanded(
          child: Obx(() {
            // Loading state (first load)
            if (controller.isLoading.value && controller.liveStreams.isEmpty) {
              return _buildLoadingState();
            }

            // Endpoint not available
            if (!controller.endpointAvailable.value) {
              return _buildEndpointNotAvailable(controller);
            }

            // Error state
            if (controller.hasError.value && controller.liveStreams.isEmpty) {
              return _buildErrorState(controller);
            }

            // Empty state
            if (controller.isEmpty) {
              return _buildEmptyState(controller);
            }

            // Live streams grid
            return _buildLiveStreamsGrid(controller);
          }),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        childAspectRatio: 0.75,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => _buildShimmerItem(),
    );
  }

  Widget _buildShimmerItem() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.grey[800]!,
                    Colors.grey[700]!,
                    Colors.grey[800]!,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 8.h,
            left: 8.w,
            right: 8.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 12.h,
                  width: 80.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                SizedBox(height: 6.h),
                Container(
                  height: 10.h,
                  width: 50.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEndpointNotAvailable(LiveTabController controller) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.construction,
                color: Colors.orange,
                size: 64.sp,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'Feature Coming Soon',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Live streams discovery is under development.\nBut you can still go live!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () => Get.toNamed('/live'),
              icon: const Icon(Icons.sensors),
              label: const Text('Start Your Live'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF850615),
                padding: EdgeInsets.symmetric(
                  horizontal: 32.w,
                  vertical: 14.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            TextButton.icon(
              onPressed: controller.refresh,
              icon: Icon(Icons.refresh, color: Colors.white60, size: 18.sp),
              label: Text(
                'Check Again',
                style: TextStyle(color: Colors.white60, fontSize: 14.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(LiveTabController controller) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red[400],
              size: 64.sp,
            ),
            SizedBox(height: 16.h),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: controller.refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF850615),
                padding: EdgeInsets.symmetric(
                  horizontal: 24.w,
                  vertical: 12.h,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(LiveTabController controller) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: const Color(0xFF850615).withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.live_tv_outlined,
                color: const Color(0xFF850615),
                size: 64.sp,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'No Live Streams',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'There are no live streams right now.\nBe the first to go live!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white60,
                fontSize: 14.sp,
              ),
            ),
            SizedBox(height: 32.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: controller.refresh,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text('Refresh', style: TextStyle(color: Colors.white)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white54),
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25.r),
                    ),
                  ),
                ),
                SizedBox(width: 16.w),
                ElevatedButton.icon(
                  onPressed: () => Get.toNamed('/live'),
                  icon: const Icon(Icons.sensors),
                  label: const Text('Go Live'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF850615),
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25.r),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveStreamsGrid(LiveTabController controller) {
    return RefreshIndicator(
      onRefresh: controller.refresh,
      color: const Color(0xFF850615),
      backgroundColor: Colors.grey[900],
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollEndNotification) {
            if (notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - 200) {
              controller.loadMore();
            }
          }
          return false;
        },
        child: GridView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10.w,
            mainAxisSpacing: 10.h,
            childAspectRatio: 0.75,
          ),
          itemCount: controller.liveStreams.length +
              (controller.hasMore.value && controller.liveStreams.isNotEmpty ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= controller.liveStreams.length) {
              return _buildLoadMoreIndicator();
            }

            final stream = controller.liveStreams[index];
            return _buildLiveStreamItem(controller, stream, index);
          },
        ),
      ),
    );
  }

  Widget _buildLiveStreamItem(
      LiveTabController controller,
      LiveStreamModel stream,
      int index,
      ) {
    FrameType frameType = FrameType.none;
    if (index == 0) frameType = FrameType.frame1;
    if (index == 1) frameType = FrameType.frame2;

    return GestureDetector(
      onTap: () => controller.joinLive(stream),
      child: LiveStreamGridItem(
        name: stream.hostName,
        viewers: stream.formattedViewers,
        imageUrl: stream.thumbnailUrl ??
            stream.hostAvatar ??
            'https://picsum.photos/200/300?random=$index',
        frameType: frameType,
        isAudioOnly: stream.isAudioLive,
        country: stream.country,
        countryCode: stream.countryCode,
        liveDuration: stream.liveDuration,
        title: stream.title,
        likeCount: stream.likeCount,
      ),
    );
  }

  Widget _buildLoadMoreIndicator() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: const CircularProgressIndicator(
          color: Color(0xFF850615),
          strokeWidth: 2,
        ),
      ),
    );
  }
}