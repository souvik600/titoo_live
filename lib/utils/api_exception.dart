class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => message;

  factory ApiException.fromDioError(dynamic error) {
    if (error.response != null) {
      final data = error.response?.data;
      String message = 'Something went wrong';

      if (data is Map<String, dynamic>) {
        message = data['message'] ?? data['error'] ?? message;
      } else if (data is String) {
        message = data;
      }

      return ApiException(
        message: message,
        statusCode: error.response?.statusCode,
        data: data,
      );
    }

    return ApiException(
      message: error.message ?? 'Network error occurred',
    );
  }
}