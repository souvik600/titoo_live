import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../controllers/chat_detail_controller.dart';

class ChatDetailView extends GetView<ChatDetailController> {
  const ChatDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Obx(() => ListView.builder(
                  reverse: true, // This will make the list start from the bottom
                  itemCount: controller.messages.length,
                  itemBuilder: (context, index) {
                    // To show the latest message at the bottom, we reverse the list access
                    final reversedIndex = controller.messages.length - 1 - index;
                    final message = controller.messages[reversedIndex];
                    return _buildMessageItem(message, reversedIndex);
                  },
                )),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.primary,
      elevation: 0,
      leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Get.back()),
      title: const Row(
        children: [
          CircleAvatar(backgroundImage: NetworkImage('https://picsum.photos/id/1011/200/200')),
          SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nirjona Ahmed', style: TextStyle(color: Colors.white, fontSize: 16)),
              Row(
                children: [
                  Icon(Icons.circle, color: Colors.green, size: 10),
                  SizedBox(width: 4),
                  Text('Online', style: TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              )
            ],
          ),
        ],
      ),
      actions: [
        IconButton(icon: const Icon(Icons.more_vert, color: Colors.white), onPressed: _showChatSettings),
      ],
    );
  }

  Widget _buildMessageItem(Map<String, dynamic> message, int index) {
    return GestureDetector(
      onLongPress: () => _showMessageOptions(index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        child: Row(
          mainAxisAlignment: message['isMe'] ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              decoration: BoxDecoration(
                color: message['isMe'] ? Colors.white : Colors.grey[800],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(message['text'], style: TextStyle(color: message['isMe'] ? Colors.black : Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: const BoxDecoration(
        color: AppColors.primaryDark,
        border: Border(top: BorderSide(color: Colors.white12, width: 1)),
      ),
      child: Row(
        children: [
          IconButton(icon: const Icon(Icons.image, color: Colors.white70), onPressed: () {}),
          IconButton(icon: const Icon(Icons.camera_alt, color: Colors.white70), onPressed: () {}),
          Expanded(
            child: TextField(
              controller: controller.messageController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration.collapsed(
                hintText: 'Type something here...!',
                hintStyle: TextStyle(color: Colors.white54),
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.send, color: AppColors.accent), onPressed: controller.sendMessage),
        ],
      ),
    );
  }

  void _showMessageOptions(int index) {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: const Text('Delete from me', style: TextStyle(color: Colors.white)), onTap: () => controller.deleteMessage(index)),
            ListTile(title: const Text('Delete from everyone', style: TextStyle(color: Colors.white)), onTap: () => controller.deleteMessage(index)),
            ListTile(title: const Text('Report Message', style: TextStyle(color: Colors.white)), onTap: () => Get.back()),
            ListTile(title: const Text('Copy message', style: TextStyle(color: Colors.white)), onTap: () => Get.back()),
          ],
        ),
      ),
    );
  }

  void _showChatSettings() {
    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.grey[900],
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Obx(() => SwitchListTile(title: const Text('Block', style: TextStyle(color: Colors.white)), value: controller.isBlocked.value, onChanged: controller.toggleBlock)),
            Obx(() => SwitchListTile(title: const Text('Mute', style: TextStyle(color: Colors.white)), value: controller.isMuted.value, onChanged: controller.toggleMute)),
            ListTile(title: const Text('Report', style: TextStyle(color: Colors.white)), trailing: const Icon(Icons.flag, color: Colors.white), onTap: () => Get.back()),
          ],
        ),
      ),
    );
  }
}
