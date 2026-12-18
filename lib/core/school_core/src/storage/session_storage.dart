import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_session.dart';

/// Secure token & session metadata storage isolated by app prefix.
class SessionStorage {
  final FlutterSecureStorage _secureStorage;
  final SharedPreferences _prefs;
  final String _prefix;

  SessionStorage({
    required SharedPreferences prefs,
    required String appPrefix,
    FlutterSecureStorage? secureStorage,
  })  : _prefs = prefs,
        _prefix = appPrefix,
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  String get appPrefix => _prefix;

  String get _tokenKey => '${_prefix}_auth_token';
  String get _refreshKey => '${_prefix}_refresh_token';
  String get _userIdKey => '${_prefix}_user_id';
  String get _nameKey => '${_prefix}_full_name';
  String get _emailKey => '${_prefix}_email';
  String get _roleKey => '${_prefix}_role';
  String get _schoolIdKey => '${_prefix}_school_id';
  String get _schoolNameKey => '${_prefix}_school_name';

  Future<void> saveSession(AuthSession session) async {
    await _secureStorage.write(key: _tokenKey, value: session.token);
    if (session.refreshToken != null && session.refreshToken!.isNotEmpty) {
      await _secureStorage.write(key: _refreshKey, value: session.refreshToken);
    }
    await _prefs.setString(_userIdKey, session.userId);
    await _prefs.setString(_nameKey, session.fullName);
    await _prefs.setString(_emailKey, session.email);
    await _prefs.setString(_roleKey, session.role);
    if (session.schoolId != null) {
      await _prefs.setInt(_schoolIdKey, session.schoolId!);
    }
    if (session.schoolName != null) {
      await _prefs.setString(_schoolNameKey, session.schoolName!);
    }
  }

  Future<String?> getToken() => _secureStorage.read(key: _tokenKey);
  Future<String?> getRefreshToken() => _secureStorage.read(key: _refreshKey);
  String? getUserId() => _prefs.getString(_userIdKey);

  Future<AuthSession?> restoreSession() async {
    final token = await getToken();
    if (token == null || token.isEmpty) return null;
    final refresh = await _secureStorage.read(key: _refreshKey);
    return AuthSession(
      token: token,
      refreshToken: refresh,
      userId: _prefs.getString(_userIdKey) ?? '',
      fullName: _prefs.getString(_nameKey) ?? 'User',
      email: _prefs.getString(_emailKey) ?? '',
      role: _prefs.getString(_roleKey) ?? '',
      schoolId: _prefs.getInt(_schoolIdKey),
      schoolName: _prefs.getString(_schoolNameKey),
    );
  }

  int? getSchoolId() => _prefs.getInt(_schoolIdKey);

  Future<void> clear() async {
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _refreshKey);
    await _prefs.remove(_userIdKey);
    await _prefs.remove(_nameKey);
    await _prefs.remove(_emailKey);
    await _prefs.remove(_roleKey);
    await _prefs.remove(_schoolIdKey);
    await _prefs.remove(_schoolNameKey);
  }
}
