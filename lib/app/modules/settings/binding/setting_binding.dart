import 'package:get/get.dart';
import '../controllers/change_password_controller.dart';
import '../controllers/create_password_controller.dart';
import '../controllers/linked_accounts_controller.dart';

class SettingBinding extends Bindings {
  @override
  void dependencies() {
    // Get userId from arguments with null safety
    final String userId = Get.arguments as String? ?? '';

    Get.lazyPut<CreatePasswordController>(
          () => CreatePasswordController(userId: userId),
    );
    Get.lazyPut<ChangePasswordController>(
          () => ChangePasswordController(),
    );
    Get.lazyPut<LinkedAccountsController>(
          () => LinkedAccountsController(),
    );
  }
}