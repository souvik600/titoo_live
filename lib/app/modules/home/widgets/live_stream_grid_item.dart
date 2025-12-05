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

  // Frame padding - how much space the frame takes
  EdgeInsets get _framePadding {
    switch (frameType) {
      case FrameType.frame1:
        return EdgeInsets.all(12.w);
      case FrameType.simplegreen:
        return EdgeInsets.all(14.w);
      case FrameType.simpleRed:
        return EdgeInsets.all(3.w);
      case FrameType.none:
      default:
        return EdgeInsets.zero;
    }
  }

  // Inner border radius for image clipping
  double get _innerBorderRadius {
    switch (frameType) {
      case FrameType.frame1:
        return 4.r;
      case FrameType.simplegreen:
        return 6.r;
      case FrameType.simpleRed:
        return 9.r;
      case FrameType.none:
      default:
        return 12.r;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Layer 1: FRAME (Bottom - Shows First)
        _buildFrame(),

        // Layer 2: IMAGE (Inside Frame Area)
        _buildImage(),

        // Layer 3: OVERLAY CONTENT (Top - Badges, Name, Viewers)
        _buildOverlayContent(),
      ],
    );
  }

  /// FRAME - Base layer (shown first/behind)
  Widget _buildFrame() {
    switch (frameType) {
      case FrameType.frame1:
        return Positioned.fill(
          child: Image.asset(
            'assets/images/frame-1.png',
            fit: BoxFit.fill,
            errorBuilder: (context, error, stackTrace) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey, width: 2.w),
              ),
            ),
          ),
        );

      case FrameType.frame2:
        return Positioned.fill(
          child: Image.asset(
            'assets/images/frame-2.png',
            fit: BoxFit.fill,
            errorBuilder: (context, error, stackTrace) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.amber, width: 2.w),
              ),
            ),
          ),
        );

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
              width: 3.w,
            ),
          ),
        );
      case FrameType.none:
      return const SizedBox.shrink();
    }
  }

  /// IMAGE - Positioned inside the frame
  Widget _buildImage() {
    return Positioned.fill(
      child: Padding(
        padding: _framePadding,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_innerBorderRadius),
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
      ),
    );
  }

  /// OVERLAY CONTENT - Top layer (badges, name, viewers)
  Widget _buildOverlayContent() {
    return Positioned.fill(
      child: Padding(
        padding: _framePadding + EdgeInsets.all(6.w),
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
                    SizedBox(width: 6.w),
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
              fontSize: 12.sp,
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