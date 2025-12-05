import 'package:get/get.dart';
import '../services/auth_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // StorageService is already initialized in main.dart
    // Now we can safely initialize services that depend on it.
    Get.put(AuthService(), permanent: true);
  }
}
