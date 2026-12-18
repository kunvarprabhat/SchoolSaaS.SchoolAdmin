import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import '../domain/school_admin_modules.dart';
import 'widgets/clock_in_modal.dart';
import 'widgets/executive_portal_widgets.dart';

class _ExecutiveDashboardBundle {
  final Map<String, dynamic> mainData;
  final Map<String, dynamic> overviewStats;
  final Map<String, dynamic> feeStats;
  final Map<String, dynamic> attendanceStats;
  final List<Map<String, dynamic>> leaveRequests;

  const _ExecutiveDashboardBundle({
    this.mainData = const {},
    this.overviewStats = const {},
    this.feeStats = const {},
    this.attendanceStats = const {},
    this.leaveRequests = const [],
  });
}

Map<String, dynamic> _unwrapMap(dynamic raw) {
  if (raw is Map) {
    final data = raw['data'] ?? raw['Data'] ?? raw['result'] ?? raw['Result'] ?? raw;
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
  }
  return const {};
}

List<Map<String, dynamic>> _unwrapList(dynamic raw) {
  if (raw is List) {
    return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }
  if (raw is Map) {
    final data = raw['data'] ?? raw['Data'] ?? raw['items'] ?? raw['Items'] ?? raw;
    if (data is List) {
      return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
    if (data is Map) {
      final items = data['items'] ?? data['Items'] ?? data['records'] ?? [];
      if (items is List) {
        return items.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    }
  }
  return const [];
}

final _dashboardBundleProvider = FutureProvider<_ExecutiveDashboardBundle>((ref) async {
  final api = ref.watch(apiClientProvider);

  Future<dynamic> safeGet(String path) async {
    try {
      final res = await api.get<dynamic>(path);
      return res.data;
    } catch (_) {
      return null;
    }
  }

  final results = await Future.wait([
    safeGet(ApiEndpoints.dashboard),
    safeGet(ApiEndpoints.dashboardStats),
    safeGet(ApiEndpoints.dashboardFeeStats),
    safeGet(ApiEndpoints.dashboardAttendanceStats),
    safeGet('/api/LeaveRequest'),
  ]);

  return _ExecutiveDashboardBundle(
    mainData: _unwrapMap(results[0]),
    overviewStats: _unwrapMap(results[1]),
    feeStats: _unwrapMap(results[2]),
    attendanceStats: _unwrapMap(results[3]),
    leaveRequests: _unwrapList(results[4]),
  );
});

final _numberFormat = NumberFormat('#,##0.##');

/// Flattens nested maps using lowercase keys.
Map<String, dynamic> _flatten(dynamic data) {
  final flat = <String, dynamic>{};
  void collect(dynamic value, int depth) {
    if (depth > 4 || value is! Map) return;
    value.forEach((rawKey, v) {
      flat.putIfAbsent(rawKey.toString().toLowerCase(), () => v);
      if (v is Map) collect(v, depth + 1);
    });
  }

  collect(data, 0);
  return flat;
}

num? _lookupNumber(Map<String, dynamic> data, List<String> keys) {
  final flat = _flatten(data);
  for (final key in keys) {
    final value = flat[key];
    if (value is num) return value;
    if (value is String) {
      final parsed = num.tryParse(value.replaceAll(',', '').trim());
      if (parsed != null) return parsed;
    }
  }
  return null;
}

String? _lookupString(Map<String, dynamic> data, List<String> keys) {
  final flat = _flatten(data);
  for (final key in keys) {
    final value = flat[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return value.toString().trim();
    }
  }
  return null;
}

class AppDashboardScreen extends ConsumerStatefulWidget {
  final Color brandColor;
  final void Function(SchoolAdminModule module) onOpenModule;

  const AppDashboardScreen({
    super.key,
    required this.brandColor,
    required this.onOpenModule,
  });

  @override
  ConsumerState<AppDashboardScreen> createState() => _AppDashboardScreenState();
}

class _AppDashboardScreenState extends ConsumerState<AppDashboardScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    ref.invalidate(_dashboardBundleProvider);
    try {
      await ref.read(_dashboardBundleProvider.future);
    } catch (_) {}
  }

  List<SchoolAdminModule> _searchModules() {
    final q = _query.toLowerCase();
    return kSchoolAdminModules
        .where((m) =>
            m.title.toLowerCase().contains(q) ||
            m.subtitle.toLowerCase().contains(q) ||
            m.group.label.toLowerCase().contains(q))
        .toList();
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
  }

  Widget _tile(SchoolAdminModule module) {
    return ModuleTile(
      title: module.title,
      subtitle: module.subtitle,
      icon: module.icon,
      color: widget.brandColor,
      onTap: () => widget.onOpenModule(module),
    );
  }

  List<Widget> _searchResults() {
    final results = _searchModules();
    if (results.isEmpty) {
      return [
        const SizedBox(height: 28),
        MessageState(
          icon: Icons.search_off_rounded,
          message: 'No modules match "$_query".',
        ),
      ];
    }
    return [
      const SizedBox(height: 16),
      Text(
        '${results.length} ${results.length == 1 ? 'result' : 'results'}',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      ...results.map(_tile),
    ];
  }

  List<Widget> _recentSection() {
    final recentTitles = ref.watch(appSettingsProvider).recentModules;
    final modules = <SchoolAdminModule>[];
    for (final title in recentTitles) {
      final match = kSchoolAdminModules.where((m) => m.title == title);
      if (match.isNotEmpty) modules.add(match.first);
    }
    if (modules.isEmpty) return const [];
    return [
      const SizedBox(height: 16),
      _sectionTitle('Recent Modules'),
      const SizedBox(height: 8),
      ...modules.map(_tile),
    ];
  }

  void _openClockInModal({
    required String userName,
    required String clockStatus,
    String? clockInTime,
    String? clockOutTime,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ClockInModalSheet(
        brandColor: widget.brandColor,
        userName: userName,
        currentStatus: clockStatus,
        clockInTime: clockInTime,
        clockOutTime: clockOutTime,
        apiClient: ref.read(apiClientProvider),
        onSuccess: _refresh,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final bundleAsync = ref.watch(_dashboardBundleProvider);
    final bundle = bundleAsync.valueOrNull ?? const _ExecutiveDashboardBundle();
    final combined = <String, dynamic>{
      ...bundle.mainData,
      ...bundle.overviewStats,
      ...bundle.feeStats,
      ...bundle.attendanceStats,
    };

    ref.listen<AsyncValue<_ExecutiveDashboardBundle>>(_dashboardBundleProvider, (_, next) {
      final b = next.valueOrNull;
      if (b == null) return;
      final schoolName = _lookupString(
        {...b.mainData, ...b.overviewStats},
        ['schoolname', 'organizationname'],
      );
      if (schoolName != null) {
        ref.read(authProvider.notifier).updateSchoolName(schoolName);
      }
    });

    final loading = bundleAsync.isLoading;
    final name = session?.fullName ?? 'SchoolAdmin';
    final brandColor = widget.brandColor;
    final schoolName = session?.schoolName ??
        _lookupString(combined, ['schoolname', 'organizationname']) ??
        'Vidyasetu SchoolAdmin';
    final schoolCode = _lookupString(combined, ['schoolcode']) ?? '';

    String display(num? value) => value == null ? '—' : _numberFormat.format(value);

    final students = _lookupNumber(combined, ['totalstudents', 'studentscount', 'studentcount', 'totalstudent']);
    final teachers = _lookupNumber(combined, ['totalemployees', 'totalteachers', 'teacherscount', 'employeescount', 'totalstaff']);
    final classes = _lookupNumber(combined, ['totalclasses', 'classescount', 'classcount']);
    final revenue = _lookupNumber(bundle.feeStats, ['totalcollected', 'collected', 'total']) ??
        _lookupNumber(combined, ['feecollectioncollected', 'totalfeescollected', 'feescollected', 'totalcollected']);
    final pendingFees = _lookupNumber(bundle.feeStats, ['pendingdues', 'pending', 'totalpending']) ??
        _lookupNumber(combined, ['feecollectionpending', 'pendingfees', 'totalpendingfees', 'pendingamount']);
    final attendanceRate = _lookupNumber(
      {...bundle.attendanceStats, ...bundle.overviewStats},
      ['attendancepercentage', 'attendancerate', 'todayattendancerate', 'monthlyattendancerate'],
    );

    final clockStatus = _lookupString(bundle.mainData, ['todayattendancestatus']) ?? 'Not Checked In';
    final clockInTime = _lookupString(bundle.mainData, ['clockintime']);
    final clockOutTime = _lookupString(bundle.mainData, ['clockouttime']);

    final library = _unwrapMap(bundle.mainData['library']);
    final transport = _unwrapMap(bundle.mainData['transport']);
    final hostel = _unwrapMap(bundle.mainData['hostel']);
    final systemStatus = _unwrapMap(bundle.mainData['systemStatus']);

    final rawTxs = bundle.feeStats['recentTransactions'] ??
        bundle.mainData['pendingFeeDefaulters'] ??
        const [];
    final transactions = _unwrapList(rawTxs);
    final leaves = bundle.leaveRequests.isNotEmpty
        ? bundle.leaveRequests
        : _unwrapList(bundle.mainData['leaveRequests']);

    final subtitle = loading ? 'Loading…' : 'Live';

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        children: [
          ExecutiveContextBanner(
            schoolName: schoolName,
            schoolCode: schoolCode,
            userName: name,
            clockStatus: clockStatus,
            loading: loading,
            brandColor: brandColor,
            onRefresh: _refresh,
            onClockTap: () => _openClockInModal(
              userName: name,
              clockStatus: clockStatus,
              clockInTime: clockInTime,
              clockOutTime: clockOutTime,
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Quick Actions'),
          const SizedBox(height: 10),
          QuickActionsGrid(
            brandColor: brandColor,
            onStudents: () => widget.onOpenModule(findModule('Students')),
            onCollectFee: () => widget.onOpenModule(findModule('Fees')),
            onStaff: () => widget.onOpenModule(findModule('Teachers')),
            onOrgSettings: () => widget.onOpenModule(findModule('Organization Settings')),
            onLeaves: () => widget.onOpenModule(findModule('Leave Requests')),
            onClockIn: () => _openClockInModal(
              userName: name,
              clockStatus: clockStatus,
              clockInTime: clockInTime,
              clockOutTime: clockOutTime,
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Executive KPIs'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.34,
            children: [
              KpiCard(
                label: 'Revenue Collected',
                value: revenue == null ? '—' : '₹${display(revenue)}',
                icon: Icons.account_balance_wallet_rounded,
                color: const Color(0xFF059669),
                subtitle: subtitle,
              ),
              KpiCard(
                label: 'Pending Dues',
                value: pendingFees == null ? '—' : '₹${display(pendingFees)}',
                icon: Icons.warning_amber_rounded,
                color: const Color(0xFFD97706),
                subtitle: subtitle,
              ),
              KpiCard(
                label: 'Total Students',
                value: display(students),
                icon: Icons.groups_rounded,
                color: brandColor,
                subtitle: subtitle,
              ),
              KpiCard(
                label: 'Staff & Teachers',
                value: display(teachers),
                icon: Icons.badge_rounded,
                color: const Color(0xFF0284C7),
                subtitle: subtitle,
              ),
              KpiCard(
                label: 'Classes',
                value: display(classes),
                icon: Icons.class_rounded,
                color: const Color(0xFF7C3AED),
                subtitle: subtitle,
              ),
              KpiCard(
                label: 'Avg Attendance',
                value: attendanceRate == null ? '—' : '${display(attendanceRate)}%',
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF0D9488),
                subtitle: subtitle,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _sectionTitle('Campus Operational Pulse'),
          const SizedBox(height: 10),
          CampusPulseGrid(
            library: library,
            transport: transport,
            hostel: hostel,
            systemStatus: systemStatus,
          ),
          const SizedBox(height: 14),
          RecentFeeTransactionsCard(
            transactions: transactions,
            onViewAll: () => widget.onOpenModule(findModule('Fees')),
          ),
          const SizedBox(height: 10),
          LeaveOverviewCard(
            leaves: leaves,
            onManage: () => widget.onOpenModule(findModule('Leave Requests')),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'Search all 55+ modules...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          if (_query.isNotEmpty)
            ..._searchResults()
          else ...[
            ..._recentSection(),
            for (final group in SchoolAdminModuleGroup.values) ...[
              const SizedBox(height: 16),
              _sectionTitle('${group.label} • ${modulesInGroup(group).length} modules'),
              const SizedBox(height: 8),
              ...modulesInGroup(group).map(_tile),
            ],
          ],
        ],
      ),
    );
  }
}
