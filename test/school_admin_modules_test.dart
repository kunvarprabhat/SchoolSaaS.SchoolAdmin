import 'package:flutter_test/flutter_test.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import 'package:school_saas_school_admin/features/dashboard/domain/school_admin_modules.dart';

void main() {
  group('SchoolAdmin module list', () {
    test('has 19 modules in the four groups', () {
      expect(kSchoolAdminModules.length, 19);
      expect(modulesInGroup(SchoolAdminModuleGroup.people).length, 4);
      expect(modulesInGroup(SchoolAdminModuleGroup.academics).length, 4);
      expect(modulesInGroup(SchoolAdminModuleGroup.finance).length, 8);
      expect(modulesInGroup(SchoolAdminModuleGroup.school).length, 3);
    });

    test('module titles are unique', () {
      final titles = kSchoolAdminModules.map((m) => m.title).toSet();
      expect(titles.length, kSchoolAdminModules.length);
    });

    test('Students module has add, edit and delete setup', () {
      final students = findModule('Students');
      expect(students.createEndpoint, '/api/Student/Create');
      expect(students.updateEndpoint, '/api/Student/Update');
      expect(students.deleteEndpoint, '/api/Student/Delete');
      expect(students.formFields, isNotEmpty);
      expect(students.toCrudConfig().canCreate, isTrue);
      expect(students.toCrudConfig().canEdit, isTrue);
      expect(students.toCrudConfig().canDelete, isTrue);
      expect(students.links.map((l) => l.title), ['Attendance', 'Fee Receipts']);
      expect(students.links.every((l) => l.recordIdField == 'id'), isTrue);
    });

    test('student-only modules need a student first', () {
      expect(findModule('Attendance').needsStudent, isTrue);
      expect(findModule('Fee Receipts').needsStudent, isTrue);
      expect(findModule('Fees').needsStudent, isFalse);
    });

    test('finance tab lists all finance modules', () {
      final finance = modulesInGroup(SchoolAdminModuleGroup.finance);
      expect(finance.every((m) => m.group == SchoolAdminModuleGroup.finance), isTrue);
      expect(finance.map((m) => m.title), contains('Payroll'));
      expect(finance.map((m) => m.title), contains('Budgets'));
      expect(finance.map((m) => m.title), contains('Accounting'));
    });

    test('Payroll uses the verified per-employee endpoint', () {
      final payroll = findModule('Payroll');
      expect(payroll.requiresEmployee, isTrue);
      expect(payroll.needsStudent, isFalse);
      expect(ApiEndpoints.payrollByEmployee(105), '/api/Payroll/Employee/105');
    });
  });
}
