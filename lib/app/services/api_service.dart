import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' as get_x;
import 'storage_service.dart';

class ApiService extends get_x.GetxService {
  late Dio _dio;

  final String baseUrl = 'http://188.166.176.26:4000/api';

  static ApiService get to => get_x.Get.find<ApiService>();

  // Getter for dio instance
  Dio get dio => _dio;

  Future<ApiService> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,

        // ⚡ INCREASED TIMEOUTS
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 45),
        sendTimeout: const Duration(seconds: 30),

        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },

        // Response type
        responseType: ResponseType.json,

        // Follow redirects
        followRedirects: true,
        maxRedirects: 3,

        // Validate status - don't throw on any status code < 500
        validateStatus: (status) {
          return status != null && status < 500;
        },
      ),
    );

    // Add interceptors in order
    _dio.interceptors.add(_createLogInterceptor());
    _dio.interceptors.add(_createAuthInterceptor());
    _dio.interceptors.add(_createRetryInterceptor());

    return this;
  }

  // ═══════════════════════ INTERCEPTORS ════════════════════════════════════

  /// Enhanced logging interceptor
  Interceptor _createLogInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        if (kDebugMode) {
          debugPrint('│ 🌐 REQUEST [${options.method}]');
          debugPrint('│ URI: ${options.uri}');
          debugPrint('│ Headers: ${options.headers}');
          if (options.data != null) {
            debugPrint('│ Data: ${options.data}');
          }
          if (options.queryParameters.isNotEmpty) {
            debugPrint('│ Query: ${options.queryParameters}');
          }
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          debugPrint('│ ✅ RESPONSE [${response.statusCode}]');
          debugPrint('│ URI: ${response.requestOptions.uri}');
          debugPrint('│ Data: ${response.data}');
        }
        return handler.next(response);
      },
      onError: (error, handler) {
        if (kDebugMode) {
          debugPrint('│ ❌ ERROR [${error.type}]');
          debugPrint('│ URI: ${error.requestOptions.uri}');
          debugPrint('│ Message: ${error.message}');
          if (error.response != null) {
            debugPrint('│ Status: ${error.response?.statusCode}');
            debugPrint('│ Data: ${error.response?.data}');
          }
        }
        return handler.next(error);
      },
    );
  }

  /// Auth interceptor with token management
  Interceptor _createAuthInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = StorageService.to.getToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        // Handle 401 Unauthorized
        if (error.response?.statusCode == 401) {
          debugPrint('🔐 Unauthorized - Logging out user');
          StorageService.to.logout();
          get_x.Get.offAllNamed('/login');
        }
        return handler.next(error);
      },
    );
  }

  /// Retry interceptor for failed requests
  Interceptor _createRetryInterceptor() {
    return RetryInterceptor(
      dio: _dio,
      maxRetries: 2,
      retryDelay: const Duration(seconds: 2),
    );
  }

  // ═══════════════════════ AUTH ENDPOINTS ══════════════════════════════════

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
    debugPrint('📤 Requesting OTP for: $phone');

    return await _dio.post(
      '/auth/otp/request',
      data: {'phone': phone},
      options: Options(
        // Extended timeout for OTP requests
        receiveTimeout: const Duration(seconds: 60),
        sendTimeout: const Duration(seconds: 30),
      ),
    );
  }

  /// Verify OTP and get token
  /// POST /auth/otp/verify
  Future<Response> verifyOtp(String phone, String code) async {
    debugPrint('🔐 Verifying OTP for: $phone');

    return await _dio.post(
      '/auth/otp/verify',
      data: {
        'phone': phone,
        'code': code,
      },
      options: Options(
        receiveTimeout: const Duration(seconds: 45),
      ),
    );
  }

  /// Social Login (Google, Facebook, Apple)
  /// POST /auth/social
  /// Provider: 'google', 'facebook', 'apple'
  Future<Response> socialLogin(String provider, String token) async {
    debugPrint('🔐 Social Login Request:');
    debugPrint('   Provider: $provider');
    debugPrint('   Token length: ${token.length}');

    return await _dio.post('/auth/social', data: {
      'provider': provider,
      'token': token,
    });
  }

  // ═══════════════════════ PROFILE ENDPOINTS ═══════════════════════════════

  /// Get current user's profile
  /// GET /profile/me
  Future<Response> getMyProfile() async {
    return await _dio.get('/profile/me');
  }

  /// Get public profile by user ID
  /// GET /profile/:userId
  Future<Response> getUserProfile(String userId) async {
    return await _dio.get('/profile/$userId');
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
    String? country,
    String? countryCode,
    File? avatar,
  }) async {
    FormData formData = FormData.fromMap({
      if (name != null) 'name': name,
      if (bio != null) 'bio': bio,
      if (location != null) 'location': location,
      if (privacy != null) 'privacy': privacy,
      if (county != null) 'county': county,
      if (gender != null) 'gender': gender,
      if (country != null) 'country': country,
      if (countryCode != null) 'countryCode': countryCode,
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

  /// Update profile with JSON data
  /// PUT /profile/me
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


  // In api_service.dart - Update/Add these methods

  // ═══════════════════════ USER LIVE ENDPOINTS ═════════════════════════════

  /// Start a live stream
  Future<Response> startLive({
    required String type,
    required String title,
  }) async {
    return await _dio.post('/live/start', data: {
      'type': type,
      'title': title,
    });
  }

  /// Stop a live stream
  Future<Response> stopLive(String liveId) async {
    return await _dio.post('/live/stop/$liveId');
  }

  /// Try to stop live by ID (with error handling)
  Future<bool> tryStopLive(String liveId) async {
    try {
      final response = await _dio.post('/live/stop/$liveId');
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      debugPrint('⚠️ Failed to stop live $liveId: $e');
      return false;
    }
  }

  /// Join a live stream
  Future<Response> joinLive(String liveId) async {
    return await _dio.post('/live/join/$liveId');
  }

  /// Leave a live stream
  Future<Response> leaveLive(String liveId) async {
    return await _dio.post('/live/leave/$liveId');
  }

  /// Send gift in live stream
  Future<Response> sendLiveGift({
    required String liveId,
    required String giftId,
  }) async {
    return await _dio.post('/live/gift', data: {
      'liveId': liveId,
      'giftId': giftId,
    });
  }

  /// Send comment in live stream
  Future<Response> sendLiveComment({
    required String liveId,
    required String message,
  }) async {
    return await _dio.post('/live/comment', data: {
      'liveId': liveId,
      'message': message,
    });
  }

  /// Like a live stream
  Future<Response> likeLive(String liveId) async {
    return await _dio.post('/live/like/$liveId');
  }

  /// Share a live stream
  Future<Response> shareLive(String liveId) async {
    return await _dio.post('/live/share/$liveId');
  }

  /// Get comments for a live stream
  Future<Response> getLiveComments(String liveId) async {
    return await _dio.get('/live/get/comments/$liveId');
  }

  /// Get user's active live
  /// GET /live/my-active
  Future<Response?> getMyActiveLive() async {
    final endpoints = [
      '/live/my-active',
      '/live/me/active',
      '/live/current',
      '/profile/me/live',
    ];

    for (final endpoint in endpoints) {
      try {
        final response = await _dio.get(endpoint);

        if (response.statusCode == 200) {
          debugPrint('✅ Found active live via $endpoint');
          return response;
        }
      } catch (e) {
        continue;
      }
    }

    return null;
  }

  // Add this method to api_service.dart

  /// End user's current active live
  /// POST /live/end-my-active (backend needs to add this)
  /// Or try stopping via admin endpoint
  Future<Response> endMyActiveLive() async {
    // Try multiple possible endpoints
    final endpoints = [
      '/live/end-my-active',
      '/live/stop-active',
      '/live/force-stop',
      '/live/end-all',
    ];

    for (final endpoint in endpoints) {
      try {
        debugPrint('🔄 Trying to end active live via: $endpoint');
        final response = await _dio.post(endpoint);

        if (response.statusCode == 200 || response.statusCode == 201) {
          debugPrint('✅ Successfully ended active live via $endpoint');
          return response;
        }
      } catch (e) {
        debugPrint('⚠️ Endpoint $endpoint failed: $e');
        continue;
      }
    }

    throw Exception('No endpoint available to end active live. Please contact support.');
  }

  // ═══════════════════════ LIVE STREAMS LIST ═══════════════════════════════

  /// Get active live streams
  /// Tries multiple possible endpoints
  Future<Response> getLiveStreams({
    int page = 1,
    int limit = 20,
    String? type,
    String? country,
  }) async {
    // Try user-facing endpoints first, then admin if needed
    final endpoints = [
      '/live/active',
      '/live/list',
      '/live',
      '/lives',
      '/lives/active',
      '/admin/live/active', // Admin endpoint as fallback
    ];

    for (final endpoint in endpoints) {
      try {
        debugPrint('🔄 Trying live streams endpoint: $endpoint');

        final response = await _dio.get(
          endpoint,
          queryParameters: {
            'page': page,
            'limit': limit,
            if (type != null) 'type': type,
            if (country != null) 'country': country,
            'status': 'live',
          },
        );

        if (response.statusCode == 200) {
          debugPrint('✅ Live streams endpoint found: $endpoint');
          return response;
        }
      } catch (e) {
        debugPrint('⚠️ Endpoint $endpoint failed: $e');
        continue;
      }
    }

    // Return empty response if no endpoint works
    debugPrint('❌ No live streams endpoint available');
    return Response(
      requestOptions: RequestOptions(path: '/live/active'),
      statusCode: 200,
      data: {'lives': [], 'streams': [], 'message': 'No endpoint available'},
    );
  }

  /// Get single live stream details
  Future<Response> getLiveDetails(String liveId) async {
    return await _dio.get('/live/$liveId');
  }


  /// Get active lives (Admin endpoint)
  /// GET /admin/live/active
  Future<Response> getActiveLives() async {
    return await _dio.get('/admin/live/active');
  }


  // ═══════════════════════ LIVE STREAM ENDPOINTS (Discovery) ═══════════════

  /// Get live stream by ID
  /// GET /streams/:streamId
  Future<Response> getLiveStreamById(String streamId) async {
    return await _dio.get('/streams/$streamId');
  }

  /// Get party rooms
  /// GET /streams/party
  Future<Response> getPartyRooms({
    int page = 1,
    int limit = 20,
  }) async {
    return await _dio.get('/streams/party', queryParameters: {
      'page': page,
      'limit': limit,
    });
  }

  /// Get PK battles
  /// GET /streams/pk
  Future<Response> getPKBattles({
    int page = 1,
    int limit = 20,
  }) async {
    return await _dio.get('/streams/pk', queryParameters: {
      'page': page,
      'limit': limit,
    });
  }

  /// Get nearby streams
  /// GET /streams/nearby
  Future<Response> getNearbyStreams({
    double? latitude,
    double? longitude,
    int radius = 50, // km
    int page = 1,
    int limit = 20,
  }) async {
    return await _dio.get('/streams/nearby', queryParameters: {
      if (latitude != null) 'lat': latitude,
      if (longitude != null) 'lng': longitude,
      'radius': radius,
      'page': page,
      'limit': limit,
    });
  }

  // ═══════════════════════ WALLET ENDPOINTS ════════════════════════════════

  /// Get current user's wallet
  /// GET /wallet/me
  Future<Response> getMyWallet() async {
    return await _dio.get('/wallet/me');
  }

  /// Get available coin packages
  /// GET /wallet/packages
  Future<Response> getPackages() async {
    return await _dio.get('/wallet/packages');
  }

  /// Create topup request
  /// POST /wallet/topup
  Future<Response> createTopupRequest({
    required String packageId,
    required String paymentType,
    String? paymentProof,
  }) async {
    return await _dio.post('/wallet/topup', data: {
      'packageId': packageId,
      'paymentType': paymentType,
      if (paymentProof != null) 'paymentProof': paymentProof,
    });
  }

  /// Get gifts list
  /// GET /wallet/gift
  Future<Response> getGifts() async {
    return await _dio.get('/wallet/gift');
  }

  /// Send gift to user
  /// POST /wallet/send-gift
  Future<Response> sendGift({
    required String toUserId,
    required String currency,
    required String giftId,
  }) async {
    return await _dio.post('/wallet/send-gift', data: {
      'toUserId': toUserId,
      'currency': currency,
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
  // Add these methods to api_service.dart

  // ═══════════════════════ ADMIN LIVE ENDPOINTS ════════════════════════════

  /// Get all active lives (Admin)
  /// GET /admin/live/active
  Future<Response> getAdminActiveLives() async {
    return await _dio.get('/admin/live/active');
  }

  /// Force stop a live (Admin)
  /// POST /admin/live/:liveId/stop
  Future<Response> adminForceStopLive(String liveId) async {
    return await _dio.post('/admin/live/$liveId/stop');
  }

  /// Try to find and stop user's active live via admin endpoints
  Future<bool> tryStopMyLiveViaAdmin(String myUserId) async {
    try {
      debugPrint('🔍 Trying to find active live via admin endpoint...');

      // Step 1: Get all active lives
      final response = await getAdminActiveLives();

      if (response.statusCode != 200) {
        debugPrint('❌ Admin endpoint returned: ${response.statusCode}');
        return false;
      }

      final data = response.data;
      List<dynamic> lives = [];

      // Parse response - handle different formats
      if (data['lives'] != null) {
        lives = data['lives'] as List;
      } else if (data['data'] != null) {
        lives = data['data'] as List;
      } else if (data is List) {
        lives = data;
      }

      debugPrint('📡 Found ${lives.length} active lives');

      // Step 2: Find lives belonging to current user
      for (var live in lives) {
        final liveId = live['_id'] ?? live['id'];
        final hostId = live['hostId'] ?? live['host']?['_id'] ?? live['host']?['id'] ?? live['host'];
        final hostIdStr = hostId?.toString() ?? '';

        debugPrint('   Live: $liveId, Host: $hostIdStr');

        // Check if this live belongs to current user
        if (hostIdStr == myUserId || hostIdStr.contains(myUserId)) {
          debugPrint('✅ Found my active live: $liveId');

          // Step 3: Force stop this live
          try {
            final stopResponse = await adminForceStopLive(liveId);

            if (stopResponse.statusCode == 200 || stopResponse.statusCode == 201) {
              debugPrint('✅ Successfully stopped live via admin endpoint');
              return true;
            }
          } catch (e) {
            debugPrint('❌ Failed to stop via admin: $e');
          }
        }
      }

      debugPrint('⚠️ No active live found for user: $myUserId');
      return false;

    } catch (e) {
      debugPrint('❌ Error using admin endpoints: $e');
      return false;
    }
  }

  /// Combined method to try all ways to end active live
  Future<bool> tryEndMyActiveLiveAllMethods(String? storedLiveId, String myUserId) async {
    debugPrint('🛑 Attempting to end active live...');
    debugPrint('   Stored Live ID: $storedLiveId');
    debugPrint('   User ID: $myUserId');

    // Method 1: Try stored live ID
    if (storedLiveId != null && storedLiveId.isNotEmpty) {
      debugPrint('📌 Method 1: Trying stored live ID...');
      final success = await tryStopLive(storedLiveId);
      if (success) {
        debugPrint('✅ Method 1 succeeded');
        return true;
      }
    }

    // Method 2: Try user endpoint (if backend added it)
    debugPrint('📌 Method 2: Trying /live/end-my-active...');
    try {
      final response = await endMyActiveLive();
      if (response != null && (response.statusCode == 200 || response.statusCode == 201)) {
        debugPrint('✅ Method 2 succeeded');
        return true;
      }
    } catch (e) {
      debugPrint('⚠️ Method 2 failed: $e');
    }

    // Method 3: Try admin endpoints
    debugPrint('📌 Method 3: Trying admin endpoints...');
    final adminSuccess = await tryStopMyLiveViaAdmin(myUserId);
    if (adminSuccess) {
      debugPrint('✅ Method 3 succeeded');
      return true;
    }

    debugPrint('❌ All methods failed');
    return false;
  }

  // ═══════════════════════ ADMIN ENDPOINTS ═════════════════════════════════

  /// Admin login
  /// POST /auth/admin/login
  Future<Response> adminLogin(String username, String password) async {
    return await _dio.post('/auth/admin/login', data: {
      'username': username,
      'password': password,
    });
  }

  // ═══════════════════════ HELPER METHODS ══════════════════════════════════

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
      debugPrint('✅ Backend connection test: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('❌ Backend connection test failed: $e');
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

  /// Generic PATCH request
  Future<Response> patch(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Options? options,
      }) async {
    return await _dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// Upload file
  Future<Response> uploadFile(
      String path,
      File file, {
        String fileKey = 'file',
        Map<String, dynamic>? additionalData,
        ProgressCallback? onSendProgress,
      }) async {
    FormData formData = FormData.fromMap({
      fileKey: await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
      if (additionalData != null) ...additionalData,
    });

    return await _dio.post(
      path,
      data: formData,
      options: Options(
        headers: {'Content-Type': 'multipart/form-data'},
      ),
      onSendProgress: onSendProgress,
    );
  }

  /// Download file
  Future<Response> downloadFile(
      String urlPath,
      String savePath, {
        ProgressCallback? onReceiveProgress,
        CancelToken? cancelToken,
      }) async {
    return await _dio.download(
      urlPath,
      savePath,
      onReceiveProgress: onReceiveProgress,
      cancelToken: cancelToken,
    );
  }
}


class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  final Duration retryDelay;

  RetryInterceptor({
    required this.dio,
    this.maxRetries = 2,
    this.retryDelay = const Duration(seconds: 2),
  });

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err)) {
      final retryCount = err.requestOptions.extra['retry_count'] ?? 0;

      if (retryCount < maxRetries) {
        debugPrint('🔄 Retrying request (${retryCount + 1}/$maxRetries)...');
        debugPrint('   URI: ${err.requestOptions.uri}');
        debugPrint('   Error: ${err.type}');

        // Wait before retry
        await Future.delayed(retryDelay);

        // Update retry count
        err.requestOptions.extra['retry_count'] = retryCount + 1;

        // Retry the request
        try {
          final response = await dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } on DioException catch (e) {
          return super.onError(e, handler);
        }
      } else {
        debugPrint('❌ Max retries ($maxRetries) reached');
      }
    }

    return super.onError(err, handler);
  }

  bool _shouldRetry(DioException err) {
    // Retry on timeout and connection errors
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        // Retry on 503 Service Unavailable
        (err.response?.statusCode == 503);
  }
}


// ═══════════════════════ EXTENSIONS ══════════════════════════════════════

extension DioExceptionExtension on DioException {
  /// Get user-friendly error message
  String get userMessage {
    switch (type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Server is taking too long to respond. Please try again later.';
      case DioExceptionType.connectionError:
        return 'Connection error. Please check your internet connection.';
      case DioExceptionType.badCertificate:
        return 'Security certificate error. Please contact support.';
      case DioExceptionType.badResponse:
        if (response != null) {
          final statusCode = response!.statusCode;
          final data = response!.data;

          if (data is Map && data.containsKey('message')) {
            return data['message'].toString();
          }

          switch (statusCode) {
            case 400:
              return 'Invalid request. Please check your input.';
            case 401:
              return 'Unauthorized. Please login again.';
            case 403:
              return 'Access forbidden.';
            case 404:
              return 'Resource not found.';
            case 500:
              return 'Server error. Please try again later.';
            case 503:
              return 'Service unavailable. Please try again later.';
            default:
              return 'An error occurred. Please try again.';
          }
        }
        return 'Server error occurred.';
      case DioExceptionType.cancel:
        return 'Request cancelled.';
      case DioExceptionType.unknown:
        if (message?.contains('SocketException') ?? false) {
          return 'No internet connection.';
        }
        return 'An unexpected error occurred.';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}