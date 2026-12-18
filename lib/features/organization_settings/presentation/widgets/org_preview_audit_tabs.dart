import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../data/organization_profile_repository.dart';

class OrgLayoutPreviewTab extends StatelessWidget {
  final OrganizationProfileRepository repository;
  final String organizationName;
  final String shortName;
  final String primaryHex;
  final String secondaryHex;
  final String accentHex;
  final String headerLogoPath;
  final String principalSigPath;
  final String officialSealPath;
  final String reportFooterText;
  final String copyrightText;

  const OrgLayoutPreviewTab({
    super.key,
    required this.repository,
    required this.organizationName,
    required this.shortName,
    required this.primaryHex,
    required this.secondaryHex,
    required this.accentHex,
    required this.headerLogoPath,
    required this.principalSigPath,
    required this.officialSealPath,
    required this.reportFooterText,
    required this.copyrightText,
  });

  @override
  Widget build(BuildContext context) {
    final primary = parseHexColor(primaryHex, fallback: const Color(0xFF1e40af));
    final secondary = parseHexColor(secondaryHex, fallback: const Color(0xFF0d9488));
    final accent = parseHexColor(accentHex, fallback: const Color(0xFFf59e0b));
    final logoUrl = repository.resolveFileUrl(headerLogoPath);
    final sigUrl = repository.resolveFileUrl(principalSigPath);
    final sealUrl = repository.resolveFileUrl(officialSealPath);
    final displayTitle = organizationName.trim().isEmpty ? 'Your Organization Name' : organizationName.trim();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Live ERP Header & Branding Preview',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [primary, secondary]),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: logoUrl.isNotEmpty
                          ? Image.network(
                              logoUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  Icon(Icons.apartment_rounded, color: primary),
                            )
                          : Icon(Icons.apartment_rounded, color: primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          if (shortName.trim().isNotEmpty)
                            Text(
                              shortName.trim(),
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sample Report / Certificate Footer',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          children: [
                            SizedBox(
                              width: 80,
                              height: 40,
                              child: sigUrl.isNotEmpty
                                  ? Image.network(
                                      sigUrl,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.draw_outlined, size: 22),
                                    )
                                  : const Icon(Icons.draw_outlined, size: 22),
                            ),
                            const Text('Principal Signature', style: TextStyle(fontSize: 11)),
                          ],
                        ),
                        Column(
                          children: [
                            SizedBox(
                              width: 60,
                              height: 40,
                              child: sealUrl.isNotEmpty
                                  ? Image.network(
                                      sealUrl,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.verified_outlined, size: 22),
                                    )
                                  : const Icon(Icons.verified_outlined, size: 22),
                            ),
                            const Text('Official Seal', style: TextStyle(fontSize: 11)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    if (reportFooterText.trim().isNotEmpty)
                      Text(
                        reportFooterText.trim(),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    const SizedBox(height: 4),
                    Text(
                      copyrightText.trim().isEmpty
                          ? '© ${DateTime.now().year} $displayTitle'
                          : copyrightText.trim(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class OrgAuditBackupTab extends StatelessWidget {
  final Color brandColor;
  final bool loadingAudits;
  final List<Map<String, dynamic>> auditHistory;
  final VoidCallback onRefreshAudits;
  final Future<String> Function() onExport;
  final Future<void> Function(String jsonConfig) onImport;

  const OrgAuditBackupTab({
    super.key,
    required this.brandColor,
    required this.loadingAudits,
    required this.auditHistory,
    required this.onRefreshAudits,
    required this.onExport,
    required this.onImport,
  });

  Future<void> _handleExport(BuildContext context) async {
    try {
      final jsonStr = await onExport();
      await Clipboard.setData(ClipboardData(text: jsonStr));
      if (!context.mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Branding Backup Exported'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'JSON backup has been copied to your clipboard.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(
                    jsonStr,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
          ],
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _handleImportFile(BuildContext context) async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['json', 'txt'],
        withData: true,
      );
      if (res == null || res.files.isEmpty) return;
      final bytes = res.files.single.bytes;
      if (bytes == null) return;
      final jsonText = utf8.decode(bytes);
      jsonDecode(jsonText); // validate JSON syntax

      if (!context.mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Restore Branding Configuration?'),
          content: const Text(
            'This will overwrite your current theme, logos, and branding settings with the selected JSON file.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Restore')),
          ],
        ),
      );
      if (confirmed == true) {
        await onImport(jsonText);
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid JSON backup: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Configuration Backup & Restore',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Export your organization branding as JSON or restore from a previous backup.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _handleExport(context),
                      style: FilledButton.styleFrom(backgroundColor: brandColor),
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Export JSON'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _handleImportFile(context),
                      icon: const Icon(Icons.upload_rounded, size: 18),
                      label: const Text('Import JSON'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                'Audit History',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              onPressed: loadingAudits ? null : onRefreshAudits,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh Audit Logs',
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (loadingAudits)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (auditHistory.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'No OrganizationProfile audit logs found.',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          )
        else
          ...auditHistory.map((item) {
            final action = (item['action'] ?? item['Action'] ?? item['eventType'] ?? 'Update').toString();
            final user = (item['userName'] ?? item['UserName'] ?? item['performedBy'] ?? 'System').toString();
            final date = (item['createdDate'] ?? item['CreatedDate'] ?? item['timestamp'] ?? '').toString();
            final details = (item['details'] ?? item['Details'] ?? item['changes'] ?? '').toString();
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: brandColor.withValues(alpha: 0.12),
                  child: Icon(Icons.history_rounded, color: brandColor, size: 18),
                ),
                title: Text(action, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                  [user, date, if (details.isNotEmpty) details].where((s) => s.isNotEmpty).join(' • '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }),
      ],
    );
  }
}
