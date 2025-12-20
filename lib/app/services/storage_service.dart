import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../data/models/user_model.dart';

class StorageService extends GetxService {
  late GetStorage _box;

  static StorageService get to => Get.find<StorageService>();

  // Storage Keys
  static const String _tokenKey = 'auth_token';
  static const String _adminTokenKey = 'admin_token';
  static const String _userKey = 'user_data';
  static const String _isFirstTimeKey = 'is_first_time';
  static const String _rememberEmailKey = 'remember_email';

  Future<StorageService> init() async {
    await GetStorage.init();
    _box = GetStorage();
    return this;
  }

  // ═══════════════════════ TOKEN MANAGEMENT ═══════════════════════════════

  void saveToken(String token) {
    _box.write(_tokenKey, token);
  }

  String? getToken() {
    return _box.read<String>(_tokenKey);
  }

  void removeToken() {
    _box.remove(_tokenKey);
  }

  bool get isLoggedIn {
    final token = getToken();
    return token != null && token.isNotEmpty;
  }

  // ═══════════════════════ ADMIN TOKEN ═════════════════════════════════════

  void saveAdminToken(String token) {
    _box.write(_adminTokenKey, token);
  }

  String? getAdminToken() {
    return _box.read<String>(_adminTokenKey);
  }

  void removeAdminToken() {
    _box.remove(_adminTokenKey);
  }

  // ═══════════════════════ USER DATA ═══════════════════════════════════════

  void saveUser(UserModel user) {
    _box.write(_userKey, jsonEncode(user.toJson()));
  }

  UserModel? getUser() {
    final userData = _box.read<String>(_userKey);
    if (userData != null) {
      try {
        return UserModel.fromJson(jsonDecode(userData));
      } catch (e) {
        print('Error parsing user data: $e');
        return null;
      }
    }
    return null;
  }

  void removeUser() {
    _box.remove(_userKey);
  }

  // ═══════════════════════ APP SETTINGS ════════════════════════════════════

  bool get isFirstTime => _box.read<bool>(_isFirstTimeKey) ?? true;

  void setFirstTimeDone() {
    _box.write(_isFirstTimeKey, false);
  }

  void saveRememberEmail(String email) {
    _box.write(_rememberEmailKey, email);
  }

  String? getRememberEmail() {
    return _box.read<String>(_rememberEmailKey);
  }

  void removeRememberEmail() {
    _box.remove(_rememberEmailKey);
  }

  // ═══════════════════════ CLEAR DATA ══════════════════════════════════════

  void logout() {
    removeToken();
    removeUser();
  }

  void clearAll() {
    _box.erase();
  }
}