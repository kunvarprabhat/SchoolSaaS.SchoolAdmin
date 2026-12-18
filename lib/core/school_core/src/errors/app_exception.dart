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

    final serverMessage = _extractMessage(data);
    if (serverMessage != null) {
      final path = error.requestOptions.path;
      if (path.contains('/api/Student/Create') && serverMessage == 'Unable to add data.') {
        return AppException(
          'Student could not be added right now because of a server error. Please tell your school administrator.',
          statusCode: code,
        );
      }
      return AppException(_friendlyMessage(serverMessage), statusCode: code);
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

  /// Reads the real message from SchoolWeb_Api error bodies. The outer
  /// `message` is often just "Success", while the real text sits in
  /// `data.error.message` or `data.message`.
  static String? _extractMessage(dynamic data) {
    if (data is! Map) return null;

    final nested = data['data'];
    if (nested is Map) {
      final nestedError = nested['error'];
      if (nestedError is Map) {
        final m = nestedError['message'];
        if (m is String && m.trim().isNotEmpty) return m;
      }
      final nestedMessage = nested['message'];
      if (nestedMessage is String &&
          nestedMessage.trim().isNotEmpty &&
          nestedMessage.trim().toLowerCase() != 'success' &&
          nested['success'] == false) {
        return nestedMessage;
      }
    }

    final error = data['error'];
    if (error is Map) {
      final m = error['message'];
      if (m is String && m.trim().isNotEmpty) return m;
    }

    for (final key in ['message', 'Message']) {
      final v = data[key];
      if (v is String) {
        final trimmed = v.trim();
        if (trimmed.isNotEmpty && trimmed.toLowerCase() != 'success') {
          return trimmed;
        }
      }
    }
    return null;
  }

  static String _friendlyMessage(String message) {
    if (message.contains('Class.ClassTeacher')) {
      return 'Class edit is not available right now because of a server error. Please tell your school administrator.';
    }
    if (message.contains('already exists in the selected state')) {
      return 'Student could not be added right now because of a server error. Please tell your school administrator.';
    }
    if (message.contains('IX_Employees_EmployeeCode') || message.contains('IX_Employees_Email')) {
      return 'This employee code or email already exists. Please use a different value.';
    }
    return message;
  }

  @override
  String toString() => message;
}
