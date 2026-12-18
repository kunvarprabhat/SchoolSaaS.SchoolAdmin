import 'package:flutter/material.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import 'module_endpoints.dart';
import 'module_form_fields.dart';
import 'school_admin_module.dart';

export 'module_endpoints.dart';
export 'module_form_fields.dart';
export 'school_admin_module.dart';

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
    createEndpoint: ModuleEndpoints.studentCreate,
    updateEndpoint: ModuleEndpoints.studentUpdate,
    deleteEndpoint: ModuleEndpoints.studentDelete,
    formFields: kStudentFormFields,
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
    createEndpoint: ApiEndpoints.employees,
    updateEndpoint: ApiEndpoints.employees,
    deleteEndpoint: ApiEndpoints.employees,
    formFields: kTeacherFormFields,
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
    createEndpoint: ModuleEndpoints.classCreate,
    updateEndpoint: ModuleEndpoints.classUpdate,
    deleteEndpoint: ModuleEndpoints.classDelete,
    deleteQueryParam: true,
    formFields: kClassFormFields,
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
    endpoint: ModuleEndpoints.payrollByEmployeeTemplate,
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
