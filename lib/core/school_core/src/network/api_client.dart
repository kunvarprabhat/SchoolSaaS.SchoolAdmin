import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../constants/api_endpoints.dart';
import '../errors/app_exception.dart';
import '../models/auth_session.dart';
import '../storage/session_storage.dart';

/// Shared Dio API client with JWT injection, tenant header, and unified error mapping.
class ApiClient {
  final Dio _dio;
  final SessionStorage _storage;

  ApiClient({required SessionStorage storage})
      : _storage = storage,
        _dio = Dio(
          BaseOptions(
            baseUrl: AppConfig.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 20),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.baseUrl = AppConfig.baseUrl;
          final token = await _storage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final schoolId = _storage.getSchoolId();
          if (schoolId != null && schoolId > 0) {
            options.headers['X-School-Id'] = schoolId.toString();
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await _storage.clear();
          }
          return handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final res = await post<Map<String, dynamic>>(
      ApiEndpoints.login,
      data: {
        'userId': email.trim(),
        'password': password.trim(),
        'deviceType': 'FlutterMobileApp',
        'ipAddress': '',
      },
    );
    final body = res.data ?? const <String, dynamic>{};
    if (body['success'] == false || body['Success'] == false) {
      throw AppException(
        (body['message'] ?? body['Message'] ?? 'Invalid credentials.').toString(),
      );
    }
    final session = AuthSession.fromLoginResponse(body);
    if (session.token.isEmpty) {
      throw const AppException('Invalid login response from server.');
    }
    return session;
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw AppException.fromDioError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post<T>(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw AppException.fromDioError(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.put<T>(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw AppException.fromDioError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.delete<T>(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw AppException.fromDioError(e);
    }
  }

  /// Convenience helper that extracts a list of records from SchoolWeb_Api responses.
  Future<List<Map<String, dynamic>>> fetchList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final res = await get<dynamic>(path, queryParameters: queryParameters);
    final body = res.data;
    dynamic candidate = body;
    if (body is Map) {
      candidate = body['data'] ?? body['Data'] ?? body['items'] ?? body['Items'];
      if (candidate is Map) {
        candidate = candidate['items'] ?? candidate['Items'] ?? candidate['records'] ?? candidate['data'];
      }
    }
    if (candidate is List) {
      return candidate
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
    }
    return const [];
  }
}
