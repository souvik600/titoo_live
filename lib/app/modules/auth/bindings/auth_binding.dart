import 'package:get/get.dart';
import 'package:titoo_live/app/modules/auth/controllers/auth_controller.dart';
import 'package:titoo_live/app/modules/auth/controllers/phone_auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AuthController());
    Get.lazyPut(() => PhoneAuthController());
  }
}
