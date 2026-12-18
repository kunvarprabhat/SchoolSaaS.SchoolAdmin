import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

/// Searchable picker that loads [endpoint] and returns the picked record id.
class RecordPickerScreen extends ConsumerStatefulWidget {
  final Color brandColor;
  final String appBarTitle;
  final String searchHint;
  final String itemLabel;
  final String fallbackName;
  final String endpoint;
  final IconData icon;
  final List<String> nameKeys;
  final List<String> subtitleKeys;
  final List<String> idKeys;
  final void Function(BuildContext context, dynamic id) onPicked;

  const RecordPickerScreen({
    super.key,
    required this.brandColor,
    required this.appBarTitle,
    required this.searchHint,
    required this.itemLabel,
    required this.fallbackName,
    required this.endpoint,
    required this.icon,
    required this.nameKeys,
    required this.subtitleKeys,
    required this.idKeys,
    required this.onPicked,
  });

  @override
  ConsumerState<RecordPickerScreen> createState() => _RecordPickerScreenState();
}

class _RecordPickerScreenState extends ConsumerState<RecordPickerScreen> {
  final _searchController = TextEditingController();
  List<Map<String, dynamic>> _rows = const [];
  bool _loading = true;
  String? _error;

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
      final data = await ref.read(apiClientProvider).fetchList(widget.endpoint);
      if (mounted) {
        setState(() {
          _rows = data;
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

  String _nameOf(Map<String, dynamic> row) {
    for (final key in widget.nameKeys) {
      final v = row[key];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString().trim();
    }
    final first = (row['firstName'] ?? row['FirstName'] ?? '').toString().trim();
    final last = (row['lastName'] ?? row['LastName'] ?? '').toString().trim();
    final full = '$first $last'.trim();
    return full.isEmpty ? widget.fallbackName : full;
  }

  String _subtitleOf(Map<String, dynamic> row) {
    final parts = <String>[];
    for (final key in widget.subtitleKeys) {
      final v = row[key];
      if (v != null && v.toString().trim().isNotEmpty) parts.add(v.toString().trim());
    }
    return parts.join(' • ');
  }

  dynamic _idOf(Map<String, dynamic> row) {
    for (final key in widget.idKeys) {
      final v = row[key];
      if (v != null && v.toString().trim().isNotEmpty) return v;
    }
    return null;
  }

  List<Map<String, dynamic>> _filtered() {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _rows;
    return _rows
        .where((row) => row.values.any((v) => v != null && v.toString().toLowerCase().contains(q)))
        .toList();
  }

  void _pick(Map<String, dynamic> row) {
    final id = _idOf(row);
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.fallbackName} ID not available for this record.')),
      );
      return;
    }
    widget.onPicked(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final rows = _filtered();
    return Scaffold(
      appBar: AppBar(title: Text(widget.appBarTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: widget.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _load,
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
                    : rows.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(widget.icon, size: 44, color: Colors.grey.shade400),
                                  const SizedBox(height: 10),
                                  Text(
                                    _searchController.text.trim().isEmpty
                                        ? 'No ${widget.itemLabel} found.'
                                        : 'No ${widget.itemLabel} match "${_searchController.text.trim()}".',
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
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount: rows.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 8),
                              itemBuilder: (_, idx) {
                                final row = rows[idx];
                                final subtitle = _subtitleOf(row);
                                return Card(
                                  child: ListTile(
                                    onTap: () => _pick(row),
                                    leading: CircleAvatar(
                                      backgroundColor: widget.brandColor.withValues(alpha: 0.12),
                                      child: Icon(widget.icon, color: widget.brandColor, size: 20),
                                    ),
                                    title: Text(
                                      _nameOf(row),
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                    subtitle: subtitle.isEmpty ? null : Text(subtitle),
                                    trailing: const Icon(Icons.chevron_right_rounded),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
