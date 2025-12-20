import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PKListItem extends StatelessWidget {
  final String? dateTime;
  final String backgroundUrl;
  final String contestant1Url;
  final String? contestant1Name;
  final String contestant2Url;
  final String? contestant2Name;
  final String? title; // Added title parameter

  const PKListItem({
    super.key,
    this.dateTime,
    required this.backgroundUrl,
    required this.contestant1Url,
    this.contestant1Name,
    required this.contestant2Url,
    this.contestant2Name,
    this.title, // Added to constructor
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 116.h,
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2.r),
        child: Stack(
          children: [
            // Background Image
            Positioned.fill(
              child: Image.asset(
                backgroundUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback to network image if asset fails
                  return Image.network(
                    backgroundUrl,
                    fit: BoxFit.cover,
                  );
                },
              ),
            ),
            // Date/Time Badge at top center
            if (dateTime != null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4DD0E1), Color(0xFF00BCD4)],
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(12.r),
                        bottomRight: Radius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      dateTime!,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),

            // Left Contestant
            Positioned(
              left: 23.w,
              top: 22,
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.5),
                        width: 3,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 23.r,
                      backgroundImage: NetworkImage(contestant1Url),
                      backgroundColor: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 8.h),
                  if (contestant1Name != null)
                    Container(
                      constraints: BoxConstraints(maxWidth: 100.w),
                      child: Text(
                        contestant1Name!,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          shadows: const [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),

            // VS Icon in center
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 80.w,
                  height: 80.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.yellow.withOpacity(0.3),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Yellow V
                        Text(
                          'V',
                          style: TextStyle(
                            fontSize: 48.sp,
                            fontWeight: FontWeight.w900,
                            foreground: Paint()
                              ..style = PaintingStyle.fill
                              ..color = const Color(0xFFFFD700),
                            shadows: [
                              Shadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 8,
                                offset: const Offset(2, 2),
                              ),
                              Shadow(
                                color: Colors.orange.withOpacity(0.5),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                        ),
                        // Pink S
                        Positioned(
                          right: 8.w,
                          child: Text(
                            'S',
                            style: TextStyle(
                              fontSize: 48.sp,
                              fontWeight: FontWeight.w900,
                              foreground: Paint()
                                ..style = PaintingStyle.fill
                                ..color = const Color(0xFFFF1493),
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.5),
                                  blurRadius: 8,
                                  offset: const Offset(2, 2),
                                ),
                                Shadow(
                                  color: Colors.pink.withOpacity(0.5),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Right Contestant
            Positioned(
              top: 25,
              right: 23.w,
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(0.5),
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 22.r,
                          backgroundImage: NetworkImage(contestant2Url),
                          backgroundColor: Colors.grey[800],
                        ),
                      ),
                      // Plus icon badge
                      Positioned(
                        right: -5,
                        bottom: 0,
                        child: Container(
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: Colors.pink,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 8.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  if (contestant2Name != null)
                    Container(
                      constraints: BoxConstraints(maxWidth: 100.w),
                      child: Text(
                        contestant2Name!,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          shadows: const [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}