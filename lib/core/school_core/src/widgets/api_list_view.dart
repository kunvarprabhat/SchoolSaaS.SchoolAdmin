import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/core_providers.dart';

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

/// Reusable API-backed list view with Search, Pull-to-Refresh, Details, and Create/Edit/Delete Form UI.
class ApiListView extends ConsumerStatefulWidget {
  final String title;
  final String endpoint;
  final IconData icon;
  final Color color;
  final String primaryField;
  final List<String> secondaryFields;
  final String? emptyMessage;
  final Map<String, dynamic>? queryParameters;
  final String? idField;
  final String? createEndpoint;
  final String? updateEndpoint;
  final String? deleteEndpoint;
  final bool deleteQueryParam;
  final List<CrudFieldSpec> formFields;
  final List<LinkedModule> links;

  const ApiListView({
    super.key,
    required this.title,
    required this.endpoint,
    required this.icon,
    required this.color,
    this.primaryField = 'name',
    this.secondaryFields = const ['status', 'code', 'email'],
    this.emptyMessage,
    this.queryParameters,
    this.idField,
    this.createEndpoint,
    this.updateEndpoint,
    this.deleteEndpoint,
    this.deleteQueryParam = false,
    this.formFields = const [],
    this.links = const [],
  });

  factory ApiListView.fromConfig(
    CrudModuleConfig config, {
    required Color color,
    Key? key,
    Map<String, dynamic>? queryParameters,
  }) {
    return ApiListView(
      key: key,
      title: config.title,
      endpoint: config.endpoint,
      icon: config.icon,
      color: color,
      primaryField: config.primaryField,
      secondaryFields: config.secondaryFields,
      idField: config.idField,
      createEndpoint: config.createEndpoint,
      updateEndpoint: config.updateEndpoint,
      deleteEndpoint: config.deleteEndpoint,
      deleteQueryParam: config.deleteQueryParam,
      formFields: config.formFields,
      links: config.links,
      queryParameters: queryParameters,
    );
  }

  @override
  ConsumerState<ApiListView> createState() => _ApiListViewState();
}

