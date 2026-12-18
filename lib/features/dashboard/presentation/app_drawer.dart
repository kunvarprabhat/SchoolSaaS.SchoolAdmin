import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import '../domain/school_admin_modules.dart';
import '../../organization_settings/presentation/organization_settings_screen.dart';
import '../../profile/presentation/school_admin_profile_screen.dart';

class AppDrawer extends ConsumerWidget {
  final Color brandColor;
  final void Function(SchoolAdminModule module) onOpenModule;
  final VoidCallback onLogout;

  const AppDrawer({
    super.key,
    required this.brandColor,
    required this.onOpenModule,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;
    final colorScheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              decoration: BoxDecoration(
                color: brandColor.withValues(alpha: 0.1),
                border: Border(
                  bottom: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: brandColor,
                    child: Text(
                      session?.initials ?? 'SA',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session?.fullName ?? 'Vidyasetu SchoolAdmin',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          session?.role.isNotEmpty == true ? session!.role : 'SchoolAdmin',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: brandColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (session?.schoolName != null && session!.schoolName!.isNotEmpty)
                          Text(
                            session.schoolName!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontSize: 11,
                                ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  ListTile(
                    leading: Icon(Icons.dashboard_rounded, color: brandColor),
                    title: const Text('Dashboard'),
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  ListTile(
                    leading: Icon(Icons.manage_accounts_rounded, color: brandColor),
                    title: const Text('SchoolAdmin Profile'),
                    subtitle: const Text('School identity, security & theme'),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SchoolAdminProfileScreen(brandColor: brandColor),
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.tune_rounded, color: brandColor),
                    title: const Text('Organization Settings'),
                    subtitle: const Text('Branding, logos, seals, theme & backup'),
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => OrganizationSettingsScreen(brandColor: brandColor),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 12),
                  for (final group in SchoolAdminModuleGroup.values)
                    _buildGroupTile(context, group),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.logout_rounded, color: colorScheme.error),
              title: Text(
                'Sign Out',
                style: TextStyle(color: colorScheme.error, fontWeight: FontWeight.w600),
              ),
              onTap: () async {
                Navigator.of(context).pop();
                await ref.read(authProvider.notifier).logout();
                onLogout();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupTile(BuildContext context, SchoolAdminModuleGroup group) {
    final modules = modulesInGroup(group);
    final groupIcon = modules.isNotEmpty ? modules.first.icon : Icons.folder_rounded;
    return ExpansionTile(
      leading: Icon(groupIcon, color: brandColor, size: 20),
      title: Text(
        group.label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      childrenPadding: const EdgeInsets.only(left: 12),
      children: [
        for (final module in modules)
          ListTile(
            dense: true,
            leading: Icon(module.icon, size: 18, color: brandColor),
            title: Text(module.title),
            subtitle: Text(
              module.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
            onTap: () {
              Navigator.of(context).pop();
              onOpenModule(module);
            },
          ),
      ],
    );
  }
}
