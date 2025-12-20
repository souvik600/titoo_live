import 'package:get/get.dart';

class BottomNavController extends GetxController {
  final selectedIndex = 0.obs;

  void changeTabIndex(int index) {
    selectedIndex.value = index;
  }

  /// Handles the Android back button press on the main navigation screen.
  /// If the user is on a tab other than the first one (Home), it navigates
  /// back to the Home tab. Otherwise, it allows the app to exit.
  Future<bool> onWillPop() async {
    if (selectedIndex.value != 0) {
      changeTabIndex(0); // Go back to the Home tab
      return false; // Prevent app from closing
    } else {
      return true; // Allow app to close
    }
  }
}
