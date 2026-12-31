import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_session.dart';
import '../providers/app_settings_provider.dart';
import '../providers/core_providers.dart';
import 'motion_primitives.dart';

class RoleShellTab {
  final String label;
  final IconData icon;
  final Widget page;

  const RoleShellTab({
    required this.label,
    required this.icon,
    required this.page,
  });
}

/// Shared bottom-navigation shell with profile badge, appearance setting
/// and sign-out action.
class RoleShell extends ConsumerStatefulWidget {
  final String title;
  final Color brandColor;
  final List<RoleShellTab> tabs;
  final VoidCallback onLogout;
  final Widget? drawer;

  const RoleShell({
    super.key,
    required this.title,
    required this.brandColor,
    required this.tabs,
    required this.onLogout,
    this.drawer,
  });

  @override
  ConsumerState<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends ConsumerState<RoleShell> {
  int _index = 0;
  final StackRecedeController _recedeController = StackRecedeController();

  @override
  void dispose() {
    _recedeController.dispose();
    super.dispose();
  }

  void _showAccountSheet(BuildContext context, AuthSession session) {
    final brandColor = widget.brandColor;
    showStackRecedeModal<void>(
      context: context,
      controller: _recedeController,
      isScrollControlled: true,
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final themeMode = sheetRef.watch(appSettingsProvider).themeMode;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: brandColor.withValues(alpha: 0.14),
                        child: Text(
                          session.initials,
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: brandColor),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            if (session.email.isNotEmpty)
                              Text(
                                session.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _AccountRow(
                    icon: Icons.verified_user_rounded,
                    label: 'Role',
                    value: session.role.isEmpty ? '—' : session.role,
                  ),
                  if (session.schoolName != null && session.schoolName!.isNotEmpty)
                    _AccountRow(
                      icon: Icons.apartment_rounded,
                      label: 'School',
                      value: session.schoolName!,
                    ),
                  const SizedBox(height: 12),
                  Text(
                    'Appearance',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_rounded, size: 18),
                        label: Text('Auto'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_rounded, size: 18),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_rounded, size: 18),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (value) {
                      sheetRef.read(appSettingsProvider.notifier).setThemeMode(value.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Language / भाषा',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: 'en',
                        icon: Icon(Icons.language_rounded, size: 18),
                        label: Text('English'),
                      ),
                      ButtonSegment(
                        value: 'hi',
                        icon: Icon(Icons.translate_rounded, size: 18),
                        label: Text('हिन्दी'),
                      ),
                    ],
                    selected: {sheetRef.watch(appLocaleProvider).languageCode},
                    onSelectionChanged: (value) {
                      sheetRef.read(appLocaleProvider.notifier).setLocale(value.first);
                    },
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      await ref.read(authProvider.notifier).logout();
                      if (context.mounted) widget.onLogout();
                    },
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sign out'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final themeMode = ref.watch(appSettingsProvider).themeMode;

    return Scaffold(
      drawer: widget.drawer,
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/icons/app_logo.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title, overflow: TextOverflow.ellipsis),
                  if (session != null && session.schoolName != null && session.schoolName!.isNotEmpty)
                    Text(
                      session.schoolName!,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant, fontWeight: FontWeight.w500),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Appearance',
            icon: Icon(switch (themeMode) {
              ThemeMode.dark => Icons.dark_mode_rounded,
              ThemeMode.light => Icons.light_mode_rounded,
              ThemeMode.system => Icons.brightness_auto_rounded,
            }),
            onPressed: () {
              final next = switch (themeMode) {
                ThemeMode.system => ThemeMode.light,
                ThemeMode.light => ThemeMode.dark,
                ThemeMode.dark => ThemeMode.system,
              };
              ref.read(appSettingsProvider.notifier).setThemeMode(next);
            },
          ),
          if (session != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _showAccountSheet(context, session),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: widget.brandColor.withValues(alpha: 0.14),
                  child: Text(
                    session.initials,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: widget.brandColor,
                    ),
                  ),
                ),
              ),
            ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (mounted) widget.onLogout();
            },
          ),
        ],
      ),
      body: StackRecedeScope(
        controller: _recedeController,
        child: IndexedStack(
          index: _index.clamp(0, widget.tabs.length - 1),
          children: widget.tabs.map((t) => t.page).toList(),
        ),
      ),
      bottomNavigationBar: widget.tabs.length > 1
          ? NavigationBar(
              selectedIndex: _index.clamp(0, widget.tabs.length - 1),
              indicatorColor: widget.brandColor.withValues(alpha: 0.15),
              onDestinationSelected: (value) {
                HapticDetents.selection();
                setState(() => _index = value);
              },
              destinations: widget.tabs
                  .map(
                    (t) => NavigationDestination(
                      icon: Icon(t.icon),
                      label: t.label,
                    ),
                  )
                  .toList(),
            )
          : null,
    );
  }
}

class _AccountRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _AccountRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12.5),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}
