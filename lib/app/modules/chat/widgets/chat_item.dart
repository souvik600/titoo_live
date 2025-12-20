import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/routes/app_routes.dart';
import 'package:titoo_live/core/theme/app_colors.dart';

class ChatItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String time;
  final String? avatarUrl;
  final IconData? icon;
  final Color? iconBgColor;
  final int unreadCount;

  const ChatItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.time,
    this.avatarUrl,
    this.icon,
    this.iconBgColor,
    this.unreadCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => Get.toNamed(AppRoutes.CHAT_DETAIL), // Added onTap here
      leading: Stack(
        alignment: Alignment.topRight, // Aligned to top right for the badge
        children: [
          CircleAvatar(
            radius: 28.r,
            backgroundColor: iconBgColor ?? Colors.grey[700],
            backgroundImage: (avatarUrl != null) ? NetworkImage(avatarUrl!) : null,
            child: (icon != null && avatarUrl == null)
                ? Icon(icon, color: Colors.white, size: 28.sp)
                : null,
          ),
          if (unreadCount > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                unreadCount.toString(),
                style: TextStyle(color: Colors.white, fontSize: 12.sp, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      title: Text(
        title,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16.sp),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.white70, fontSize: 14.sp),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        time,
        style: TextStyle(color: Colors.white54, fontSize: 12.sp),
      ),
    );
  }
}
