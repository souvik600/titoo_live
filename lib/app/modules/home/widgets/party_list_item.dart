import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PartyListItem extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String subtitle;
  final String countryFlag;
  final String memberCount;

  const PartyListItem({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.countryFlag,
    required this.memberCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 6.h, horizontal: 16.w),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withValues(alpha: 0.1),
            Colors.purple.withValues(alpha: 0.1),
            Colors.purple.withValues(alpha: 0.5),
            Colors.purple.withValues(alpha: 0.5),
            Colors.pink.withValues(alpha: 0.3),

          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Profile Image
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: Image.network(
              imageUrl,
              width: 94.w,
              height: 105.w,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 16.w),

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Row
                Row(
                  children: [
                    Text(countryFlag, style: TextStyle(fontSize: 18.sp)),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),

                // Tag Buttons
                Row(
                  children: [
                    _buildTag('Chat', const Color(0xFF4ADE80)),
                    SizedBox(width: 8.w),
                    _buildTag('LV0', const Color(0xFF9F7AEA)),
                  ],
                ),
                SizedBox(height: 8.h),

                // Subtitle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    // Member Count
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.signal_cellular_alt,
                          color: Colors.white.withValues(alpha: 0.6),
                          size: 18.sp,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          memberCount,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),


        ],
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}