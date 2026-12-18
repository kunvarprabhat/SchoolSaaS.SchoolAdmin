import 'package:flutter_test/flutter_test.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import 'package:school_saas_school_admin/features/dashboard/domain/school_admin_modules.dart';

void main() {
  group('SchoolAdmin module list', () {
    test('has modules across all four groups including Organization Settings', () {
      expect(kSchoolAdminModules.length, greaterThanOrEqualTo(55));
      expect(modulesInGroup(SchoolAdminModuleGroup.people), isNotEmpty);
      expect(modulesInGroup(SchoolAdminModuleGroup.academics), isNotEmpty);
      expect(modulesInGroup(SchoolAdminModuleGroup.finance), isNotEmpty);
      expect(modulesInGroup(SchoolAdminModuleGroup.school), isNotEmpty);
      expect(findModule('Organization Settings').title, 'Organization Settings');
      expect(findModule('Fees').title, 'Fees');
      expect(findModule('Campus Wallet').title, 'Campus Wallet');
      expect(findModule('Fee Recovery Desk').title, 'Fee Recovery Desk');
      expect(findModule('Payroll Automation').title, 'Payroll Automation');
      expect(findModule('Trial Balance & Ledger').title, 'Trial Balance & Ledger');
      expect(findModule('Chart of Accounts').title, 'Chart of Accounts');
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

    test('form fields match the backend payload format', () {
      final studentKeys = findModule('Students').formFields.map((f) => f.key).toList();
      expect(studentKeys, containsAll(['name', 'fathersName', 'sex']));
      expect(studentKeys, isNot(contains('gender')));

      final teacherFields = findModule('Teachers').formFields;
      final teacherKeys = teacherFields.map((f) => f.key).toList();
      expect(
        teacherKeys,
        containsAll(['firstName', 'lastName', 'email', 'mobileNumber', 'gender', 'dateOfBirth', 'joiningDate', 'departmentId', 'employeeCode']),
      );
      final dept = teacherFields.firstWhere((f) => f.key == 'departmentId');
      expect(dept.type, CrudFieldType.remoteDropdown);
      expect(dept.optionsEndpoint, ApiEndpoints.departments);

      final classes = findModule('Classes');
      final classKeys = classes.formFields.map((f) => f.key).toList();
      expect(classKeys, containsAll(['name', 'courseId', 'capacity', 'academicYear']));
      expect(classKeys, isNot(contains('className')));
      final course = classes.formFields.firstWhere((f) => f.key == 'courseId');
      expect(course.type, CrudFieldType.remoteDropdown);
      expect(course.optionsEndpoint, ApiEndpoints.courses);
      expect(classes.deleteQueryParam, isTrue);
    });

    test('Payroll uses the verified per-employee endpoint', () {
      final payroll = findModule('Payroll');
      expect(payroll.requiresEmployee, isTrue);
      expect(payroll.needsStudent, isFalse);
      expect(ApiEndpoints.payrollByEmployee(105), '/api/Payroll/Employee/105');
    });
  });
}
