import 'package:flutter/material.dart';

enum CrudFieldType { text, number, email, phone, date, multiline, dropdown, remoteDropdown }

class CrudFieldSpec {
  final String key;
  final String label;
  final CrudFieldType type;
  final bool required;
  final List<String> options;
  final String? hint;

  /// For [CrudFieldType.remoteDropdown]: API endpoint that returns the options.
  final String? optionsEndpoint;
  final String optionIdKey;
  final String optionLabelKey;

  const CrudFieldSpec({
    required this.key,
    required this.label,
    this.type = CrudFieldType.text,
    this.required = true,
    this.options = const [],
    this.hint,
    this.optionsEndpoint,
    this.optionIdKey = 'id',
    this.optionLabelKey = 'name',
  });
}

/// A related list that opens for the record in the details sheet.
class LinkedModule {
  final String title;
  final IconData icon;
  final String endpoint;
  final String queryParam;
  final String recordIdField;
  final String primaryField;
  final List<String> secondaryFields;

  const LinkedModule({
    required this.title,
    required this.icon,
    required this.endpoint,
    required this.queryParam,
    required this.recordIdField,
    this.primaryField = 'name',
    this.secondaryFields = const ['status'],
  });
}

class CrudModuleConfig {
  final String title;
  final String endpoint;
  final IconData icon;
  final String primaryField;
  final List<String> secondaryFields;
  final String? idField;
  final String? createEndpoint;
  final String? updateEndpoint;
  final String? deleteEndpoint;
  final bool deleteQueryParam;
  final List<CrudFieldSpec> formFields;
  final List<LinkedModule> links;

  const CrudModuleConfig({
    required this.title,
    required this.endpoint,
    required this.icon,
    this.primaryField = 'name',
    this.secondaryFields = const ['status', 'code', 'email'],
    this.idField,
    this.createEndpoint,
    this.updateEndpoint,
    this.deleteEndpoint,
    this.deleteQueryParam = false,
    this.formFields = const [],
    this.links = const [],
  });

  bool get canCreate => createEndpoint != null && formFields.isNotEmpty;
  bool get canEdit => updateEndpoint != null && formFields.isNotEmpty;
  bool get canDelete => deleteEndpoint != null;
}

/// Builds a CSV string from API rows for clipboard export.
String buildCsv(List<Map<String, dynamic>> rows) {
  final headers = <String>[];
  for (final row in rows) {
    for (final key in row.keys) {
      if (!headers.contains(key)) headers.add(key);
    }
  }
  String esc(dynamic value) {
    final text = (value ?? '').toString();
    if (text.contains(',') || text.contains('"') || text.contains('\n') || text.contains('\r')) {
      return '"${text.replaceAll('"', '""')}"';
    }
    return text;
  }

  final lines = <String>[headers.map(esc).join(',')];
  for (final row in rows) {
    lines.add(headers.map((h) => esc(row[h])).join(','));
  }
  return lines.join('\n');
}
