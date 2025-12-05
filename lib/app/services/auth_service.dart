import 'package:get/get.dart';
import 'storage_service.dart';

class AuthService extends GetxService {
  final StorageService _storageService = Get.find<StorageService>();

  final isLoggedIn = false.obs;
  final currentUser = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
  }

  void _checkAuthStatus() {
    final token = _storageService.getToken();
    if (token != null) {
      isLoggedIn.value = true;
      currentUser.value = _storageService.getUserData();
    }
  }

  Future<bool> login({
    required String userId,
    required String password,
  }) async {
    try {
      // TODO: Implement actual API call
      // For now, simulate API call
      await Future.delayed(const Duration(seconds: 2));

      // Simulate successful login
      final token = 'dummy_token_${DateTime.now().millisecondsSinceEpoch}';
      final userData = {
        'user_id': userId,
        'nickname': 'Test User',
        'email': 'test@example.com',
      };

      _storageService.saveToken(token);
      _storageService.saveUserId(userId);
      _storageService.saveUserData(userData);

      isLoggedIn.value = true;
      currentUser.value = userData;

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> signup({
    required String userId,
    required String nickname,
    required String region,
    required String gender,
  }) async {
    try {
      // TODO: Implement actual API call
      await Future.delayed(const Duration(seconds: 2));

      // Simulate successful signup
      final token = 'dummy_token_${DateTime.now().millisecondsSinceEpoch}';
      final userData = {
        'user_id': userId,
        'nickname': nickname,
        'region': region,
        'gender': gender,
      };

      _storageService.saveToken(token);
      _storageService.saveUserId(userId);
      _storageService.saveUserData(userData);

      isLoggedIn.value = true;
      currentUser.value = userData;

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> verifyPhone({
    required String phoneNumber,
    required String otp,
  }) async {
    try {
      // TODO: Implement actual API call
      await Future.delayed(const Duration(seconds: 2));
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    _storageService.removeToken();
    _storageService.removeUserId();
    _storageService.removeUserData();

    isLoggedIn.value = false;
    currentUser.value = null;
  }

  String? get token => _storageService.getToken();
  String? get userId => _storageService.getUserId();
}