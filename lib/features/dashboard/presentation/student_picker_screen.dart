import 'package:flutter/material.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import '../domain/school_admin_modules.dart';
import 'record_picker_screen.dart';

/// Lets the admin pick a student before opening a student-only endpoint.
class StudentPickerScreen extends StatelessWidget {
  final Color brandColor;
  final SchoolAdminModule module;

  const StudentPickerScreen({
    super.key,
    required this.brandColor,
    required this.module,
  });

  @override
  Widget build(BuildContext context) {
    return RecordPickerScreen(
      brandColor: brandColor,
      appBarTitle: 'Select student • ${module.title}',
      searchHint: 'Search students...',
      itemLabel: 'students',
      fallbackName: 'Student',
      endpoint: ApiEndpoints.students,
      icon: Icons.groups_rounded,
      nameKeys: const ['fullName', 'FullName', 'name', 'Name', 'admissionNumber', 'AdmissionNumber'],
      subtitleKeys: const ['enrollmentNumber', 'className', 'ClassName', 'status', 'Status'],
      // Attendance and fee receipt endpoints need the numeric database id,
      // not the string student code (for example DPSVAR260127).
      idKeys: const ['id', 'Id', 'studentId', 'StudentId'],
      onPicked: (ctx, id) {
        final param = module.studentQueryParam;
        if (param == null) return;
        Navigator.of(ctx).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => Scaffold(
              appBar: AppBar(title: Text(module.title)),
              body: ApiListView.fromConfig(
                module.toCrudConfig(),
                color: brandColor,
                queryParameters: {param: id},
              ),
            ),
          ),
        );
      },
    );
  }
}
