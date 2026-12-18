import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../data/organization_profile_repository.dart';

class OrgAssetUploadCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String fieldKey;
  final TextEditingController controller;
  final OrganizationProfileRepository repository;
  final Color brandColor;
  final List<String> allowedExtensions;
  final VoidCallback onChanged;

  const OrgAssetUploadCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fieldKey,
    required this.controller,
    required this.repository,
    required this.brandColor,
    this.allowedExtensions = const ['png', 'jpg', 'jpeg', 'webp', 'svg', 'ico'],
    required this.onChanged,
  });

  @override
  State<OrgAssetUploadCard> createState() => _OrgAssetUploadCardState();
}

class _OrgAssetUploadCardState extends State<OrgAssetUploadCard> {
  bool _uploading = false;
  double _progress = 0;
  Uint8List? _localPreviewBytes;

  Future<void> _pickAndUpload() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: widget.allowedExtensions,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read file bytes.')),
        );
        return;
      }

      if (bytes.length > 5 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File size exceeds 5 MB limit.')),
        );
        return;
      }

      setState(() {
        _uploading = true;
        _progress = 0.05;
        if (!file.name.toLowerCase().endsWith('.svg') &&
            !file.name.toLowerCase().endsWith('.pdf')) {
          _localPreviewBytes = bytes;
        } else {
          _localPreviewBytes = null;
        }
      });

      String uploadedPath;
      try {
        uploadedPath = await widget.repository.uploadDocument(
          fileName: file.name,
          bytes: bytes,
          onSendProgress: (sent, total) {
            if (total > 0 && mounted) {
              setState(() => _progress = sent / total);
            }
          },
        );
      } catch (_) {
        // Fallback to OrganizationProfileController's base64 upload-file endpoint
        final ext = file.extension?.toLowerCase() ?? 'png';
        final mime = ext == 'svg'
            ? 'image/svg+xml'
            : ext == 'pdf'
                ? 'application/pdf'
                : 'image/$ext';
        final dataUri = 'data:$mime;base64,${base64Encode(bytes)}';
        uploadedPath = await widget.repository.uploadBrandingFileBase64(
          fileType: widget.fieldKey,
          fileName: file.name,
          base64Data: dataUri,
        );
      }

      if (!mounted) return;
      widget.controller.text = uploadedPath;
      widget.onChanged();
      setState(() {
        _uploading = false;
        _progress = 1.0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.title} uploaded successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPath = widget.controller.text.trim();
    final fullUrl = widget.repository.resolveFileUrl(currentPath);
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _localPreviewBytes != null
                      ? Image.memory(_localPreviewBytes!, fit: BoxFit.contain)
                      : fullUrl.isNotEmpty
                          ? Image.network(
                              fullUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Icon(
                                Icons.broken_image_outlined,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            )
                          : Icon(
                              Icons.image_outlined,
                              color: colorScheme.onSurfaceVariant,
                            ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      if (currentPath.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          currentPath,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: widget.brandColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (_uploading) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: _progress > 0 ? _progress : null,
                color: widget.brandColor,
              ),
              const SizedBox(height: 4),
              Text(
                'Uploading ${(100 * _progress).round()}%...',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: _uploading ? null : _pickAndUpload,
                  style: FilledButton.styleFrom(backgroundColor: widget.brandColor),
                  icon: const Icon(Icons.upload_file_rounded, size: 18),
                  label: Text(currentPath.isEmpty ? 'Upload File' : 'Replace'),
                ),
                const SizedBox(width: 8),
                if (currentPath.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: _uploading
                        ? null
                        : () {
                            widget.controller.clear();
                            setState(() => _localPreviewBytes = null);
                            widget.onChanged();
                          },
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Clear'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
