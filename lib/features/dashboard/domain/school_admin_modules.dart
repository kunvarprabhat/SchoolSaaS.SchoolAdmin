import 'package:flutter/material.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

/// Groups shown on the home screen and in the module tabs.
enum SchoolAdminModuleGroup { people, academics, finance, school }

extension SchoolAdminModuleGroupX on SchoolAdminModuleGroup {
  String get label {
    switch (this) {
      case SchoolAdminModuleGroup.people:
        return 'People';
      case SchoolAdminModuleGroup.academics:
        return 'Academics';
      case SchoolAdminModuleGroup.finance:
        return 'Finance';
      case SchoolAdminModuleGroup.school:
        return 'School';
    }
  }
}

/// One SchoolAdmin module: list screen plus optional CRUD form setup.
class SchoolAdminModule {
  final String title;
  final String subtitle;
  final IconData icon;
  final SchoolAdminModuleGroup group;
  final String endpoint;
  final String primaryField;
  final List<String> secondaryFields;
  final String? idField;
  final String? createEndpoint;
  final String? updateEndpoint;
  final String? deleteEndpoint;
  final List<CrudFieldSpec> formFields;
  final List<LinkedModule> links;

  /// Query parameter name when the endpoint needs a student id first.
  final String? studentQueryParam;

  /// True when the admin picks an employee first (for example Payroll).
  final bool requiresEmployee;

  /// True when the delete endpoint takes `?id=` instead of `/{id}`.
  final bool deleteQueryParam;

  const SchoolAdminModule({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.group,
    required this.endpoint,
    this.primaryField = 'name',
    this.secondaryFields = const ['status', 'code', 'email'],
    this.idField,
    this.createEndpoint,
    this.updateEndpoint,
    this.deleteEndpoint,
    this.formFields = const [],
    this.links = const [],
    this.studentQueryParam,
    this.requiresEmployee = false,
    this.deleteQueryParam = false,
  });

  bool get needsStudent => studentQueryParam != null;

  CrudModuleConfig toCrudConfig() {
    return CrudModuleConfig(
      title: title,
      endpoint: endpoint,
      icon: icon,
      primaryField: primaryField,
      secondaryFields: secondaryFields,
      idField: idField,
      createEndpoint: createEndpoint,
      updateEndpoint: updateEndpoint,
      deleteEndpoint: deleteEndpoint,
      deleteQueryParam: deleteQueryParam,
      formFields: formFields,
      links: links,
    );
  }
}

