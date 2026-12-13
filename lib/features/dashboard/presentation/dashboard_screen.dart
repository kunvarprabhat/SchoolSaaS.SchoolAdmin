import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

class AppDashboardScreen extends ConsumerWidget {
  final Color brandColor;
  final void Function(int moduleIndex) onOpenModule;

  const AppDashboardScreen({
    super.key,
    required this.brandColor,
    required this.onOpenModule,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;
    final name = session?.fullName ?? 'User';

    return ListView(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, $name',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Students, teachers, classes, fees, timetable & reports',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.32,
          children: [
          KpiCard(label: 'Students', value: 'Directory', icon: Icons.groups_rounded, color: brandColor, subtitle: 'Active'),
          KpiCard(label: 'Teachers', value: 'Faculty', icon: Icons.badge_rounded, color: brandColor, subtitle: 'Staff'),
          KpiCard(label: 'Classes', value: 'Sections', icon: Icons.class_rounded, color: brandColor, subtitle: 'Academic'),
          KpiCard(label: 'Reports', value: 'Analytics', icon: Icons.assessment_rounded, color: brandColor, subtitle: 'Insights'),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Modules',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ModuleTile(title: 'School Profile', subtitle: 'Campus profile & settings', icon: Icons.location_city_rounded, color: brandColor, onTap: () => onOpenModule(0)),
        ModuleTile(title: 'Students', subtitle: 'Student management', icon: Icons.groups_rounded, color: brandColor, onTap: () => onOpenModule(1)),
        ModuleTile(title: 'Teachers', subtitle: 'Teacher & staff management', icon: Icons.badge_rounded, color: brandColor, onTap: () => onOpenModule(2)),
        ModuleTile(title: 'Classes', subtitle: 'Classes & sections', icon: Icons.class_rounded, color: brandColor, onTap: () => onOpenModule(3)),
        ModuleTile(title: 'Fees', subtitle: 'Fees management', icon: Icons.payments_rounded, color: brandColor, onTap: () => onOpenModule(4)),
        ModuleTile(title: 'Timetable', subtitle: 'Class timetable schedule', icon: Icons.calendar_view_week_rounded, color: brandColor, onTap: () => onOpenModule(5)),
        ModuleTile(title: 'Reports', subtitle: 'School reports dashboard', icon: Icons.bar_chart_rounded, color: brandColor, onTap: () => onOpenModule(6)),
      ],
    );
  }
}
