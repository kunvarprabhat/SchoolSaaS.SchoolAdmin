import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';
import '../../finance/presentation/finance_tools_screens.dart';
import '../../organization_settings/presentation/organization_settings_screen.dart';
import '../domain/school_admin_modules.dart';
import 'app_drawer.dart';
import 'dashboard_screen.dart';
import 'employee_picker_screen.dart';
import 'student_picker_screen.dart';

class AppHomeScreen extends ConsumerStatefulWidget {
  final Color brandColor;

  const AppHomeScreen({super.key, required this.brandColor});

  @override
  ConsumerState<AppHomeScreen> createState() => _AppHomeScreenState();
}

class _AppHomeScreenState extends ConsumerState<AppHomeScreen> {
  void _openModule(SchoolAdminModule module) {
    ref.read(appSettingsProvider.notifier).addRecentModule(module.title);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) {
          switch (module.title) {
            case 'Organization Settings':
              return OrganizationSettingsScreen(brandColor: widget.brandColor);
            case 'Campus Wallet':
              return CampusWalletScreen(brandColor: widget.brandColor);
            case 'Fee Recovery Desk':
              return FeeRecoveryDeskScreen(brandColor: widget.brandColor);
            case 'Payroll Automation':
              return PayrollAutomationScreen(brandColor: widget.brandColor);
            case 'Trial Balance & Ledger':
              return TrialBalanceLedgerScreen(brandColor: widget.brandColor);
            default:
              if (module.needsStudent) {
                return StudentPickerScreen(brandColor: widget.brandColor, module: module);
              }
              if (module.requiresEmployee) {
                return EmployeePickerScreen(brandColor: widget.brandColor, module: module);
              }
              return Scaffold(
                appBar: AppBar(title: Text(module.title)),
                body: ApiListView.fromConfig(module.toCrudConfig(), color: widget.brandColor),
              );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brandColor = widget.brandColor;
    return RoleShell(
      title: 'Vidyasetu SchoolAdmin',
      brandColor: brandColor,
      onLogout: () => context.go('/login'),
      drawer: AppDrawer(
        brandColor: brandColor,
        onOpenModule: _openModule,
        onLogout: () => context.go('/login'),
      ),
      tabs: [
        RoleShellTab(
          label: 'Home',
          icon: Icons.dashboard_rounded,
          page: AppDashboardScreen(brandColor: brandColor, onOpenModule: _openModule),
        ),
        RoleShellTab(
          label: 'Students',
          icon: Icons.groups_rounded,
          page: ApiListView.fromConfig(findModule('Students').toCrudConfig(), color: brandColor),
        ),
        RoleShellTab(
          label: 'Teachers',
          icon: Icons.badge_rounded,
          page: ApiListView.fromConfig(findModule('Teachers').toCrudConfig(), color: brandColor),
        ),
        RoleShellTab(
          label: 'Classes',
          icon: Icons.class_rounded,
          page: ApiListView.fromConfig(findModule('Classes').toCrudConfig(), color: brandColor),
        ),
        RoleShellTab(
          label: 'Finance',
          icon: Icons.payments_rounded,
          page: _GroupModulesPage(
            group: SchoolAdminModuleGroup.finance,
            brandColor: brandColor,
            onOpenModule: _openModule,
          ),
        ),
      ],
    );
  }
}

/// Lists all modules of one group as tiles.
class _GroupModulesPage extends StatelessWidget {
  final SchoolAdminModuleGroup group;
  final Color brandColor;
  final void Function(SchoolAdminModule module) onOpenModule;

  const _GroupModulesPage({
    required this.group,
    required this.brandColor,
    required this.onOpenModule,
  });

  @override
  Widget build(BuildContext context) {
    final modules = modulesInGroup(group);
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: modules.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${group.label} • ${modules.length} modules',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          );
        }
        final module = modules[index - 1];
        return ModuleTile(
          title: module.title,
          subtitle: module.subtitle,
          icon: module.icon,
          color: brandColor,
          onTap: () => onOpenModule(module),
        );
      },
    );
  }
}
