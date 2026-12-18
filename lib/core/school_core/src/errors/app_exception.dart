import 'package:dio/dio.dart';

/// Unified API/network exception shared across all SchoolSaaS apps.
class AppException implements Exception {
  final String message;
  final int? statusCode;

  /// True for timeout and connection errors.
  final bool isNetworkError;

  const AppException(this.message, {this.statusCode, this.isNetworkError = false});

  factory AppException.fromDioError(DioException error) {
    final code = error.response?.statusCode;
    final data = error.response?.data;

    if (data is Map && data['message'] is String && (data['message'] as String).isNotEmpty) {
      return AppException(data['message'] as String, statusCode: code);
    }
    if (data is Map && data['Message'] is String && (data['Message'] as String).isNotEmpty) {
      return AppException(data['Message'] as String, statusCode: code);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return AppException('Server timeout. Please check your internet connection.', statusCode: code, isNetworkError: true);
      case DioExceptionType.connectionError:
        return AppException('Unable to reach SchoolSaaS API server.', statusCode: code, isNetworkError: true);
      default:
        break;
    }

    if (code == 401) {
      return const AppException('Session expired or invalid credentials.', statusCode: 401);
    }
    if (code == 403) {
      return const AppException('You do not have permission to access this resource.', statusCode: 403);
    }
    if (code != null && code >= 500) {
      return AppException('Server error ($code). Please try again shortly.', statusCode: code);
    }

    return AppException(error.message ?? 'Unexpected error occurred.', statusCode: code);
  }

  @override
  String toString() => message;
}
