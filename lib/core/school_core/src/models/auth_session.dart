import 'dart:convert';

/// Represents an authenticated SchoolSaaS session parsed from /api/Account/Login.
class AuthSession {
  final String token;
  final String? refreshToken;
  final String userId;
  final String fullName;
  final String email;
  final String role;
  final int? schoolId;
  final String? schoolName;

  const AuthSession({
    required this.token,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
    this.refreshToken,
    this.schoolId,
    this.schoolName,
  });

  static String _extractRoleFromJwt(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return '';
      final normalized = base64Url.normalize(parts[1]);
      final payload = utf8.decode(base64Url.decode(normalized));
      final map = json.decode(payload);
      if (map is Map) {
        return (map['role'] ??
                map['Role'] ??
                map['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'] ??
                '')
            .toString()
            .trim();
      }
    } catch (_) {}
    return '';
  }

  factory AuthSession.fromLoginResponse(Map<String, dynamic> json) {
    final payload = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : (json['Data'] is Map<String, dynamic>)
            ? json['Data'] as Map<String, dynamic>
            : json;

    final user = (payload['user'] is Map<String, dynamic>)
        ? payload['user'] as Map<String, dynamic>
        : payload;

    final token = (payload['accessToken'] ??
            payload['AccessToken'] ??
            payload['token'] ??
            payload['Token'] ??
            payload['jwtToken'] ??
            '')
        .toString();

    final rawSchoolId = user['schoolRegistrationId'] ??
        user['schoolId'] ??
        payload['schoolRegistrationId'] ??
        payload['schoolId'];
    final schoolId = rawSchoolId is int ? rawSchoolId : int.tryParse('${rawSchoolId ?? ''}');

    String fullName = (user['fullName'] ??
            user['name'] ??
            user['userName'] ??
            user['UserName'] ??
            '')
        .toString()
        .trim();
    if (fullName.isEmpty) {
      final fn = user['firstName'] ?? user['FirstName'] ?? '';
      final ln = user['lastName'] ?? user['LastName'] ?? '';
      fullName = '$fn $ln'.trim();
    }
    if (fullName.isEmpty) fullName = 'User';

    String role = (user['roleName'] ??
            user['role'] ??
            user['Role'] ??
            user['userType'] ??
            payload['role'] ??
            payload['Role'] ??
            json['role'] ??
            json['Role'] ??
            '')
        .toString()
        .trim();
    if (role.isEmpty && token.isNotEmpty) {
      role = _extractRoleFromJwt(token);
    }

    return AuthSession(
      token: token,
      refreshToken: (payload['refreshToken'] ?? payload['RefreshToken'])?.toString(),
      userId: (user['userId'] ?? user['UserId'] ?? user['id'] ?? user['Id'] ?? '').toString(),
      fullName: fullName,
      email: (user['email'] ?? user['Email'] ?? '').toString(),
      role: role,
      schoolId: schoolId,
      schoolName: (user['schoolName'] ?? payload['schoolName'])?.toString(),
    );
  }

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
