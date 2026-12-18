import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('defaults to system theme and no recent modules', () async {
    final prefs = await SharedPreferences.getInstance();
    final notifier = AppSettingsNotifier(prefs: prefs, prefix: 'test');
    addTearDown(notifier.dispose);

    expect(notifier.state.themeMode, ThemeMode.system);
    expect(notifier.state.recentModules, isEmpty);
    expect(notifier.state.onboardingSeen, isFalse);
  });

  test('saves that onboarding was completed', () async {
    final prefs = await SharedPreferences.getInstance();
    final notifier = AppSettingsNotifier(prefs: prefs, prefix: 'test');
    addTearDown(notifier.dispose);

    await notifier.completeOnboarding();
    expect(notifier.state.onboardingSeen, isTrue);

    final restored = AppSettingsNotifier(prefs: prefs, prefix: 'test');
    addTearDown(restored.dispose);
    expect(restored.state.onboardingSeen, isTrue);
  });

  test('saves and restores the theme mode', () async {
    final prefs = await SharedPreferences.getInstance();
    final notifier = AppSettingsNotifier(prefs: prefs, prefix: 'test');
    addTearDown(notifier.dispose);

    await notifier.setThemeMode(ThemeMode.dark);
    expect(notifier.state.themeMode, ThemeMode.dark);

    final restored = AppSettingsNotifier(prefs: prefs, prefix: 'test');
    addTearDown(restored.dispose);
    expect(restored.state.themeMode, ThemeMode.dark);
  });

  test('keeps recent modules unique, newest first, max 5', () async {
    final prefs = await SharedPreferences.getInstance();
    final notifier = AppSettingsNotifier(prefs: prefs, prefix: 'test');
    addTearDown(notifier.dispose);

    for (final title in ['Students', 'Teachers', 'Fees', 'Classes', 'Payroll', 'Budgets']) {
      await notifier.addRecentModule(title);
    }
    expect(notifier.state.recentModules, ['Budgets', 'Payroll', 'Classes', 'Fees', 'Teachers']);

    await notifier.addRecentModule('Classes');
    expect(notifier.state.recentModules.first, 'Classes');
    expect(notifier.state.recentModules.length, 5);
  });
}
