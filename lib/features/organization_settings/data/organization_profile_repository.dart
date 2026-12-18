import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

class CorporatePalettePreset {
  final String id;
  final String name;
  final String primary;
  final String secondary;
  final String accent;
  final String fontFamily;

  const CorporatePalettePreset({
    required this.id,
    required this.name,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.fontFamily,
  });
}

const List<CorporatePalettePreset> kCorporatePalettePresets = [
  CorporatePalettePreset(
    id: 'indigo_saas',
    name: 'Indigo SaaS',
    primary: '#6366f1',
    secondary: '#4f46e5',
    accent: '#ec4899',
    fontFamily: 'Inter',
  ),
  CorporatePalettePreset(
    id: 'emerald_academy',
    name: 'Emerald Academy',
    primary: '#059669',
    secondary: '#047857',
    accent: '#f59e0b',
    fontFamily: 'Outfit',
  ),
  CorporatePalettePreset(
    id: 'royal_sapphire',
    name: 'Royal Sapphire',
    primary: '#1e40af',
    secondary: '#1d4ed8',
    accent: '#3b82f6',
    fontFamily: 'Roboto',
  ),
  CorporatePalettePreset(
    id: 'crimson_executive',
    name: 'Crimson Executive',
    primary: '#991b1b',
    secondary: '#b91c1c',
    accent: '#f97316',
    fontFamily: 'Inter',
  ),
  CorporatePalettePreset(
    id: 'sunset_amber',
    name: 'Sunset Amber',
    primary: '#d97706',
    secondary: '#b45309',
    accent: '#10b981',
    fontFamily: 'Outfit',
  ),
  CorporatePalettePreset(
    id: 'dark_obsidian',
    name: 'Dark Obsidian',
    primary: '#0f172a',
    secondary: '#334155',
    accent: '#38bdf8',
    fontFamily: 'Inter',
  ),
  CorporatePalettePreset(
    id: 'teal_horizon',
    name: 'Teal Horizon',
    primary: '#0d9488',
    secondary: '#0f766e',
    accent: '#f43f5e',
    fontFamily: 'Plus Jakarta Sans',
  ),
  CorporatePalettePreset(
    id: 'purple_monarch',
    name: 'Purple Monarch',
    primary: '#7e22ce',
    secondary: '#6b21a8',
    accent: '#06b6d4',
    fontFamily: 'Outfit',
  ),
];

Color parseHexColor(String? hex, {Color fallback = kBrandColor}) {
  if (hex == null || hex.trim().isEmpty) return fallback;
  final cleaned = hex.trim().replaceFirst('#', '');
  if (cleaned.length == 6) {
    final value = int.tryParse('FF$cleaned', radix: 16);
    if (value != null) return Color(value);
  } else if (cleaned.length == 8) {
    final value = int.tryParse(cleaned, radix: 16);
    if (value != null) return Color(value);
  }
  return fallback;
}

String colorToHex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}

String resolveOrgFileUrl(String? path) {
  if (path == null || path.trim().isEmpty) return '';
  final trimmed = path.trim();
  if (trimmed.startsWith('http://') ||
      trimmed.startsWith('https://') ||
      trimmed.startsWith('data:')) {
    return trimmed;
  }
  final base = AppConfig.baseUrl.endsWith('/')
      ? AppConfig.baseUrl.substring(0, AppConfig.baseUrl.length - 1)
      : AppConfig.baseUrl;
  final rel = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return '$base$rel';
}

final organizationProfileRepositoryProvider = Provider<OrganizationProfileRepository>((ref) {
  return OrganizationProfileRepository(ref.read(apiClientProvider));
});

class OrganizationProfileRepository {
  final ApiClient _client;

  OrganizationProfileRepository(this._client);

  String resolveFileUrl(String? path) => resolveOrgFileUrl(path);