const kSchoolAdminModules = <SchoolAdminModule>[
  // ---------------------------------------------------------------- People
  SchoolAdminModule(
    title: 'Students',
    subtitle: 'Student management',
    icon: Icons.groups_rounded,
    group: SchoolAdminModuleGroup.people,
    endpoint: ApiEndpoints.students,
    primaryField: 'name',
    secondaryFields: ['enrollmentNumber', 'className', 'status'],
    idField: 'id',
    createEndpoint: '/api/Student/Create',
    updateEndpoint: '/api/Student/Update',
    deleteEndpoint: '/api/Student/Delete',
    formFields: [
      CrudFieldSpec(key: 'name', label: 'Full Name'),
      CrudFieldSpec(key: 'fathersName', label: "Father's Name"),
      CrudFieldSpec(key: 'sex', label: 'Gender', type: CrudFieldType.dropdown, options: ['Male', 'Female', 'Other']),
      CrudFieldSpec(key: 'motherName', label: "Mother's Name", required: false),
      CrudFieldSpec(key: 'mobileNo', label: 'Mobile', type: CrudFieldType.phone, required: false),
    ],
    links: [
      LinkedModule(
        title: 'Attendance',
        icon: Icons.fact_check_rounded,
        endpoint: ApiEndpoints.studentAttendance,
        queryParam: 'studentId',
        recordIdField: 'id',
        primaryField: 'date',
        secondaryFields: ['status', 'className', 'remarks'],
      ),
      LinkedModule(
        title: 'Fee Receipts',
        icon: Icons.receipt_long_rounded,
        endpoint: ApiEndpoints.feeReceipts,
        queryParam: 'studentId',
        recordIdField: 'id',
        primaryField: 'studentName',
        secondaryFields: ['amount', 'paymentDate', 'status'],
      ),
    ],
  ),
  SchoolAdminModule(
    title: 'Teachers',
    subtitle: 'Teacher & staff management',
    icon: Icons.badge_rounded,
    group: SchoolAdminModuleGroup.people,
    endpoint: ApiEndpoints.employees,
    primaryField: 'fullName',
    secondaryFields: ['employeeCode', 'designationName', 'departmentName', 'status'],
    idField: 'id',
    createEndpoint: '/api/Employee',
    updateEndpoint: '/api/Employee',
    deleteEndpoint: '/api/Employee',
    formFields: [
      CrudFieldSpec(key: 'firstName', label: 'First Name'),
      CrudFieldSpec(key: 'lastName', label: 'Last Name'),
      CrudFieldSpec(key: 'email', label: 'Email', type: CrudFieldType.email),
      CrudFieldSpec(key: 'mobileNumber', label: 'Mobile', type: CrudFieldType.phone),
      CrudFieldSpec(key: 'gender', label: 'Gender', type: CrudFieldType.dropdown, options: ['Male', 'Female', 'Other']),
      CrudFieldSpec(key: 'dateOfBirth', label: 'Date of Birth', type: CrudFieldType.date),
      CrudFieldSpec(key: 'joiningDate', label: 'Joining Date', type: CrudFieldType.date),
      CrudFieldSpec(
        key: 'departmentId',
        label: 'Department',
        type: CrudFieldType.remoteDropdown,
        optionsEndpoint: ApiEndpoints.departments,
        optionIdKey: 'id',
        optionLabelKey: 'name',
      ),
      CrudFieldSpec(
        key: 'employeeCode',
        label: 'Employee Code',
        required: false,
        hint: 'Leave blank on create (auto-generated)',
      ),
    ],
  ),
  SchoolAdminModule(
    title: 'Sections',
    subtitle: 'Class sections',
    icon: Icons.view_agenda_rounded,
    group: SchoolAdminModuleGroup.people,
    endpoint: ApiEndpoints.sections,
    primaryField: 'name',
    secondaryFields: ['className', 'status'],
  ),
  SchoolAdminModule(
    title: 'Attendance',
    subtitle: 'Student attendance records',
    icon: Icons.fact_check_rounded,
    group: SchoolAdminModuleGroup.people,
    endpoint: ApiEndpoints.studentAttendance,
    primaryField: 'date',
    secondaryFields: ['status', 'className', 'remarks'],
    studentQueryParam: 'studentId',
  ),

  // ------------------------------------------------------------- Academics
  SchoolAdminModule(
    title: 'Classes',
    subtitle: 'Classes & sections',
    icon: Icons.class_rounded,
    group: SchoolAdminModuleGroup.academics,
    endpoint: ApiEndpoints.classes,
    primaryField: 'name',
    secondaryFields: ['section', 'courseName', 'academicYear', 'status'],
    idField: 'id',
    createEndpoint: '/api/Class/CreateClass',
    updateEndpoint: '/api/Class/UpdateClass',
    deleteEndpoint: '/api/Class/DeleteClass',
    deleteQueryParam: true,
    formFields: [
      CrudFieldSpec(key: 'name', label: 'Class Name'),
      CrudFieldSpec(
        key: 'courseId',
        label: 'Course',
        type: CrudFieldType.remoteDropdown,
        optionsEndpoint: ApiEndpoints.courses,
        optionIdKey: 'id',
        optionLabelKey: 'name',
      ),
      CrudFieldSpec(key: 'capacity', label: 'Capacity', type: CrudFieldType.number),
      CrudFieldSpec(key: 'academicYear', label: 'Academic Year', hint: '2026-2027'),
      CrudFieldSpec(key: 'section', label: 'Section', required: false, hint: 'A'),
    ],
  ),
  SchoolAdminModule(
    title: 'Subjects',
    subtitle: 'Subjects and codes',
    icon: Icons.menu_book_rounded,
    group: SchoolAdminModuleGroup.academics,
    endpoint: ApiEndpoints.subjects,
    primaryField: 'subjectName',
    secondaryFields: ['subjectCode', 'className', 'status'],
  ),
  SchoolAdminModule(
    title: 'Timetable',
    subtitle: 'Class timetable schedule',
    icon: Icons.calendar_view_week_rounded,
    group: SchoolAdminModuleGroup.academics,
    endpoint: ApiEndpoints.timetable,
    primaryField: 'className',
    secondaryFields: ['subjectName', 'dayOfWeek'],
  ),
  SchoolAdminModule(
    title: 'Exams',
    subtitle: 'Exam schedule and status',
    icon: Icons.quiz_rounded,
    group: SchoolAdminModuleGroup.academics,
    endpoint: ApiEndpoints.exams,
    primaryField: 'examName',
    secondaryFields: ['examDate', 'className', 'status'],
  ),

  // --------------------------------------------------------------- Finance
  SchoolAdminModule(
    title: 'Fees',
    subtitle: 'Pending fee collections',
    icon: Icons.payments_rounded,
    group: SchoolAdminModuleGroup.finance,
    endpoint: ApiEndpoints.feeCollections,
    primaryField: 'studentName',
    secondaryFields: ['amount', 'dueDate', 'status'],
  ),
  SchoolAdminModule(
    title: 'Fee Receipts',
    subtitle: 'Payments by student',
    icon: Icons.receipt_long_rounded,
    group: SchoolAdminModuleGroup.finance,
    endpoint: ApiEndpoints.feeReceipts,
    primaryField: 'studentName',
    secondaryFields: ['amount', 'paymentDate', 'status'],
    studentQueryParam: 'studentId',
  ),
  SchoolAdminModule(
    title: 'Overdue Fees',
    subtitle: 'Unpaid and late fees',
    icon: Icons.warning_amber_rounded,
    group: SchoolAdminModuleGroup.finance,
    endpoint: ApiEndpoints.feeRecovery,
    primaryField: 'studentName',
    secondaryFields: ['amount', 'dueDate', 'status'],
  ),
  SchoolAdminModule(
    title: 'Expenses',
    subtitle: 'School expenses',
    icon: Icons.request_quote_rounded,
    group: SchoolAdminModuleGroup.finance,
    endpoint: ApiEndpoints.expenses,
    primaryField: 'title',
    secondaryFields: ['category', 'amount', 'expenseDate'],
  ),
  SchoolAdminModule(
    title: 'Income',
    subtitle: 'School income records',
    icon: Icons.savings_rounded,
    group: SchoolAdminModuleGroup.finance,
    endpoint: ApiEndpoints.income,
    primaryField: 'title',
    secondaryFields: ['category', 'amount', 'incomeDate'],
  ),
  SchoolAdminModule(
    title: 'Payroll',
    subtitle: 'Salary records by employee',
    icon: Icons.account_balance_wallet_rounded,
    group: SchoolAdminModuleGroup.finance,
    endpoint: '/api/Payroll/Employee/{employeeId}',
    primaryField: 'employeeName',
    secondaryFields: ['month', 'netSalary', 'status'],
    requiresEmployee: true,
  ),
  SchoolAdminModule(
    title: 'Budgets',
    subtitle: 'Budget plans',
    icon: Icons.pie_chart_rounded,
    group: SchoolAdminModuleGroup.finance,
    endpoint: ApiEndpoints.budgets,
    primaryField: 'budgetName',
    secondaryFields: ['amount', 'year', 'status'],
  ),
  SchoolAdminModule(
    title: 'Accounting',
    subtitle: 'Journal entries',
    icon: Icons.calculate_rounded,
    group: SchoolAdminModuleGroup.finance,
    endpoint: ApiEndpoints.accountingLedger,
    primaryField: 'description',
    secondaryFields: ['entryDate', 'debit', 'credit'],
  ),

  // ---------------------------------------------------------------- School
  SchoolAdminModule(
    title: 'School Profile',
    subtitle: 'Campus profile & settings',
    icon: Icons.location_city_rounded,
    group: SchoolAdminModuleGroup.school,
    endpoint: ApiEndpoints.schoolProfile,
    primaryField: 'tagline',
    secondaryFields: ['primaryMediumName', 'accountType', 'bankName'],
  ),
  SchoolAdminModule(
    title: 'Reports',
    subtitle: 'School reports dashboard',
    icon: Icons.bar_chart_rounded,
    group: SchoolAdminModuleGroup.school,
    endpoint: ApiEndpoints.reports,
    primaryField: 'title',
    secondaryFields: ['category', 'status'],
  ),
  SchoolAdminModule(
    title: 'Notices',
    subtitle: 'School notices',
    icon: Icons.campaign_rounded,
    group: SchoolAdminModuleGroup.school,
    endpoint: ApiEndpoints.parentNotices,
    primaryField: 'title',
    secondaryFields: ['category', 'date', 'status'],
  ),
];

/// Returns all modules of one [group], in list order.
List<SchoolAdminModule> modulesInGroup(SchoolAdminModuleGroup group) {
  return kSchoolAdminModules.where((m) => m.group == group).toList();
}

/// Finds a module by its title. Throws if the title is not in the list.
SchoolAdminModule findModule(String title) {
  return kSchoolAdminModules.firstWhere((m) => m.title == title);
}
