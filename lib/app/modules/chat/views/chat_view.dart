import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:titoo_live/app/routes/app_routes.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../controllers/chat_controller.dart';
import '../widgets/chat_item.dart';

// Dummy model for demonstration
class Chat {
  final String title;
  final String subtitle;
  final String time;
  final String? avatarUrl;
  final IconData? icon;
  final Color? iconBgColor;
  final int unreadCount;

  Chat({
    required this.title,
    required this.subtitle,
    required this.time,
    this.avatarUrl,
    this.icon,
    this.iconBgColor,
    this.unreadCount = 0,
  });
}

class ChatView extends GetView<ChatController> {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy data
    final List<Chat> chats = [
      Chat(
        title: 'System Notices',
        subtitle: 'Task Completed!',
        time: '1 hour(s) ago',
        icon: Icons.notifications, 
        iconBgColor: Colors.pinkAccent,
        unreadCount: 1,
      ),
      Chat(
        title: 'Talent Assistant',
        subtitle: 'Do you want to become and official talent?',
        time: '1 hour(s) ago',
        icon: Icons.person, 
        iconBgColor: Colors.orangeAccent,
        unreadCount: 1,
      ),
      Chat(
        title: 'HolyMoly',
        subtitle: 'Hi, how are you?',
        time: '52 mins ago',
        avatarUrl: 'https://picsum.photos/id/1011/200/200',
      ),
      Chat(
        title: 'Md Rahman',
        subtitle: 'Hello',
        time: '5 hour(s) ago',
        avatarUrl: 'https://picsum.photos/id/1012/200/200',
        unreadCount: 1,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text('Inbox', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20.sp)),
      ),
      backgroundColor: AppColors.primary,
      body: ListView.separated(
        itemCount: chats.length,
        separatorBuilder: (context, index) => Divider(
          color: Colors.white.withOpacity(0.1),
          height: 1,
          indent: 80.w,
        ),
        itemBuilder: (context, index) {
          final chat = chats[index];
          return InkWell(
            onTap: () => Get.toNamed(AppRoutes.CHAT_DETAIL),
            child: ChatItem(
              title: chat.title,
              subtitle: chat.subtitle,
              time: chat.time,
              avatarUrl: chat.avatarUrl,
              icon: chat.icon,
              iconBgColor: chat.iconBgColor,
              unreadCount: chat.unreadCount,
            ),
          );
        },
      ),
    );
  }
}
