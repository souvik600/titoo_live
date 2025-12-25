import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum FrameType { none, frame1, frame2, frame3, vip }

class LiveStreamGridItem extends StatelessWidget {
  final String name;
  final String viewers;
  final String imageUrl;
  final FrameType frameType;
  final bool isAudioOnly;
  final String? country;
  final String? countryCode;
  final String? liveDuration;
  final String? title;
  final int? likeCount;

  const LiveStreamGridItem({
    super.key,
    required this.name,
    required this.viewers,
    required this.imageUrl,
    this.frameType = FrameType.none,
    this.isAudioOnly = false,
    this.country,
    this.countryCode,
    this.liveDuration,
    this.title,
    this.likeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image or Audio Placeholder
            _buildBackground(),

            // Gradient Overlay
            _buildGradientOverlay(),

            // Frame Border
            if (frameType != FrameType.none) _buildFrameBorder(),

            // Live Badge
            Positioned(
              top: 8.h,
              left: 8.w,
              child: _buildLiveBadge(),
            ),

            // Viewer Count
            Positioned(
              top: 8.h,
              right: 8.w,
              child: _buildViewerCount(),
            ),

            // Audio Only Badge
            if (isAudioOnly)
              Positioned(
                top: 36.h,
                left: 8.w,
                child: _buildAudioBadge(),
              ),

            // Country Flag
            if (countryCode != null)
              Positioned(
                top: 36.h,
                right: 8.w,
                child: _buildCountryFlag(),
              ),

            // Bottom Info
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomInfo(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground() {
    if (isAudioOnly) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF1A1A2E),
              const Color(0xFF16213E),
              const Color(0xFF0F3460),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated sound waves visualization
              _buildSoundWaves(),
              SizedBox(height: 16.h),
              Icon(
                Icons.headphones,
                color: Colors.white.withOpacity(0.5),
                size: 32.sp,
              ),
            ],
          ),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      placeholder: (context, url) => Container(
        color: Colors.grey[800],
        child: Center(
          child: CircularProgressIndicator(
            color: const Color(0xFF850615),
            strokeWidth: 2,
          ),
        ),
      ),
      errorWidget: (context, url, error) => Container(
        color: Colors.grey[800],
        child: Icon(
          Icons.person,
          color: Colors.grey[600],
          size: 48.sp,
        ),
      ),
    );
  }

  Widget _buildSoundWaves() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 2.w),
          width: 4.w,
          height: (20 + (index % 3) * 15).h,
          decoration: BoxDecoration(
            color: const Color(0xFF850615).withOpacity(0.7),
            borderRadius: BorderRadius.circular(2.r),
          ),
        );
      }),
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.transparent,
            Colors.black.withOpacity(0.8),
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }

  Widget _buildFrameBorder() {
    Color borderColor;
    List<Color> gradientColors;

    switch (frameType) {
      case FrameType.frame1:
        gradientColors = [
          const Color(0xFFFFD700),
          const Color(0xFFFFA500),
          const Color(0xFFFFD700),
        ];
        borderColor = const Color(0xFFFFD700);
        break;
      case FrameType.frame2:
        gradientColors = [
          const Color(0xFF850615),
          const Color(0xFFB91C3A),
          const Color(0xFF850615),
        ];
        borderColor = const Color(0xFF850615);
        break;
      case FrameType.frame3:
        gradientColors = [
          const Color(0xFF00CED1),
          const Color(0xFF20B2AA),
          const Color(0xFF00CED1),
        ];
        borderColor = const Color(0xFF00CED1);
        break;
      case FrameType.vip:
        gradientColors = [
          const Color(0xFFFFD700),
          const Color(0xFFB8860B),
          const Color(0xFFFFD700),
        ];
        borderColor = const Color(0xFFFFD700);
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: borderColor,
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.5),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildLiveBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(4.r),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.5),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.w,
            height: 6.w,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewerCount() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.visibility,
            color: Colors.white,
            size: 12.sp,
          ),
          SizedBox(width: 4.w),
          Text(
            viewers,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.purple.withOpacity(0.8),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.mic,
            color: Colors.white,
            size: 10.sp,
          ),
          SizedBox(width: 3.w),
          Text(
            'AUDIO',
            style: TextStyle(
              color: Colors.white,
              fontSize: 8.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryFlag() {
    // You can use a flag package or emoji
    String flagEmoji = countryCodeToEmoji(countryCode ?? '');

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        flagEmoji,
        style: TextStyle(fontSize: 14.sp),
      ),
    );
  }

  String countryCodeToEmoji(String countryCode) {
    if (countryCode.length != 2) return '🌍';

    final int firstLetter = countryCode.codeUnitAt(0) - 0x41 + 0x1F1E6;
    final int secondLetter = countryCode.codeUnitAt(1) - 0x41 + 0x1F1E6;

    return String.fromCharCode(firstLetter) + String.fromCharCode(secondLetter);
  }

  Widget _buildBottomInfo() {
    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.9),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Title (if available)
          if (title != null && title!.isNotEmpty) ...[
            Text(
              title!,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11.sp,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 2.h),
          ],

          // Host name
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (frameType == FrameType.vip) ...[
                SizedBox(width: 4.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                    ),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    'VIP',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 8.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),

          // Stats row
          SizedBox(height: 4.h),
          Row(
            children: [
              // Likes
              if (likeCount != null && likeCount! > 0) ...[
                Icon(
                  Icons.favorite,
                  color: Colors.red[400],
                  size: 12.sp,
                ),
                SizedBox(width: 3.w),
                Text(
                  _formatCount(likeCount!),
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.sp,
                  ),
                ),
                SizedBox(width: 10.w),
              ],

              // Duration
              if (liveDuration != null && liveDuration!.isNotEmpty) ...[
                Icon(
                  Icons.access_time,
                  color: Colors.white54,
                  size: 12.sp,
                ),
                SizedBox(width: 3.w),
                Text(
                  liveDuration!,
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11.sp,
                  ),
                ),
              ],
            ],
          ),
        ],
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