import 'package:get/get.dart';

class HomeController extends GetxController {
  // For Bottom Nav Bar
  final selectedIndex = 0.obs;

  // For Top "Tab" in Home Screen
  final selectedTopIndex = 1.obs; // Default to Explore

  void changeTabIndex(int index) {
    selectedIndex.value = index;
  }

  void changeTopTabIndex(int index) {
    selectedTopIndex.value = index;
  }
}
