import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../constants/api_endpoints.dart';
import '../errors/app_exception.dart';
import '../models/auth_session.dart';
import '../storage/session_storage.dart';

/// Shared Dio API client with JWT injection, tenant header, unified error
/// mapping, and an offline cache for list requests.
class ApiClient {
  static String activeLanguageCode = 'en';
  final Dio _dio;
  final SessionStorage _storage;
  final SharedPreferences? _prefs;
  bool _isRefreshing = false;

  /// Called after the session is cleared because the token refresh failed.
  void Function()? onSessionExpired;

  /// True when the last list request was served from saved local data.
  final ValueNotifier<bool> servingCachedData = ValueNotifier<bool>(false);

  ApiClient({
    required SessionStorage storage,
    SharedPreferences? prefs,
  })  : _storage = storage,
        _prefs = prefs,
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
            options.headers['X-SchoolRegistrationId'] = schoolId.toString();
          }
          if (!options.headers.containsKey('Accept-Language')) {
            options.headers['Accept-Language'] = activeLanguageCode;
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401 &&
              !_isRefreshing &&
              !error.requestOptions.path.contains(ApiEndpoints.refreshToken) &&
              !error.requestOptions.path.contains(ApiEndpoints.login)) {
            final refreshed = await _tryRefreshToken();
            if (refreshed) {
              final newToken = await _storage.getToken();
              if (newToken != null && newToken.isNotEmpty) {
                error.requestOptions.headers['Authorization'] = 'Bearer $newToken';
                try {
                  final retryRes = await _dio.fetch(error.requestOptions);
                  return handler.resolve(retryRes);
                } catch (_) {}
              }
            }
            await _storage.clear();
            onSessionExpired?.call();
          }
          return handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  Future<bool> _tryRefreshToken() async {
    _isRefreshing = true;
    try {
      final refreshToken = await _storage.getRefreshToken();
      final accessToken = await _storage.getToken();
      final userId = _storage.getUserId();
      if (refreshToken == null || refreshToken.isEmpty || accessToken == null || userId == null || userId.isEmpty) {
        return false;
      }
      final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.baseUrl));
      final res = await refreshDio.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: {
          'userId': userId,
          'accessToken': accessToken,
          'refreshToken': refreshToken,
        },
      );
      final body = res.data ?? const <String, dynamic>{};
      if (body['success'] == false || body['Success'] == false) {
        return false;
      }
      final session = AuthSession.fromLoginResponse(body);
      if (session.token.isEmpty) return false;
      await _storage.saveSession(session);
      return true;
    } catch (_) {
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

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

  String _cacheKey(String path, Map<String, dynamic>? queryParameters) {
    final params = <String, String>{};
    queryParameters?.forEach((k, v) => params[k] = '$v');
    final keys = params.keys.toList()..sort();
    final raw = '$path?${keys.map((k) => '$k=${params[k]}').join('&')}';
    return '${_storage.appPrefix}_cache_${base64Url.encode(utf8.encode(raw))}';
  }

  List<Map<String, dynamic>> _extractList(dynamic body) {
    dynamic candidate = body;
    if (body is Map) {
      candidate = body['data'] ?? body['Data'] ?? body['items'] ?? body['Items'];
      if (candidate is Map) {
        final nested = candidate['items'] ?? candidate['Items'] ?? candidate['records'] ?? candidate['data'];
        if (nested != null) candidate = nested;
      }
    }
    if (candidate is List) {
      return candidate
          .whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
          .toList();
    }
    // Endpoints that return one object (for example School Profile).
    if (candidate is Map) {
      final map = candidate.map((k, v) => MapEntry(k.toString(), v));
      if (map.isNotEmpty) return [map];
    }
    return const [];
  }

  Future<void> _writeCache(String key, List<Map<String, dynamic>> items) async {
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      await prefs.setString(key, jsonEncode(items));
    } catch (_) {
      // Cache write failure must never break a successful request.
    }
  }

  List<Map<String, dynamic>>? _readCache(String key) {
    final prefs = _prefs;
    if (prefs == null) return null;
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => e.map((k, v) => MapEntry(k.toString(), v)))
            .toList();
      }
    } catch (_) {}
    return null;
  }

  /// Fetches a list from SchoolWeb_Api. On a network error it returns saved
  /// data from the last successful call, when available.
  Future<List<Map<String, dynamic>>> fetchList(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final cacheKey = _cacheKey(path, queryParameters);
    try {
      final res = await get<dynamic>(path, queryParameters: queryParameters);
      final list = _extractList(res.data);
      await _writeCache(cacheKey, list);
      servingCachedData.value = false;
      return list;
    } on AppException catch (e) {
      if (e.isNetworkError) {
        final cached = _readCache(cacheKey);
        if (cached != null) {
          servingCachedData.value = true;
          return cached;
        }
      }
      rethrow;
    }
  }
}
