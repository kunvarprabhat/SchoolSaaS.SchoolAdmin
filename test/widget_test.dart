import 'package:flutter_test/flutter_test.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

void main() {
  test('App role matching validates configured roles', () {
    expect(AppRoles.matchesAny('SuperAdmin', [AppRoles.superAdmin]), isTrue);
    expect(AppRoles.matchesAny('UnknownRole', [AppRoles.superAdmin]), isFalse);
  });
}
