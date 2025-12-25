import 'package:get/get.dart';
import '../../live/controllers/live_controller.dart';
import '../../live/controllers/live_viewer_controller.dart';
import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LiveController>(() => LiveController());
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<LiveViewerController>(() => LiveViewerController());
  }
}
