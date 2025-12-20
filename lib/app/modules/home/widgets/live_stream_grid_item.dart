import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum FrameType {
  none,
  frame1,
  frame2,
  simpleRed,
  simplegreen
}

class LiveStreamGridItem extends StatelessWidget {
  final String name;
  final String viewers;
  final String imageUrl;
  final FrameType frameType;

  const LiveStreamGridItem({
    super.key,
    required this.name,
    required this.viewers,
    required this.imageUrl,
    this.frameType = FrameType.none,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Layer 1: IMAGE (Bottom - Slightly smaller to show frame)
        _buildImage(),

        // Layer 2: FRAME (Overlays on top of image)
        _buildFrame(),

        // Layer 3: OVERLAY CONTENT (Top - Badges, Name, Viewers)
        _buildOverlayContent(),
      ],
    );
  }

  /// IMAGE - Base layer (inset to accommodate frame border)
  Widget _buildImage() {
    // Inset the image based on frame type to leave room for decorative border
    final imageInset = _getFrameInset();

    return Positioned(
      top: imageInset,
      left: imageInset,
      right: imageInset,
      bottom: imageInset,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              color: Colors.grey[900],
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                      : null,
                  strokeWidth: 2.w,
                  color: Colors.white54,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => Container(
            color: Colors.grey[800],
            child: Center(
              child: Icon(
                Icons.person,
                color: Colors.white54,
                size: 40.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Get the inset amount based on frame type
  double _getFrameInset() {
    switch (frameType) {
      case FrameType.frame1:
      case FrameType.frame2:
        return 16.w; // Larger inset for decorative frames
      case FrameType.simpleRed:
      case FrameType.simplegreen:
        return 0.0; // No inset for simple borders
      case FrameType.none:
        return 0.0;
    }
  }

  /// FRAME - Overlays on top of image with proper sizing
  Widget _buildFrame() {
    switch (frameType) {
      case FrameType.frame1:
        // return Positioned.fill(
        //   child: Image.asset(
        //     'assets/images/frame-1.png',
        //     fit: BoxFit.fill, // Fill entire space for frame
        //     errorBuilder: (context, error, stackTrace) => Container(
        //       decoration: BoxDecoration(
        //         borderRadius: BorderRadius.circular(12.r),
        //         border: Border.all(color: Colors.grey, width: 3.w),
        //       ),
        //     ),
        //   ),
        // );

      case FrameType.frame2:
        // return Positioned.fill(
        //   child: Image.asset(
        //     'assets/images/frame-1.png', // Use correct frame-2 asset
        //     fit: BoxFit.fill, // Fill entire space for frame
        //     errorBuilder: (context, error, stackTrace) => Container(
        //       decoration: BoxDecoration(
        //         borderRadius: BorderRadius.circular(12.r),
        //         border: Border.all(color: Colors.amber, width: 3.w),
        //       ),
        //     ),
        //   ),
        // );

      case FrameType.simpleRed:
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: const Color(0xFFE63946),
              width: 3.w,
            ),
          ),
        );

      case FrameType.simplegreen:
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: const Color(0xFF0B5211),
              width: 2.w,
            ),
          ),
        );
      case FrameType.none:
        return const SizedBox.shrink();
    }
  }

  /// OVERLAY CONTENT - Top layer (badges, name, viewers)
  Widget _buildOverlayContent() {
    final frameInset = _getFrameInset();
    final contentPadding = frameInset + 8.w;

    return Positioned.fill(
      child: Padding(
        padding: EdgeInsets.all(contentPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // --- TOP ROW ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left: Video Call Tag + Flag
                Row(
                  children: [
                    _buildVideoCallTag(),
                    SizedBox(width: 0.w),
                    _buildFlag(),
                  ],
                ),
                // Right: Coins (only for frame2)
                if (frameType == FrameType.frame2) _buildCoinsTag(),
              ],
            ),

            // --- BOTTOM ROW ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Name with Flag
                Expanded(child: _buildNameSection()),
                // Viewer Count
                _buildViewerCount(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoCallTag() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.link, color: Colors.cyanAccent, size: 12.sp),
          SizedBox(width: 3.w),
          Text(
            'Video call',
            style: TextStyle(
              color: Colors.white,
              fontSize: 9.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlag() {
    return Container(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
      child: Text('🇧🇩', style: TextStyle(fontSize: 12.sp)),
    );
  }

  Widget _buildCoinsTag() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.monetization_on, color: Colors.amber, size: 14.sp),
          SizedBox(width: 2.w),
          Text(
            '2k',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNameSection() {
    return Row(
      children: [
        Text('🇧🇩', style: TextStyle(fontSize: 12.sp)),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            '$name ✌️',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.sp,
              fontWeight: FontWeight.bold,
              shadows: const [
                Shadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 1)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildViewerCount() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.visibility, color: Colors.white70, size: 12.sp),
          SizedBox(width: 3.w),
          Text(
            viewers,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}