class _ApiListViewState extends ConsumerState<ApiListView> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _allItems = const [];
  List<Map<String, dynamic>> _items = const [];
  bool _loading = true;
  String? _error;

  bool get _canCreate => widget.createEndpoint != null && widget.formFields.isNotEmpty;
  bool get _canEdit => widget.updateEndpoint != null && widget.formFields.isNotEmpty;
  bool get _canDelete => widget.deleteEndpoint != null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = ref.read(apiClientProvider);
      final params = <String, dynamic>{...?widget.queryParameters};
      // Paged endpoints default to 10 rows. Ask for a larger page.
      params.putIfAbsent('pageSize', () => 500);
      final q = _searchController.text.trim();
      if (q.isNotEmpty) params['search'] = q;
      final data = await api.fetchList(widget.endpoint, queryParameters: params);
      if (mounted) {
        setState(() {
          _allItems = data;
          _items = _applyFilter(data, q);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  /// Filters loaded rows locally so search works even if the API ignores ?search.
  List<Map<String, dynamic>> _applyFilter(List<Map<String, dynamic>> source, [String? query]) {
    final q = (query ?? _searchController.text).trim().toLowerCase();
    if (q.isEmpty) return source;
    return source
        .where((row) => row.values.any((v) => v != null && v.toString().toLowerCase().contains(q)))
        .toList();
  }

  /// Turns API field names like `admissionNumber` into readable labels.
  String _humanize(String key) {
    final spaced = key
        .replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]} ${m[2]}')
        .replaceAll('_', ' ')
        .trim();
    if (spaced.isEmpty) return key;
    return '${spaced[0].toUpperCase()}${spaced.substring(1)}';
  }

  String _formatValue(dynamic value) {
    if (value is bool) return value ? 'Yes' : 'No';
    return value.toString();
  }

  dynamic _extractId(Map<String, dynamic> row) {
    if (widget.idField != null && row.containsKey(widget.idField)) {
      return row[widget.idField];
    }
    for (final k in ['id', 'Id', 'studentId', 'employeeId', 'vehicleId', 'driverId', 'routeId', 'bookId', 'classId', 'sectionId', 'subjectId', 'examId', 'budgetId']) {
      if (row.containsKey(k) && row[k] != null) return row[k];
    }
    return null;
  }

  String _pickTitle(Map<String, dynamic> row) {
    for (final k in [widget.primaryField, 'title', 'name', 'fullName', 'studentName', 'employeeName', 'sectionName', 'examName', 'subject', 'routeName']) {
      final v = row[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    final first = (row['firstName'] ?? row['FirstName'] ?? '').toString().trim();
    final last = (row['lastName'] ?? row['LastName'] ?? '').toString().trim();
    final combined = '$first $last'.trim();
    if (combined.isNotEmpty) return combined;
    return row.values.isNotEmpty ? row.values.first.toString() : 'Record';
  }

  String _pickSubtitle(Map<String, dynamic> row) {
    final parts = <String>[];
    for (final k in widget.secondaryFields) {
      final v = row[k];
      if (v != null && v.toString().trim().isNotEmpty) {
        parts.add(v.toString());
      }
    }
    return parts.join(' • ');
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      ),
    );
  }

  Future<void> _copyCsv() async {
    final rows = _items;
    if (rows.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: buildCsv(rows)));
    _showSnack('${rows.length} rows copied as CSV. Paste in Excel or Sheets.');
  }

  void _openLinked(LinkedModule link, Map<String, dynamic> row) {
    final id = row[link.recordIdField] ?? row['id'] ?? row['Id'];
    if (id == null) {
      _showSnack('ID not available for this record.', isError: true);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(link.title)),
          body: ApiListView(
            title: link.title,
            endpoint: link.endpoint,
            icon: link.icon,
            color: widget.color,
            primaryField: link.primaryField,
            secondaryFields: link.secondaryFields,
            queryParameters: {link.queryParam: id},
          ),
        ),
      ),
    );
  }

  Future<void> _openFormSheet({Map<String, dynamic>? existing}) async {
    final isEdit = existing != null;
    final endpoint = isEdit ? widget.updateEndpoint : widget.createEndpoint;
    if (endpoint == null) return;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CrudFormSheet(
        title: isEdit ? 'Edit ${widget.title}' : 'Add ${widget.title}',
        brandColor: widget.color,
        fields: widget.formFields,
        initialData: existing,
        loadOptions: (endpoint) => ref.read(apiClientProvider).fetchList(endpoint),
        onSubmit: (payload) async {
          final api = ref.read(apiClientProvider);
          final body = <String, dynamic>{...payload};
          final id = isEdit ? _extractId(existing) : null;
          if (id != null && widget.idField != null) {
            body[widget.idField!] = id;
          }
          if (isEdit) {
            await api.put<dynamic>(endpoint, data: body);
          } else {
            await api.post<dynamic>(endpoint, data: body);
          }
        },
      ),
    );

    if (saved == true) {
      _showSnack('${widget.title} ${isEdit ? "updated" : "created"} successfully.');
      await _load();
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> row) async {
    final id = _extractId(row);
    final endpoint = widget.deleteEndpoint;
    if (endpoint == null || id == null) {
      _showSnack('Delete ID not available for this record.', isError: true);
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${widget.title}?'),
        content: Text('Remove "${_pickTitle(row)}"? This action may be irreversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (ok != true) return;
    try {
      final api = ref.read(apiClientProvider);
      if (widget.deleteQueryParam) {
        await api.delete<dynamic>(endpoint, queryParameters: {'id': id});
      } else {
        await api.delete<dynamic>('$endpoint/$id');
      }
      _showSnack('Deleted successfully.');
      await _load();
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    }
  }

  void _openDetailsSheet(Map<String, dynamic> row) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.55,
        maxChildSize: 0.9,
        minChildSize: 0.35,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: widget.color.withValues(alpha: 0.14),
                  child: Icon(widget.icon, color: widget.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _pickTitle(row),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            ...row.entries.where((e) => e.value != null && e.value.toString().isNotEmpty).take(20).map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 130,
                          child: Text(
                            _humanize(e.key),
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade600, fontSize: 12.5),
                          ),
                        ),
                        Expanded(
                          child: Text(_formatValue(e.value), style: const TextStyle(fontSize: 13.5)),
                        ),
                      ],
                    ),
                  ),
                ),
            if (widget.links.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Open for this record',
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade600, fontSize: 12.5),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.links
                    .map(
                      (link) => OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: widget.color),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openLinked(link, row);
                        },
                        icon: Icon(link.icon, size: 18),
                        label: Text(link.title),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                if (_canEdit)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openFormSheet(existing: row);
                      },
                      icon: const Icon(Icons.edit_rounded),
                      label: const Text('Edit'),
                    ),
                  ),
                if (_canEdit && _canDelete) const SizedBox(width: 12),
                if (_canDelete)
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _confirmDelete(row);
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Delete'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: ref.read(apiClientProvider).servingCachedData,
              builder: (_, fromCache, __) {
                if (!fromCache) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  color: Colors.orange.shade50,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.offline_pin_rounded, size: 16, color: Colors.orange.shade800),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'No internet. Showing saved data.',
                          style: TextStyle(fontSize: 12, color: Colors.orange.shade900),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) {
                  setState(() => _items = _applyFilter(_allItems, value));
                },
                onSubmitted: (_) => _load(),
                decoration: InputDecoration(
                  hintText: 'Search ${widget.title.toLowerCase()}...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Copy CSV',
                        icon: const Icon(Icons.copy_all_rounded),
                        onPressed: _items.isEmpty ? null : _copyCsv,
                      ),
                      IconButton(
                        tooltip: 'Refresh',
                        icon: const Icon(Icons.refresh_rounded),
                        onPressed: _load,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.cloud_off_rounded, size: 42, color: Colors.grey.shade500),
                                const SizedBox(height: 12),
                                Text(_error!, textAlign: TextAlign.center),
                                const SizedBox(height: 14),
                                OutlinedButton.icon(
                                  onPressed: _load,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _items.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _searchController.text.trim().isEmpty ? widget.icon : Icons.search_off_rounded,
                                      size: 44,
                                      color: Colors.grey.shade400,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      _searchController.text.trim().isEmpty
                                          ? (widget.emptyMessage ?? 'No ${widget.title.toLowerCase()} found.')
                                          : 'No ${widget.title.toLowerCase()} match "${_searchController.text.trim()}".',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _load,
                              child: ListView.separated(
                                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                                itemCount: _items.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 8),
                                itemBuilder: (_, idx) {
                                  final row = _items[idx];
                                  final subtitle = _pickSubtitle(row);
                                  return Card(
                                    child: ListTile(
                                      onTap: () => _openDetailsSheet(row),
                                      leading: CircleAvatar(
                                        backgroundColor: widget.color.withValues(alpha: 0.12),
                                        child: Icon(widget.icon, color: widget.color, size: 20),
                                      ),
                                      title: Text(
                                        _pickTitle(row),
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      subtitle: subtitle.isEmpty ? null : Text(subtitle),
                                      trailing: _canEdit
                                          ? IconButton(
                                              icon: const Icon(Icons.edit_outlined, size: 20),
                                              onPressed: () => _openFormSheet(existing: row),
                                            )
                                          : const Icon(Icons.chevron_right_rounded),
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
        if (_canCreate)
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              heroTag: 'crud_fab_${widget.title}',
              backgroundColor: widget.color,
              foregroundColor: Colors.white,
              onPressed: () => _openFormSheet(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add'),
            ),
          ),
      ],
    );
  }
}

