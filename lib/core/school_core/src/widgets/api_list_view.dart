import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/core_providers.dart';
import 'crud_form_sheet.dart';
import 'crud_models.dart';
import 'delete_confirm_dialog.dart';
import 'details_sheet.dart';
import 'list_states.dart';

export 'crud_models.dart' show CrudFieldSpec, CrudFieldType, CrudModuleConfig, LinkedModule, buildCsv;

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

  Future<void> _copyCsv() async {
    final rows = _items;
    if (rows.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: buildCsv(rows)));
    showListSnack(messenger, '${rows.length} rows copied as CSV. Paste in Excel or Sheets.');
  }

  void _openLinked(LinkedModule link, Map<String, dynamic> row) {
    final id = row[link.recordIdField] ?? row['id'] ?? row['Id'];
    if (id == null) {
      showListSnack(ScaffoldMessenger.of(context), 'ID not available for this record.', isError: true);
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
    final messenger = ScaffoldMessenger.of(context);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => CrudFormSheet(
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
      showListSnack(messenger, '${widget.title} ${isEdit ? "updated" : "created"} successfully.');
      await _load();
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> row) async {
    final id = _extractId(row);
    final endpoint = widget.deleteEndpoint;
    if (endpoint == null || id == null) {
      showListSnack(ScaffoldMessenger.of(context), 'Delete ID not available for this record.', isError: true);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);

    final ok = await showDeleteConfirmDialog(
      context,
      title: widget.title,
      recordName: _pickTitle(row),
    );
    if (!ok) return;

    try {
      final api = ref.read(apiClientProvider);
      if (widget.deleteQueryParam) {
        await api.delete<dynamic>(endpoint, queryParameters: {'id': id});
      } else {
        await api.delete<dynamic>('$endpoint/$id');
      }
      showListSnack(messenger, 'Deleted successfully.');
      await _load();
    } catch (e) {
      showListSnack(messenger, e.toString(), isError: true);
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
            DetailsSheet(
              title: _pickTitle(row),
              icon: widget.icon,
              color: widget.color,
              row: row,
              links: widget.links,
              canEdit: _canEdit,
              canDelete: _canDelete,
              onOpenLink: (link) {
                Navigator.pop(ctx);
                _openLinked(link, row);
              },
              onEdit: () {
                Navigator.pop(ctx);
                _openFormSheet(existing: row);
              },
              onDelete: () {
                Navigator.pop(ctx);
                _confirmDelete(row);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildListBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return MessageState(
        icon: Icons.cloud_off_rounded,
        message: _error!,
        onRetry: _load,
      );
    }
    if (_items.isEmpty) {
      final query = _searchController.text.trim();
      return MessageState(
        icon: query.isEmpty ? widget.icon : Icons.search_off_rounded,
        message: query.isEmpty
            ? (widget.emptyMessage ?? 'No ${widget.title.toLowerCase()} found.')
            : 'No ${widget.title.toLowerCase()} match "$query".',
      );
    }
    return RefreshIndicator(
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
                return const OfflineBanner();
              },
            ),
            ListSearchField(
              controller: _searchController,
              hintText: 'Search ${widget.title.toLowerCase()}...',
              onChanged: (value) => setState(() => _items = _applyFilter(_allItems, value)),
              onSubmitted: _load,
              onRefresh: _load,
              onCopyCsv: _items.isEmpty ? null : _copyCsv,
            ),
            Expanded(child: _buildListBody()),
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
