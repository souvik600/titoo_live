import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart' as get_x;
import 'storage_service.dart';

class ApiService extends get_x.GetxService {
  late Dio _dio;

  final String baseUrl = 'http://188.166.176.26:4000/api';

  static ApiService get to => get_x.Get.find<ApiService>();

  Future<ApiService> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Add logging interceptor for debugging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        error: true,
        logPrint: (obj) => print('API Log: $obj'),
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = StorageService.to.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          print('📤 API Request: ${options.method} ${options.path}');
          print('📤 Headers: ${options.headers}');
          print('📤 Data: ${options.data}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('📥 API Response: ${response.statusCode}');
          print('📥 Data: ${response.data}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print('❌ API Error: ${e.message}');
          print('❌ Response: ${e.response?.data}');
          print('❌ Status Code: ${e.response?.statusCode}');

          if (e.response?.statusCode == 401) {
            StorageService.to.removeToken();
            get_x.Get.offAllNamed('/login');
          }
          return handler.next(e);
        },
      ),
    );

    return this;
  }

  // AUTH ENDPOINTS

  /// Email Login
  /// POST /auth/login
  Future<Response> login(String email, String password) async {
    return await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
  }

  /// Email Register
  /// POST /auth/register
  Future<Response> register({
    required String email,
    required String password,
    required String name,
    required String county,
    required String gender,
    required String phone,
  }) async {
    return await _dio.post('/auth/register', data: {
      'email': email,
      'password': password,
      'name': name,
      'county': county,
      'gender': gender,
      'phone': phone,
    });
  }

  /// Request OTP for phone authentication
  /// POST /auth/otp/request
  Future<Response> requestOtp(String phone) async {
    return await _dio.post('/auth/otp/request', data: {
      'phone': phone,
    });
  }

  /// Verify OTP and get token
  /// POST /auth/otp/verify
  Future<Response> verifyOtp(String phone, String code) async {
    return await _dio.post('/auth/otp/verify', data: {
      'phone': phone,
      'code': code,
    });
  }

  /// Social Login (Google, Facebook, Apple)
  /// POST /auth/social
  /// Provider: 'google', 'facebook', 'apple'
  Future<Response> socialLogin(String provider, String token) async {
    print('🔐 Social Login Request:');
    print('   Provider: $provider');
    print('   Token length: ${token.length}');

    return await _dio.post('/auth/social', data: {
      'provider': provider,
      'token': token,
    });
  }

  // ║                          PROFILE ENDPOINTS

  /// Get current user's profile
  /// GET /profile/me
  Future<Response> getMyProfile() async {
    return await _dio.get('/profile/me');
  }

  /// Update current user's profile with FormData (supports file upload)
  /// PUT /profile/me
  Future<Response> updateProfile({
    String? name,
    String? bio,
    String? location,
    String? privacy,
    String? county,
    String? gender,
    File? avatar,
  }) async {
    FormData formData = FormData.fromMap({
      if (name != null) 'name': name,
      if (bio != null) 'bio': bio,
      if (location != null) 'location': location,
      if (privacy != null) 'privacy': privacy,
      if (county != null) 'county': county,
      if (gender != null) 'gender': gender,
      if (avatar != null)
        'avatar': await MultipartFile.fromFile(
          avatar.path,
          filename: avatar.path.split('/').last,
        ),
    });

    return await _dio.put(
      '/profile/me',
      data: formData,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
      ),
    );
  }
  Future<Response> updateProfileWithData(Map<String, dynamic> data) async {
    return await _dio.put('/profile/me', data: data);
  }

  /// Update profile with raw FormData
  /// PUT /profile/me
  Future<Response> updateProfileWithFormData(FormData data) async {
    return await _dio.put(
      '/profile/me',
      data: data,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
      ),
    );
  }

  /// Change password
  /// POST /profile/me/change-password
  Future<Response> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    return await _dio.post('/profile/me/change-password', data: {
      'oldPassword': oldPassword,
      'newPassword': newPassword,
    });
  }

  /// Add user to blacklist
  /// POST /profile/me/blacklist/add
  Future<Response> addToBlacklist(String targetUserId) async {
    return await _dio.post('/profile/me/blacklist/add', data: {
      'targetUserId': targetUserId,
    });
  }

  /// Remove user from blacklist
  /// POST /profile/me/blacklist/remove
  Future<Response> removeFromBlacklist(String targetUserId) async {
    return await _dio.post('/profile/me/blacklist/remove', data: {
      'targetUserId': targetUserId,
    });
  }

  /// Get public profile by user ID
  /// GET /profile/:userId
  Future<Response> getPublicProfile(String userId) async {
    return await _dio.get('/profile/$userId');
  }

  // WALLET ENDPOINTS

  /// Get current user's wallet
  /// GET /wallet/me
  Future<Response> getMyWallet() async {
    return await _dio.get('/wallet/me');
  }

  /// Top up wallet
  /// POST /wallet/topup
  /// Currency: 'coins' or 'diamonds'
  Future<Response> topUpWallet({
    required String currency,
    required int amount,
    Map<String, dynamic>? meta,
  }) async {
    return await _dio.post('/wallet/topup', data: {
      'currency': currency,
      'amount': amount,
      if (meta != null) 'meta': meta,
    });
  }

  /// Send gift to another user
  /// POST /wallet/send-gift
  /// Currency: 'coins' or 'diamonds'
  Future<Response> sendGift({
    required String toUserId,
    required String currency,
    required int amount,
    required String giftId,
  }) async {
    return await _dio.post('/wallet/send-gift', data: {
      'toUserId': toUserId,
      'currency': currency,
      'amount': amount,
      'giftId': giftId,
    });
  }

  /// Get wallet transaction history
  /// GET /wallet/history
  Future<Response> getWalletHistory({
    int page = 1,
    int limit = 20,
  }) async {
    return await _dio.get('/wallet/history', queryParameters: {
      'page': page,
      'limit': limit,
    });
  }

  //  ADMIN ENDPOINTS

  /// Admin login
  /// POST /auth/admin/login
  Future<Response> adminLogin(String username, String password) async {
    return await _dio.post('/auth/admin/login', data: {
      'username': username,
      'password': password,
    });
  }



  //                          HELPER METHODS

  /// Test backend connectivity
  Future<bool> testConnection() async {
    try {
      final response = await _dio.get(
        '/health',
        options: Options(
          receiveTimeout: const Duration(seconds: 5),
          sendTimeout: const Duration(seconds: 5),
        ),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Backend connection test failed: $e');
      return false;
    }
  }

  /// Generic GET request
  Future<Response> get(
      String path, {
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// Generic POST request
  Future<Response> post(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// Generic PUT request
  Future<Response> put(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// Generic DELETE request
  Future<Response> delete(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }
}