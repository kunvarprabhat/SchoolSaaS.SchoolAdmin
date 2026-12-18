import 'package:flutter/material.dart';
import 'crud_models.dart';

/// Dropdown with loaded options. `isExpanded` keeps long labels from
/// overflowing.
class CrudDropdownField extends StatelessWidget {
  final CrudFieldSpec field;
  final List<DropdownMenuItem<String>> items;
  final String? value;
  final ValueChanged<String> onChanged;

  const CrudDropdownField({
    super.key,
    required this.field,
    required this.items,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: field.label, hintText: field.hint),
        items: items,
        validator: (v) {
          if (field.required && (v == null || v.isEmpty)) {
            return '${field.label} is required';
          }
          return null;
        },
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

/// Shows loading or error state while remote dropdown options load.
class CrudRemoteFieldStatus extends StatelessWidget {
  final String label;
  final String? error;
  final VoidCallback onRetry;

  const CrudRemoteFieldStatus({
    super.key,
    required this.label,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: error == null ? null : 'Could not load options',
        ),
        child: error == null
            ? Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Loading...',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13),
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: Text(
                      error!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: onRetry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
      ),
    );
  }
}
