import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  late PageController pageController;

  final selectedTopIndex = 0.obs; // Default to Live tab

  @override
  void onInit() {
    super.onInit();
    pageController = PageController(initialPage: selectedTopIndex.value);
  }

  void changeTopTabIndex(int index) {
    if (selectedTopIndex.value != index) {
      selectedTopIndex.value = index;
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    }
  }

  void onPageChanged(int index) {
    selectedTopIndex.value = index;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
