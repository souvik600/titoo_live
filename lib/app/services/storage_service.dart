import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StorageService extends GetxService {
  static StorageService get to => Get.find();
  late final GetStorage _box;

  Future<StorageService> init() async {
    await GetStorage.init();
    _box = GetStorage();
    return this;
  }

  T? read<T>(String key) {
    return _box.read<T>(key);
  }

  void write(String key, dynamic value) {
    _box.write(key, value);
  }

  void remove(String key) {
    _box.remove(key);
  }
  
  // Helper methods for common data
  String? getToken() => read<String>('auth_token');
  void saveToken(String token) => write('auth_token', token);
  void removeToken() => remove('auth_token');
  
  String? getUserId() => read<String>('user_id');
  void saveUserId(String userId) => write('user_id', userId);
  void removeUserId() => remove('user_id');
  
  Map<String, dynamic>? getUserData() => read<Map<String, dynamic>>('user_data');
  void saveUserData(Map<String, dynamic> userData) => write('user_data', userData);
  void removeUserData() => remove('user_data');
}
