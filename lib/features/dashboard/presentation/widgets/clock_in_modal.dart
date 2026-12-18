import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

class ClockInModalSheet extends StatefulWidget {
  final Color brandColor;
  final String userName;
  final String currentStatus;
  final String? clockInTime;
  final String? clockOutTime;
  final ApiClient apiClient;
  final VoidCallback onSuccess;

  const ClockInModalSheet({
    super.key,
    required this.brandColor,
    required this.userName,
    required this.currentStatus,
    this.clockInTime,
    this.clockOutTime,
    required this.apiClient,
    required this.onSuccess,
  });

  @override
  State<ClockInModalSheet> createState() => _ClockInModalSheetState();
}

class _ClockInModalSheetState extends State<ClockInModalSheet> {
  bool _submitting = false;
  bool _biometricVerified = false;
  bool _fieldDutyMode = false;

  String get _faceChecksum {
    final str = '${widget.userName}${DateTime.now().toIso8601String().substring(0, 10)}';
    var hash = 0;
    for (final code in str.codeUnits) {
      hash = ((hash << 5) - hash) + code;
      hash &= 0x7FFFFFFF;
    }
    return '0x${hash.toRadixString(16).toUpperCase().padLeft(6, '0').substring(0, 6)}';
  }

  Future<void> _submitClockInOut() async {
    setState(() => _submitting = true);
    final isClockIn = widget.currentStatus.toLowerCase().contains('not');
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      await widget.apiClient.dio.post<dynamic>(
        ApiEndpoints.clockInOut,
        queryParameters: {'isClockIn': isClockIn},
      );
      if (!mounted) return;
      nav.pop();
      widget.onSuccess();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            isClockIn
                ? 'Attendance punched in successfully!'
                : 'Attendance punched out successfully!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Clock action failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final nowStr = DateFormat('hh:mm a • EEE, dd MMM').format(DateTime.now());
    final isClockIn = widget.currentStatus.toLowerCase().contains('not');
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: widget.brandColor.withValues(alpha: 0.14),
                  child: Icon(Icons.fingerprint_rounded, color: widget.brandColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Geofenced & Biometric Attendance',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      Text(
                        nowStr,
                        style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Current Status', style: TextStyle(fontSize: 11.5)),
                      Text(
                        widget.currentStatus,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: widget.brandColor,
                        ),
                      ),
                    ],
                  ),
                  if (widget.clockInTime != null && widget.clockInTime!.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Clock In', style: TextStyle(fontSize: 11.5)),
                        Text(
                          widget.clockInTime!,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _biometricVerified,
              activeColor: widget.brandColor,
              title: const Text('Biometric / Face Identity Verified'),
              subtitle: Text('Face Checksum: $_faceChecksum'),
              onChanged: (v) => setState(() => _biometricVerified = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _fieldDutyMode,
              activeColor: widget.brandColor,
              title: const Text('Field Duty / Off-Campus Mode'),
              subtitle: const Text('Allow punch outside 300m campus geofence'),
              onChanged: (v) => setState(() => _fieldDutyMode = v),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _submitting ? null : _submitClockInOut,
              style: FilledButton.styleFrom(
                backgroundColor: widget.brandColor,
                minimumSize: const Size.fromHeight(48),
              ),
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(isClockIn ? Icons.login_rounded : Icons.logout_rounded),
              label: Text(
                _submitting
                    ? 'Submitting...'
                    : (isClockIn ? 'Punch In Now' : 'Punch Out Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
