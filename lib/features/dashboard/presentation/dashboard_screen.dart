import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import '../domain/school_admin_modules.dart';

final _dashboardStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final res = await api.get<dynamic>(ApiEndpoints.dashboard);
  final body = res.data;
  if (body is Map) {
    final data = body['data'] ?? body['Data'] ?? body['result'] ?? body['Result'] ?? body;
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
  }
  return const <String, dynamic>{};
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

/// Finds the first numeric value in a nested response for any of [keys].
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

/// Finds the first non-empty text value in a nested response for [keys].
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
    ref.invalidate(_dashboardStatsProvider);
    try {
      await ref.read(_dashboardStatsProvider.future);
    } catch (_) {
      // The error state is rendered from the provider.
    }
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
        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant),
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
      _sectionTitle('Recent'),
      const SizedBox(height: 8),
      ...modules.map(_tile),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final statsAsync = ref.watch(_dashboardStatsProvider);
    final stats = statsAsync.valueOrNull ?? const <String, dynamic>{};

    // The login response has no school name. The dashboard response has it.
    ref.listen<AsyncValue<Map<String, dynamic>>>(_dashboardStatsProvider, (_, next) {
      final data = next.valueOrNull;
      if (data == null) return;
      final schoolName = _lookupString(data, ['schoolname']);
      if (schoolName != null) {
        ref.read(authProvider.notifier).updateSchoolName(schoolName);
      }
    });
    final loading = statsAsync.isLoading;
    final name = session?.fullName ?? 'User';
    final brandColor = widget.brandColor;

    String display(num? value) => value == null ? '—' : _numberFormat.format(value);

    final students = _lookupNumber(stats, ['totalstudents', 'studentscount', 'studentcount', 'totalstudent', 'students']);
    final teachers = _lookupNumber(stats, ['totalteachers', 'teacherscount', 'teachercount', 'totalemployees', 'employeescount', 'totalstaff', 'employees']);
    final classes = _lookupNumber(stats, ['totalclasses', 'classescount', 'classcount', 'totalclass', 'classes']);
    final fees = _lookupNumber(stats, ['feecollectioncollected', 'totalfeescollected', 'feescollected', 'totalfeecollection', 'feecollection', 'collectedamount', 'totalcollected', 'totalfees']);
    final pendingFees = _lookupNumber(stats, ['feecollectionpending', 'pendingfees', 'totalpendingfees', 'pendingamount', 'totalpending', 'pendingcollection']);

    final subtitle = loading ? 'Loading…' : 'Total';

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [brandColor, brandColor.withValues(alpha: 0.78)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, $name',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        session?.schoolName != null && session!.schoolName!.isNotEmpty
                            ? session.schoolName!
                            : 'Students, teachers, classes, fees, timetable & reports',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: loading ? null : _refresh,
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (statsAsync.hasError) ...[
            Builder(
              builder: (ctx) {
                final dark = Theme.of(ctx).brightness == Brightness.dark;
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: dark ? Colors.orange.withValues(alpha: 0.18) : Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: dark ? Colors.orange.shade700 : Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.cloud_off_rounded, size: 18, color: dark ? Colors.orange.shade300 : Colors.orange.shade800),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Could not load live stats. Pull down to retry.',
                          style: TextStyle(color: dark ? Colors.orange.shade200 : Colors.orange.shade900, fontSize: 12.5),
                        ),
                      ),
                      TextButton(
                        onPressed: _refresh,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.32,
            children: [
              KpiCard(label: 'Students', value: display(students), icon: Icons.groups_rounded, color: brandColor, subtitle: subtitle),
              KpiCard(label: 'Teachers', value: display(teachers), icon: Icons.badge_rounded, color: brandColor, subtitle: subtitle),
              KpiCard(label: 'Classes', value: display(classes), icon: Icons.class_rounded, color: brandColor, subtitle: subtitle),
              KpiCard(
                label: 'Fees Collected',
                value: display(fees),
                icon: Icons.payments_rounded,
                color: brandColor,
                subtitle: pendingFees != null ? 'Pending ${display(pendingFees)}' : (loading ? 'Loading…' : 'Collected'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: 'Search modules...',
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
