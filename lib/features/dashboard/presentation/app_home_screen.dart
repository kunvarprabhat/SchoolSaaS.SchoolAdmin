import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import 'dashboard_screen.dart';

class AppHomeScreen extends StatefulWidget {
  final Color brandColor;

  const AppHomeScreen({super.key, required this.brandColor});

  @override
  State<AppHomeScreen> createState() => _AppHomeScreenState();
}

class _AppHomeScreenState extends State<AppHomeScreen> {
  static const List<CrudModuleConfig> _modules = [
    CrudModuleConfig(
      title: 'School Profile',
      endpoint: ApiEndpoints.schoolProfile,
      icon: Icons.location_city_rounded,
      primaryField: 'schoolName',
      secondaryFields: ['affiliationNumber', 'email', 'phone'],
    ),
    CrudModuleConfig(
      title: 'Students',
      endpoint: ApiEndpoints.students,
      icon: Icons.groups_rounded,
      primaryField: 'fullName',
      secondaryFields: ['admissionNumber', 'className', 'status'],
      idField: 'studentId',
      createEndpoint: '/api/Student/Create',
      updateEndpoint: '/api/Student/Update',
      deleteEndpoint: '/api/Student/Delete',
      formFields: [
        CrudFieldSpec(key: 'firstName', label: 'First Name'),
        CrudFieldSpec(key: 'lastName', label: 'Last Name'),
        CrudFieldSpec(key: 'email', label: 'Email', type: CrudFieldType.email, required: false),
        CrudFieldSpec(key: 'mobileNumber', label: 'Mobile', type: CrudFieldType.phone, required: false),
        CrudFieldSpec(key: 'gender', label: 'Gender', type: CrudFieldType.dropdown, options: ['Male', 'Female', 'Other']),
        CrudFieldSpec(key: 'dateOfBirth', label: 'Date of Birth', type: CrudFieldType.date, required: false),
      ],
    ),
    CrudModuleConfig(
      title: 'Teachers',
      endpoint: ApiEndpoints.employees,
      icon: Icons.badge_rounded,
      primaryField: 'fullName',
      secondaryFields: ['employeeCode', 'designation', 'status'],
      idField: 'employeeId',
      createEndpoint: '/api/Employee/CreateEmployee',
      updateEndpoint: '/api/Employee/UpdateEmployee',
      deleteEndpoint: '/api/Employee/DeleteEmployee',
      formFields: [
        CrudFieldSpec(key: 'firstName', label: 'First Name'),
        CrudFieldSpec(key: 'lastName', label: 'Last Name'),
        CrudFieldSpec(key: 'email', label: 'Email', type: CrudFieldType.email),
        CrudFieldSpec(key: 'phoneNumber', label: 'Phone', type: CrudFieldType.phone, required: false),
      ],
    ),
    CrudModuleConfig(
      title: 'Classes',
      endpoint: ApiEndpoints.classes,
      icon: Icons.class_rounded,
      primaryField: 'className',
      secondaryFields: ['code', 'status'],
      idField: 'classId',
      createEndpoint: '/api/Class/CreateClass',
      updateEndpoint: '/api/Class/UpdateClass',
      deleteEndpoint: '/api/Class/DeleteClass',
      formFields: [
        CrudFieldSpec(key: 'className', label: 'Class Name'),
        CrudFieldSpec(key: 'description', label: 'Description', type: CrudFieldType.multiline, required: false),
      ],
    ),
    CrudModuleConfig(
      title: 'Fees',
      endpoint: ApiEndpoints.feeCollections,
      icon: Icons.payments_rounded,
      primaryField: 'studentName',
      secondaryFields: ['amount', 'dueDate', 'status'],
    ),
    CrudModuleConfig(
      title: 'Timetable',
      endpoint: ApiEndpoints.timetable,
      icon: Icons.calendar_view_week_rounded,
      primaryField: 'className',
      secondaryFields: ['subjectName', 'dayOfWeek'],
    ),
    CrudModuleConfig(
      title: 'Reports',
      endpoint: ApiEndpoints.reports,
      icon: Icons.bar_chart_rounded,
      primaryField: 'title',
      secondaryFields: ['category', 'status'],
    ),
  ];

  void _openModule(int index) {
    final mod = _modules[index];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(mod.title)),
          body: ApiListView.fromConfig(mod, color: widget.brandColor),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brandColor = widget.brandColor;
    return RoleShell(
      title: 'SchoolSaaS Admin',
      brandColor: brandColor,
      onLogout: () => context.go('/login'),
      tabs: [
        RoleShellTab(
          label: 'Home',
          icon: Icons.dashboard_rounded,
          page: AppDashboardScreen(brandColor: brandColor, onOpenModule: _openModule),
        ),
        ..._modules.take(3).map(
              (m) => RoleShellTab(
                label: m.title,
                icon: m.icon,
                page: ApiListView.fromConfig(m, color: brandColor),
              ),
            ),
      ],
    );
  }
}
