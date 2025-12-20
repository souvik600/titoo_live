import 'package:get/get.dart';
import 'package:titoo_live/app/modules/auth/controllers/auth_controller.dart';
import '../controllers/login_controller.dart';
import '../controllers/signup_controller.dart';
import '../controllers/signup_phone_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthController());
    // Get.lazyPut(()=>LoginController());
    // Get.lazyPut(()=>SignupController());
    // Get.lazyPut(()=>SignupPhoneController());
  }
}
