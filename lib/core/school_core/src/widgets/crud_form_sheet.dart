import 'package:flutter/material.dart';
import 'crud_field_widgets.dart';
import 'crud_models.dart';

/// Bottom-sheet form used to create or edit records. Field specs come from
/// [CrudFieldSpec]; the parent supplies [loadOptions] and [onSubmit].
class CrudFormSheet extends StatefulWidget {
  final String title;
  final Color brandColor;
  final List<CrudFieldSpec> fields;
  final Map<String, dynamic>? initialData;
  final Future<List<Map<String, dynamic>>> Function(String endpoint)? loadOptions;
  final Future<void> Function(Map<String, dynamic> payload) onSubmit;

  const CrudFormSheet({
    super.key,
    required this.title,
    required this.brandColor,
    required this.fields,
    required this.onSubmit,
    this.initialData,
    this.loadOptions,
  });

  @override
  State<CrudFormSheet> createState() => _CrudFormSheetState();
}

class _CrudFormSheetState extends State<CrudFormSheet> {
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

  Widget _buildField(CrudFieldSpec f) {
    if (f.type == CrudFieldType.remoteDropdown) {
      final loading = _remoteLoading[f.key] == true;
      final error = _remoteError[f.key];
      if (loading || error != null) {
        return CrudRemoteFieldStatus(
          label: f.label,
          error: error,
          onRetry: () => _loadRemoteOptions(f),
        );
      }
      final options = _remoteOptions[f.key] ?? const <Map<String, dynamic>>[];
      final current = _dropdownValues[f.key];
      final valid = options.any((r) => _optionId(f, r) == current);
      return CrudDropdownField(
        field: f,
        value: valid ? current : (options.isEmpty ? null : _optionId(f, options.first)),
        items: options
            .map((r) => DropdownMenuItem(value: _optionId(f, r), child: Text(_optionLabel(f, r))))
            .toList(),
        onChanged: (v) => _dropdownValues[f.key] = v,
      );
    }
    if (f.type == CrudFieldType.dropdown) {
      final current = _dropdownValues[f.key];
      return CrudDropdownField(
        field: f,
        value: f.options.contains(current) ? current : (f.options.isNotEmpty ? f.options.first : null),
        items: f.options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
        onChanged: (v) => _dropdownValues[f.key] = v,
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
                Builder(
                  builder: (ctx) {
                    final dark = Theme.of(ctx).brightness == Brightness.dark;
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: dark ? Colors.red.withValues(alpha: 0.18) : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: dark ? Colors.red.shade700 : Colors.red.shade200),
                      ),
                      child: Text(_error!, style: TextStyle(color: dark ? Colors.red.shade200 : Colors.red.shade800, fontSize: 12.5)),
                    );
                  },
                ),
              ],
              const SizedBox(height: 12),
              ...widget.fields.map(_buildField),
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
