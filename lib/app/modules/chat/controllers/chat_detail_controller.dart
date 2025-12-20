import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatDetailController extends GetxController {
  final messageController = TextEditingController();
  final messages = <Map<String, dynamic>>[
    {
      'isMe': true,
      'text': 'Hi..helloo',
      'time': '21:12',
      'isRead': true,
    }
  ].obs;

  final isBlocked = false.obs;
  final isMuted = false.obs;

  void sendMessage() {
    if (messageController.text.trim().isEmpty) return;
    
    messages.add({
      'isMe': true,
      'text': messageController.text.trim(),
      'time': '${DateTime.now().hour}:${DateTime.now().minute}',
      'isRead': false,
    });
    
    messageController.clear();
  }

  void toggleBlock(bool value) {
    isBlocked.value = value;
  }

  void toggleMute(bool value) {
    isMuted.value = value;
  }

  void deleteMessage(int index) {
    messages.removeAt(index);
    Get.back(); // Close dialog
  }

  @override
  void onClose() {
    messageController.dispose();
    super.onClose();
  }
}
