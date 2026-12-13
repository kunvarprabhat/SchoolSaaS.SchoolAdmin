import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/core_providers.dart';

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

/// Shared bottom-navigation shell with profile badge and sign-out action.
class RoleShell extends ConsumerStatefulWidget {
  final String title;
  final Color brandColor;
  final List<RoleShellTab> tabs;
  final VoidCallback onLogout;

  const RoleShell({
    super.key,
    required this.title,
    required this.brandColor,
    required this.tabs,
    required this.onLogout,
  });

  @override
  ConsumerState<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends ConsumerState<RoleShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final activeTab = widget.tabs[_index.clamp(0, widget.tabs.length - 1)];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title),
            if (session != null && session.schoolName != null && session.schoolName!.isNotEmpty)
              Text(
                session.schoolName!,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
              ),
          ],
        ),
        actions: [
          if (session != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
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
      body: IndexedStack(
        index: _index.clamp(0, widget.tabs.length - 1),
        children: widget.tabs.map((t) => t.page).toList(),
      ),
      bottomNavigationBar: widget.tabs.length > 1
          ? NavigationBar(
              selectedIndex: _index.clamp(0, widget.tabs.length - 1),
              indicatorColor: widget.brandColor.withValues(alpha: 0.15),
              onDestinationSelected: (value) => setState(() => _index = value),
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
      floatingActionButton: activeTab.label == 'Home' ? null : null,
    );
  }
}
