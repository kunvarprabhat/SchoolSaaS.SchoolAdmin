import 'package:flutter/material.dart';
import 'crud_models.dart';

/// Bottom details sheet for one API row: title, key-value rows, linked
/// modules and Edit/Delete buttons.
class DetailsSheet extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Map<String, dynamic> row;
  final List<LinkedModule> links;
  final bool canEdit;
  final bool canDelete;
  final void Function(LinkedModule link) onOpenLink;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DetailsSheet({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.row,
    required this.links,
    required this.canEdit,
    required this.canDelete,
    required this.onOpenLink,
    required this.onEdit,
    required this.onDelete,
  });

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

  @override
  Widget build(BuildContext context) {
    final entries = row.entries
        .where((e) => e.value != null && e.value.toString().isNotEmpty)
        .take(20);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.14),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const Divider(height: 24),
        ...entries.map(
          (e) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 130,
                  child: Text(
                    _humanize(e.key),
                    style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
                  ),
                ),
                Expanded(
                  child: Text(_formatValue(e.value), style: const TextStyle(fontSize: 13.5)),
                ),
              ],
            ),
          ),
        ),
        if (links.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'Open for this record',
            style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: links
                .map(
                  (link) => OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: color),
                    onPressed: () => onOpenLink(link),
                    icon: Icon(link.icon, size: 18),
                    label: Text(link.title),
                  ),
                )
                .toList(),
          ),
        ],
        const SizedBox(height: 16),
        if (canEdit || canDelete)
          Row(
            children: [
              if (canEdit)
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('Edit'),
                  ),
                ),
              if (canEdit && canDelete) const SizedBox(width: 12),
              if (canDelete)
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Delete'),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
