import 'package:flutter/material.dart';

/// Small shared helpers for API-backed list screens.

void showListSnack(ScaffoldMessengerState messenger, String message, {bool isError = false}) {
  final dark = Theme.of(messenger.context).brightness == Brightness.dark;
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: isError
          ? (dark ? Colors.red.shade600 : Colors.red.shade700)
          : (dark ? Colors.green.shade600 : Colors.green.shade700),
    ),
  );
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      color: dark ? Colors.orange.withValues(alpha: 0.18) : Colors.orange.shade50,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.offline_pin_rounded, size: 16, color: dark ? Colors.orange.shade300 : Colors.orange.shade800),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'No internet. Showing saved data.',
              style: TextStyle(fontSize: 12, color: dark ? Colors.orange.shade200 : Colors.orange.shade900),
            ),
          ),
        ],
      ),
    );
  }
}

/// Search box shown above list content.
class ListSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onRefresh;
  final VoidCallback? onCopyCsv;

  const ListSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onSubmitted,
    required this.onRefresh,
    this.onCopyCsv,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: (_) => onSubmitted(),
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Copy CSV',
                icon: const Icon(Icons.copy_all_rounded),
                onPressed: onCopyCsv,
              ),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: onRefresh,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered icon and message, with an optional Retry button.
class MessageState extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  const MessageState({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
