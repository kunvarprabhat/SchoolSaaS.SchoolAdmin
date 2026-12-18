import 'package:flutter/material.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import '../domain/school_admin_modules.dart';
import 'record_picker_screen.dart';

/// Lets the admin pick an employee before opening payroll for that employee.
class EmployeePickerScreen extends StatelessWidget {
  final Color brandColor;
  final SchoolAdminModule module;

  const EmployeePickerScreen({
    super.key,
    required this.brandColor,
    required this.module,
  });

  @override
  Widget build(BuildContext context) {
    return RecordPickerScreen(
      brandColor: brandColor,
      appBarTitle: 'Select employee • ${module.title}',
      searchHint: 'Search employees...',
      itemLabel: 'employees',
      fallbackName: 'Employee',
      endpoint: ApiEndpoints.employees,
      icon: Icons.badge_rounded,
      nameKeys: const ['fullName', 'FullName', 'employeeName', 'name'],
      subtitleKeys: const ['employeeCode', 'designationName', 'departmentName', 'status'],
      idKeys: const ['id', 'Id', 'employeeId', 'EmployeeId'],
      onPicked: (ctx, id) {
        Navigator.of(ctx).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: Text(module.title)),
              body: ApiListView(
                title: module.title,
                endpoint: ApiEndpoints.payrollByEmployee(id),
                icon: module.icon,
                color: brandColor,
                primaryField: module.primaryField,
                secondaryFields: module.secondaryFields,
              ),
            ),
          ),
        );
      },
    );
  }
}
