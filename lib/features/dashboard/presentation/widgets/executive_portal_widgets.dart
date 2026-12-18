import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final _currencyFmt = NumberFormat('#,##0');

class ExecutiveContextBanner extends StatelessWidget {
  final String schoolName;
  final String schoolCode;
  final String userName;
  final String clockStatus;
  final bool loading;
  final Color brandColor;
  final VoidCallback onRefresh;
  final VoidCallback onClockTap;

  const ExecutiveContextBanner({
    super.key,
    required this.schoolName,
    required this.schoolCode,
    required this.userName,
    required this.clockStatus,
    required this.loading,
    required this.brandColor,
    required this.onRefresh,
    required this.onClockTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCheckedIn = clockStatus.toLowerCase().contains('checked in');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF0F172A),
            brandColor.withValues(alpha: 0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: brandColor.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified_user_rounded, size: 12, color: Colors.greenAccent),
                    const SizedBox(width: 4),
                    Text(
                      schoolCode.isNotEmpty ? 'TENANT • $schoolCode' : 'TENANT SCOPED',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Sync Data',
                onPressed: loading ? null : onRefresh,
                icon: loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            schoolName.isNotEmpty ? schoolName : 'Vidyasetu SchoolAdmin',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Welcome, $userName • Executive Portal',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: onClockTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Icon(
                    isCheckedIn ? Icons.logout_rounded : Icons.fingerprint_rounded,
                    color: isCheckedIn ? Colors.amberAccent : Colors.lightGreenAccent,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Attendance: $clockStatus',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  const Text(
                    'Clock In/Out →',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class QuickActionsGrid extends StatelessWidget {
  final Color brandColor;
  final VoidCallback onStudents;
  final VoidCallback onCollectFee;
  final VoidCallback onStaff;
  final VoidCallback onOrgSettings;
  final VoidCallback onLeaves;
  final VoidCallback onClockIn;

  const QuickActionsGrid({
    super.key,
    required this.brandColor,
    required this.onStudents,
    required this.onCollectFee,
    required this.onStaff,
    required this.onOrgSettings,
    required this.onLeaves,
    required this.onClockIn,
  });

  @override
  Widget build(BuildContext context) {
    final actions = [
      (label: 'Students', icon: Icons.groups_rounded, color: const Color(0xFF4F46E5), onTap: onStudents),
      (label: 'Collect Fee', icon: Icons.payments_rounded, color: const Color(0xFF059669), onTap: onCollectFee),
      (label: 'Staff', icon: Icons.badge_rounded, color: const Color(0xFF0284C7), onTap: onStaff),
      (label: 'Org Settings', icon: Icons.tune_rounded, color: const Color(0xFF7C3AED), onTap: onOrgSettings),
      (label: 'Leaves', icon: Icons.event_busy_rounded, color: const Color(0xFFD97706), onTap: onLeaves),
      (label: 'Clock In/Out', icon: Icons.fingerprint_rounded, color: brandColor, onTap: onClockIn),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.25,
      ),
      itemBuilder: (context, index) {
        final item = actions[index];
        return InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: item.color.withValues(alpha: 0.12),
                  child: Icon(item.icon, size: 18, color: item.color),
                ),
                const SizedBox(height: 6),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class CampusPulseGrid extends StatelessWidget {
  final Map<String, dynamic> library;
  final Map<String, dynamic> transport;
  final Map<String, dynamic> hostel;
  final Map<String, dynamic> systemStatus;

  const CampusPulseGrid({
    super.key,
    required this.library,
    required this.transport,
    required this.hostel,
    required this.systemStatus,
  });

  String _val(Map<String, dynamic> map, List<String> keys, {String fallback = '0'}) {
    for (final k in keys) {
      final v = map[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.25,
      children: [
        _PulseCard(
          title: 'Library',
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF4F46E5),
          lines: [
            'Books: ${_val(library, ['totalBooks', 'TotalBooks'])}',
            'Issued: ${_val(library, ['issuedBooks', 'IssuedBooks'])} • Due: ${_val(library, ['overdueBooks', 'OverdueBooks'])}',
          ],
        ),
        _PulseCard(
          title: 'Transport',
          icon: Icons.directions_bus_rounded,
          color: const Color(0xFF059669),
          lines: [
            'Vehicles: ${_val(transport, ['vehiclesCount', 'VehiclesCount'])} • Drivers: ${_val(transport, ['driversCount', 'DriversCount'])}',
            'Routes: ${_val(transport, ['routesCount', 'RoutesCount'])}',
          ],
        ),
        _PulseCard(
          title: 'Hostel',
          icon: Icons.hotel_rounded,
          color: const Color(0xFFD97706),
          lines: [
            'Rooms: ${_val(hostel, ['roomsCount', 'RoomsCount'])}',
            'Occupied: ${_val(hostel, ['occupiedBeds', 'OccupiedBeds'])} • Free: ${_val(hostel, ['availableBeds', 'AvailableBeds'])}',
          ],
        ),
        _PulseCard(
          title: 'Cloud & API',
          icon: Icons.cloud_done_rounded,
          color: const Color(0xFF0284C7),
          lines: [
            'API: ${_val(systemStatus, ['apiStatus', 'ApiStatus'], fallback: 'Healthy')}',
            'DB: ${_val(systemStatus, ['databaseStatus', 'DatabaseStatus'], fallback: 'Healthy')}',
          ],
        ),
      ],
    );
  }
}

class _PulseCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> lines;

  const _PulseCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: color.withValues(alpha: 0.14),
                  child: Icon(icon, size: 16, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final l in lines)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      l,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: colorScheme.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class RecentFeeTransactionsCard extends StatelessWidget {
  final List<Map<String, dynamic>> transactions;
  final VoidCallback onViewAll;

  const RecentFeeTransactionsCard({
    super.key,
    required this.transactions,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent Fee Transactions / Dues',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                ),
                TextButton(onPressed: onViewAll, child: const Text('View All')),
              ],
            ),
            if (transactions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No recent fee transactions found.',
                  style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12.5),
                ),
              )
            else
              ...transactions.take(5).map((tx) {
                final student = (tx['studentName'] ?? tx['name'] ?? 'Student').toString();
                final receipt = (tx['receiptNo'] ?? tx['invoiceNo'] ?? tx['receiptNumber'] ?? '-').toString();
                final status = (tx['status'] ?? 'Due').toString();
                final rawAmt = tx['amount'] ?? tx['pendingAmount'] ?? 0;
                final amt = rawAmt is num ? rawAmt : num.tryParse(rawAmt.toString()) ?? 0;
                final isDue = status.toLowerCase().contains('due') || status.toLowerCase().contains('pending');
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(student, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: Text(receipt, style: const TextStyle(fontSize: 11.5)),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${_currencyFmt.format(amt)}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isDue ? Colors.red.shade600 : Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class LeaveOverviewCard extends StatelessWidget {
  final List<Map<String, dynamic>> leaves;
  final VoidCallback onManage;

  const LeaveOverviewCard({
    super.key,
    required this.leaves,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    final pending = leaves
        .where((l) => (l['status'] ?? '').toString().toLowerCase() == 'pending')
        .toList();
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Leave Requests (${pending.length} Pending)',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                ),
                TextButton(onPressed: onManage, child: const Text('Manage')),
              ],
            ),
            if (leaves.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'No leave requests recorded.',
                  style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 12.5),
                ),
              )
            else
              ...leaves.take(4).map((l) {
                final emp = (l['employeeName'] ?? l['staffName'] ?? l['applicantName'] ?? 'Staff').toString();
                final type = (l['leaveTypeName'] ?? l['leaveType'] ?? 'Leave').toString();
                final status = (l['status'] ?? 'Pending').toString();
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(emp, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  subtitle: Text(type, style: const TextStyle(fontSize: 11.5)),
                  trailing: Chip(
                    label: Text(status, style: const TextStyle(fontSize: 10.5)),
                    visualDensity: VisualDensity.compact,
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
