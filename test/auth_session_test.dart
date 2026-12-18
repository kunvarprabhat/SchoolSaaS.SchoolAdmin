import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

void main() {
  group('AuthSession.fromLoginResponse', () {
    test('parses a nested data payload', () {
      final session = AuthSession.fromLoginResponse({
        'success': true,
        'data': {
          'accessToken': 'a.b.c',
          'refreshToken': 'r1',
          'user': {
            'userId': 'u-1',
            'firstName': 'Asha',
            'lastName': 'Rao',
            'email': 'asha@example.com',
            'roleName': 'SchoolAdmin',
            'schoolRegistrationId': 7,
            'schoolName': 'Sunrise School',
          },
        },
      });

      expect(session.token, 'a.b.c');
      expect(session.refreshToken, 'r1');
      expect(session.userId, 'u-1');
      expect(session.fullName, 'Asha Rao');
      expect(session.email, 'asha@example.com');
      expect(session.role, 'SchoolAdmin');
      expect(session.schoolId, 7);
      expect(session.schoolName, 'Sunrise School');
      expect(session.initials, 'AR');
    });

    test('accepts PascalCase keys and string ids', () {
      final session = AuthSession.fromLoginResponse({
        'Data': {
          'AccessToken': 'x.y.z',
          'User': {
            'UserId': 42,
            'UserName': 'Ravi',
            'Role': 'Principal',
          },
          'schoolId': '9',
        },
      });

      expect(session.token, 'x.y.z');
      expect(session.userId, '42');
      expect(session.fullName, 'Ravi');
      expect(session.role, 'Principal');
      expect(session.schoolId, 9);
    });

    test('reads the role from the JWT when the body has none', () {
      final payload = base64Url.encode(utf8.encode('{"role":"Owner"}')).replaceAll('=', '');
      final token = 'header.$payload.signature';

      final session = AuthSession.fromLoginResponse({
        'data': {
          'accessToken': token,
          'user': {'name': 'Me'},
        },
      });

      expect(session.role, 'Owner');
    });

    test('reads school id from the JWT when the body has none', () {
      final payload = base64Url
          .encode(utf8.encode('{"role":"Admin","SchoolRegistrationId":"1"}'))
          .replaceAll('=', '');
      final token = 'header.$payload.signature';

      final session = AuthSession.fromLoginResponse({
        'data': {
          'userId': 'u-1',
          'userName': 'admin',
          'role': 'Admin',
          'accessToken': token,
        },
      });

      expect(session.role, 'Admin');
      expect(session.schoolId, 1);
    });

    test('withSchoolName keeps other fields and sets the name', () {
      const session = AuthSession(
        token: 't',
        refreshToken: 'r',
        userId: 'u-1',
        fullName: 'Asha Rao',
        email: 'asha@example.com',
        role: 'SchoolAdmin',
        schoolId: 7,
      );

      final updated = session.withSchoolName('Sunrise School');

      expect(updated.schoolName, 'Sunrise School');
      expect(updated.token, 't');
      expect(updated.refreshToken, 'r');
      expect(updated.userId, 'u-1');
      expect(updated.fullName, 'Asha Rao');
      expect(updated.email, 'asha@example.com');
      expect(updated.role, 'SchoolAdmin');
      expect(updated.schoolId, 7);
    });

    test('falls back to User when no name is present', () {
      final session = AuthSession.fromLoginResponse({
        'data': {'accessToken': 't', 'user': <String, dynamic>{}},
      });

      expect(session.fullName, 'User');
      expect(session.initials, 'U');
    });
  });

  group('AppRoles.matchesAny', () {
    test('ignores case and whitespace', () {
      expect(AppRoles.matchesAny('  schooladmin ', [AppRoles.schoolAdmin]), isTrue);
      expect(AppRoles.matchesAny('principal', [AppRoles.schoolAdmin, AppRoles.principal]), isTrue);
      expect(AppRoles.matchesAny('Teacher', [AppRoles.schoolAdmin, AppRoles.principal]), isFalse);
      expect(AppRoles.matchesAny(null, [AppRoles.schoolAdmin]), isFalse);
      expect(AppRoles.matchesAny('', [AppRoles.schoolAdmin]), isFalse);
    });

    test('allows any role when the allowed list is empty', () {
      expect(AppRoles.matchesAny('Anything', const []), isTrue);
    });
  });
}
