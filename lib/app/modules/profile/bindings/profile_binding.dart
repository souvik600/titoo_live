import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../controllers/user_profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(
      () => ProfileController(),
      fenix: true, // This will recreate the controller if it was disposed.
    );
    Get.lazyPut<UserProfileController>(() => UserProfileController());
  }
}
