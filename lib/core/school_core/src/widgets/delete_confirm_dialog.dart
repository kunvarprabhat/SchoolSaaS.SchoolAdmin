import 'package:flutter/material.dart';

/// Asks the user to confirm a delete. Returns true only when confirmed.
Future<bool> showDeleteConfirmDialog(
  BuildContext context, {
  required String title,
  required String recordName,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Delete $title?'),
      content: Text('Remove "$recordName"? This action may be irreversible.'),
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
  return ok == true;
}
