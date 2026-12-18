import 'package:flutter/material.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

/// Groups shown on the home screen and in the module tabs.
enum SchoolAdminModuleGroup { people, academics, finance, operations, hrAndAccess, communication, school }

extension SchoolAdminModuleGroupX on SchoolAdminModuleGroup {
  String get label {
    switch (this) {
      case SchoolAdminModuleGroup.people:
        return 'People & Admissions';
      case SchoolAdminModuleGroup.academics:
        return 'Academics & LMS';
      case SchoolAdminModuleGroup.finance:
        return 'Finance & Accounts';
      case SchoolAdminModuleGroup.operations:
        return 'Campus Operations';
      case SchoolAdminModuleGroup.hrAndAccess:
        return 'HR & Access Control';
      case SchoolAdminModuleGroup.communication:
        return 'Communication & CMS';
      case SchoolAdminModuleGroup.school:
        return 'School & AI Tools';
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
