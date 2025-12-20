import 'package:get/get.dart';
import 'package:titoo_live/app/modules/chat/controllers/chat_controller.dart';
import 'package:titoo_live/app/modules/explore/controllers/explore_controller.dart'; // Corrected import
import 'package:titoo_live/app/modules/home/controllers/home_controller.dart';
import 'package:titoo_live/app/modules/live/controllers/live_controller.dart';
import 'package:titoo_live/app/modules/profile/controllers/profile_controller.dart';
import '../controllers/bottom_nav_controller.dart';

class BottomNavBinding extends Bindings {
  @override
  void dependencies() {
    // Controller for the navigation bar itself
    Get.lazyPut(() => BottomNavController());

    // Controllers for each of the tabs
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => ExploreController()); // Injects the controller, not the view
    Get.lazyPut(() => ChatController());
    Get.lazyPut(() => LiveController());
    Get.lazyPut(() => ProfileController());
  }
}