  Map<String, dynamic> _extractDataMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      final success = raw['success'] ?? raw['Success'];
      if (success == false) {
        final msg = raw['message'] ?? raw['Message'] ?? 'Request failed';
        throw AppException(msg.toString());
      }
      final data = raw['data'] ?? raw['Data'];
      if (data is Map<String, dynamic>) return Map<String, dynamic>.from(data);
      if (data is Map) return Map<String, dynamic>.from(data);
      if (raw.containsKey('organizationName') || raw.containsKey('id')) {
        return Map<String, dynamic>.from(raw);
      }
    }
    return {};
  }

  Future<Map<String, dynamic>> getProfile() async {
    final res = await _client.dio.get<dynamic>(ApiEndpoints.organizationProfile);
    return _extractDataMap(res.data);
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> payload) async {
    final res = await _client.dio.put<dynamic>(
      ApiEndpoints.organizationProfile,
      data: payload,
    );
    return _extractDataMap(res.data);
  }

  Future<String> uploadDocument({
    required String fileName,
    required List<int> bytes,
    void Function(int sent, int total)? onSendProgress,
  }) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
    });
    final res = await _client.dio.post<dynamic>(
      '${ApiEndpoints.commonUploadDocument}?folderName=branding&compress=true',
      data: formData,
      onSendProgress: onSendProgress,
      options: Options(contentType: 'multipart/form-data'),
    );
    final body = res.data;
    if (body is Map) {
      final success = body['success'] ?? body['Success'] ?? false;
      final data = body['data'] ?? body['Data'];
      if (success == true && data != null) {
        if (data is List && data.isNotEmpty) return data.first.toString();
        return data.toString();
      }
      throw AppException((body['message'] ?? body['Message'] ?? 'Upload failed').toString());
    }
    throw const AppException('Unexpected upload response');
  }

  Future<String> uploadBrandingFileBase64({
    required String fileType,
    required String fileName,
    required String base64Data,
  }) async {
    final res = await _client.dio.post<dynamic>(
      ApiEndpoints.organizationProfileUploadFile,
      queryParameters: {'fileType': fileType, 'fileName': fileName},
      data: jsonEncode(base64Data),
      options: Options(contentType: 'application/json'),
    );
    final body = res.data;
    if (body is Map) {
      final success = body['success'] ?? body['Success'] ?? false;
      final data = body['data'] ?? body['Data'];
      if (success == true && data != null) return data.toString();
      throw AppException((body['message'] ?? body['Message'] ?? 'Upload failed').toString());
    }
    throw const AppException('Unexpected upload response');
  }

  Future<Map<String, dynamic>> resetBranding() async {
    final res = await _client.dio.post<dynamic>(
      ApiEndpoints.organizationProfileReset,
      data: const <String, dynamic>{},
    );
    return _extractDataMap(res.data);
  }

  Future<String> exportBranding() async {
    final res = await _client.dio.get<dynamic>(ApiEndpoints.organizationProfileExport);
    final body = res.data;
    if (body is Map) {
      final success = body['success'] ?? body['Success'] ?? false;
      final data = body['data'] ?? body['Data'];
      if (success == true && data != null) {
        return data is String ? data : jsonEncode(data);
      }
      throw AppException((body['message'] ?? body['Message'] ?? 'Export failed').toString());
    }
    throw const AppException('Unexpected export response');
  }

  Future<Map<String, dynamic>> importBranding(String jsonConfig) async {
    final res = await _client.dio.post<dynamic>(
      ApiEndpoints.organizationProfileImport,
      data: jsonEncode(jsonConfig),
      options: Options(contentType: 'application/json'),
    );
    return _extractDataMap(res.data);
  }

  Future<List<Map<String, dynamic>>> getAuditHistory() async {
    final res = await _client.dio.get<dynamic>(
      ApiEndpoints.organizationAuditLogs,
      queryParameters: const {'searchTerm': 'OrganizationProfile'},
    );
    final body = res.data;
    if (body is Map) {
      final data = body['data'] ?? body['Data'];
      if (data is List) {
        return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
      if (data is Map) {
        final items = data['items'] ?? data['Items'] ?? data['records'] ?? [];
        if (items is List) {
          return items.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        }
      }
    } else if (body is List) {
      return body.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    return const [];
  }
}