class _CrudFormSheet extends StatefulWidget {
  final String title;
  final Color brandColor;
  final List<CrudFieldSpec> fields;
  final Map<String, dynamic>? initialData;
  final Future<List<Map<String, dynamic>>> Function(String endpoint)? loadOptions;
  final Future<void> Function(Map<String, dynamic> payload) onSubmit;

  const _CrudFormSheet({
    required this.title,
    required this.brandColor,
    required this.fields,
    required this.onSubmit,
    this.initialData,
    this.loadOptions,
  });

  @override
  State<_CrudFormSheet> createState() => _CrudFormSheetState();
}

class _CrudFormSheetState extends State<_CrudFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _dropdownValues = {};
  final Map<String, List<Map<String, dynamic>>> _remoteOptions = {};
  final Map<String, bool> _remoteLoading = {};
  final Map<String, String?> _remoteError = {};
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final f in widget.fields) {
      final raw = widget.initialData?[f.key]?.toString() ?? '';
      if (f.type == CrudFieldType.dropdown) {
        _dropdownValues[f.key] = raw.isNotEmpty
            ? raw
            : (f.options.isNotEmpty ? f.options.first : '');
      } else if (f.type == CrudFieldType.remoteDropdown) {
        _dropdownValues[f.key] = raw;
        _remoteLoading[f.key] = true;
        _remoteError[f.key] = null;
        _loadRemoteOptions(f, initial: true);
      } else {
        _controllers[f.key] = TextEditingController(
          text: f.type == CrudFieldType.date && raw.contains('T') ? raw.split('T').first : raw,
        );
      }
    }
  }

  String _optionId(CrudFieldSpec f, Map<String, dynamic> row) {
    final v = row[f.optionIdKey] ?? row['id'] ?? row['Id'] ?? '';
    return v.toString();
  }

  String _optionLabel(CrudFieldSpec f, Map<String, dynamic> row) {
    final v = row[f.optionLabelKey] ?? row['name'] ?? row['Name'] ?? '';
    return v.toString();
  }

  Future<void> _loadRemoteOptions(CrudFieldSpec f, {bool initial = false}) async {
    final endpoint = f.optionsEndpoint;
    if (endpoint == null || widget.loadOptions == null) return;
    if (!initial) {
      setState(() {
        _remoteLoading[f.key] = true;
        _remoteError[f.key] = null;
      });
    }
    try {
      final rows = await widget.loadOptions!(endpoint);
      if (!mounted) return;
      setState(() {
        _remoteOptions[f.key] = rows;
        _remoteLoading[f.key] = false;
        final current = _dropdownValues[f.key];
        final hasCurrent = rows.any((r) => _optionId(f, r) == current);
        if (!hasCurrent) {
          _dropdownValues[f.key] = rows.isEmpty ? '' : _optionId(f, rows.first);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _remoteLoading[f.key] = false;
        _remoteError[f.key] = e.toString();
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(ctrl.text) ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      ctrl.text = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final payload = <String, dynamic>{};
    for (final f in widget.fields) {
      if (f.type == CrudFieldType.dropdown) {
        payload[f.key] = _dropdownValues[f.key];
      } else if (f.type == CrudFieldType.remoteDropdown) {
        final v = _dropdownValues[f.key];
        if (v != null && v.isNotEmpty) {
          payload[f.key] = num.tryParse(v) ?? v;
        }
      } else {
        final v = _controllers[f.key]!.text.trim();
        if (!f.required && v.isEmpty) continue;
        if (f.type == CrudFieldType.number) {
          payload[f.key] = num.tryParse(v) ?? 0;
        } else {
          payload[f.key] = v;
        }
      }
    }
    try {
      await widget.onSubmit(payload);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(_error!, style: TextStyle(color: Colors.red.shade800, fontSize: 12.5)),
                ),
              ],
              const SizedBox(height: 12),
              ...widget.fields.map((f) {
                if (f.type == CrudFieldType.remoteDropdown) {
                  final loading = _remoteLoading[f.key] == true;
                  final error = _remoteError[f.key];
                  final options = _remoteOptions[f.key] ?? const <Map<String, dynamic>>[];
                  if (loading) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: f.label),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Loading...',
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (error != null) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InputDecorator(
                        decoration: InputDecoration(labelText: f.label, errorText: 'Could not load options'),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                error,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                              ),
                            ),
                            TextButton(
                              onPressed: () => _loadRemoteOptions(f),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final current = _dropdownValues[f.key];
                  final valid = options.any((r) => _optionId(f, r) == current);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<String>(
                      initialValue: valid ? current : (options.isEmpty ? null : _optionId(f, options.first)),
                      isExpanded: true,
                      decoration: InputDecoration(labelText: f.label, hintText: f.hint),
                      items: options
                          .map((r) => DropdownMenuItem(value: _optionId(f, r), child: Text(_optionLabel(f, r))))
                          .toList(),
                      validator: (v) {
                        if (f.required && (v == null || v.isEmpty)) {
                          return '${f.label} is required';
                        }
                        return null;
                      },
                      onChanged: (v) {
                        if (v != null) _dropdownValues[f.key] = v;
                      },
                    ),
                  );
                }
                if (f.type == CrudFieldType.dropdown) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DropdownButtonFormField<String>(
                      initialValue: f.options.contains(_dropdownValues[f.key]) ? _dropdownValues[f.key] : (f.options.isNotEmpty ? f.options.first : null),
                      isExpanded: true,
                      decoration: InputDecoration(labelText: f.label),
                      items: f.options
                          .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                          .toList(),
                      validator: (v) {
                        if (f.required && (v == null || v.isEmpty)) {
                          return '${f.label} is required';
                        }
                        return null;
                      },
                      onChanged: (v) {
                        if (v != null) _dropdownValues[f.key] = v;
                      },
                    ),
                  );
                }
                final ctrl = _controllers[f.key]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: ctrl,
                    readOnly: f.type == CrudFieldType.date,
                    onTap: f.type == CrudFieldType.date ? () => _pickDate(ctrl) : null,
                    maxLines: f.type == CrudFieldType.multiline ? 3 : 1,
                    keyboardType: switch (f.type) {
                      CrudFieldType.number => const TextInputType.numberWithOptions(decimal: true),
                      CrudFieldType.email => TextInputType.emailAddress,
                      CrudFieldType.phone => TextInputType.phone,
                      _ => TextInputType.text,
                    },
                    decoration: InputDecoration(
                      labelText: f.label,
                      hintText: f.hint,
                      suffixIcon: f.type == CrudFieldType.date ? const Icon(Icons.calendar_today_rounded, size: 18) : null,
                    ),
                    validator: (v) {
                      if (f.required && (v == null || v.trim().isEmpty)) {
                        return '${f.label} is required';
                      }
                      if (f.type == CrudFieldType.number && v != null && v.trim().isNotEmpty && num.tryParse(v.trim()) == null) {
                        return 'Enter a valid number';
                      }
                      return null;
                    },
                  ),
                );
              }),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: widget.brandColor),
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
