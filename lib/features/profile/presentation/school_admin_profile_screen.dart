import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

class SchoolAdminProfileScreen extends ConsumerStatefulWidget {
  final Color brandColor;

  const SchoolAdminProfileScreen({super.key, required this.brandColor});

  @override
  ConsumerState<SchoolAdminProfileScreen> createState() =>
      _SchoolAdminProfileScreenState();
}

class _SchoolAdminProfileScreenState
    extends ConsumerState<SchoolAdminProfileScreen> {
  final _schoolFormKey = GlobalKey<FormState>();
  final _securityFormKey = GlobalKey<FormState>();

  final _schoolNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _gstCtrl = TextEditingController();
  final _boardCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();

  final _currentPwdCtrl = TextEditingController();
  final _newPwdCtrl = TextEditingController();
  final _confirmPwdCtrl = TextEditingController();

  bool _loading = true;
  bool _savingSchool = false;
  bool _savingSecurity = false;
  Map<String, dynamic> _profileData = {};

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _schoolNameCtrl.dispose();
    _phoneCtrl.dispose();
    _websiteCtrl.dispose();
    _addressCtrl.dispose();
    _gstCtrl.dispose();
    _boardCtrl.dispose();
    _codeCtrl.dispose();
    _currentPwdCtrl.dispose();
    _newPwdCtrl.dispose();
    _confirmPwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final api = ref.read(apiClientProvider);
      final resp = await api.get<dynamic>('/api/OrganizationProfile');
      final body = resp.data;
      final data = body is Map<String, dynamic>
          ? (body['data'] is Map<String, dynamic>
              ? body['data'] as Map<String, dynamic>
              : body)
          : <String, dynamic>{};

      if (!mounted) return;
      setState(() {
        _profileData = data;
        _schoolNameCtrl.text =
            (data['organizationName'] ?? data['schoolName'] ?? '').toString();
        _phoneCtrl.text = (data['phone'] ?? data['schoolPhone'] ?? '').toString();
        _websiteCtrl.text =
            (data['website'] ?? data['schoolWebsite'] ?? '').toString();
        _addressCtrl.text =
            (data['address'] ?? data['schoolAddress'] ?? '').toString();
        _gstCtrl.text = (data['gstNumber'] ?? '').toString();
        _boardCtrl.text = (data['affiliationBoard'] ?? '').toString();
        _codeCtrl.text = (data['schoolCode'] ?? '').toString();
      });
    } catch (_) {
      // Keep fallback session info when offline or unconfigured
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveSchoolIdentity() async {
    if (!(_schoolFormKey.currentState?.validate() ?? false)) return;
    setState(() => _savingSchool = true);
    try {
      final api = ref.read(apiClientProvider);
      final payload = <String, dynamic>{
        ..._profileData,
        'organizationName': _schoolNameCtrl.text.trim(),
        'schoolName': _schoolNameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'website': _websiteCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'gstNumber': _gstCtrl.text.trim(),
        'affiliationBoard': _boardCtrl.text.trim(),
        'schoolCode': _codeCtrl.text.trim(),
      };
      await api.put<dynamic>('/api/OrganizationProfile', data: payload);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('School profile updated successfully')),
      );
      _loadProfile();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingSchool = false);
    }
  }

  Future<void> _changePassword() async {
    if (!(_securityFormKey.currentState?.validate() ?? false)) return;
    if (_newPwdCtrl.text != _confirmPwdCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New password and confirmation do not match')),
      );
      return;
    }
    setState(() => _savingSecurity = true);
    try {
      final api = ref.read(apiClientProvider);
      await api.post<dynamic>(
        '/api/Account/ChangePassword',
        data: {
          'currentPassword': _currentPwdCtrl.text,
          'newPassword': _newPwdCtrl.text,
          'confirmPassword': _confirmPwdCtrl.text,
        },
      );
      if (!mounted) return;
      _currentPwdCtrl.clear();
      _newPwdCtrl.clear();
      _confirmPwdCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password changed successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password update failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingSecurity = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final themeMode = ref.watch(appSettingsProvider).themeMode;
    final color = widget.brandColor;
    final schoolName = _schoolNameCtrl.text.isNotEmpty
        ? _schoolNameCtrl.text
        : (session?.schoolName ?? 'Vidyasetu Campus');

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('SchoolAdmin Profile'),
          bottom: TabBar(
            isScrollable: true,
            labelColor: color,
            indicatorColor: color,
            tabs: const [
              Tab(icon: Icon(Icons.apartment_rounded), text: 'School Identity'),
              Tab(icon: Icon(Icons.person_rounded), text: 'Admin Info'),
              Tab(icon: Icon(Icons.lock_rounded), text: 'Security'),
              Tab(icon: Icon(Icons.palette_rounded), text: 'Branding & Theme'),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Text(
                      session?.initials ?? 'SA',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          schoolName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${session?.fullName ?? 'SchoolAdmin'} • ${session?.role ?? 'SchoolAdmin'}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (session?.email.isNotEmpty == true)
                          Text(
                            session!.email,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.82),
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: TabBarView(
                children: [
                  // 1. School Identity
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _schoolFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _schoolNameCtrl,
                            decoration: const InputDecoration(labelText: 'School / Institution Name *'),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(labelText: 'Helpline / Phone'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _websiteCtrl,
                            decoration: const InputDecoration(labelText: 'Official Website URL'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _addressCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(labelText: 'Campus Address'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _gstCtrl,
                            decoration: const InputDecoration(labelText: 'GST Registration Number'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _boardCtrl,
                            decoration: const InputDecoration(labelText: 'Affiliation Board (CBSE/ICSE/State)'),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _codeCtrl,
                            decoration: const InputDecoration(labelText: 'School Tenant Code'),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: _savingSchool ? null : _saveSchoolIdentity,
                            icon: const Icon(Icons.save_rounded),
                            label: Text(_savingSchool ? 'Saving...' : 'Save School Identity'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Admin Info
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      ListTile(
                        leading: Icon(Icons.badge_rounded, color: color),
                        title: const Text('Full Name'),
                        subtitle: Text(session?.fullName ?? 'SchoolAdmin'),
                      ),
                      ListTile(
                        leading: Icon(Icons.email_rounded, color: color),
                        title: const Text('Email Address'),
                        subtitle: Text(session?.email.isNotEmpty == true ? session!.email : 'schooladmin@gmail.com'),
                      ),
                      ListTile(
                        leading: Icon(Icons.verified_user_rounded, color: color),
                        title: const Text('Assigned Role'),
                        subtitle: Text(session?.role.isNotEmpty == true ? session!.role : 'SchoolAdmin'),
                      ),
                      ListTile(
                        leading: Icon(Icons.apartment_rounded, color: color),
                        title: const Text('Campus / School'),
                        subtitle: Text(schoolName),
                      ),
                    ],
                  ),

                  // 3. Security
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _securityFormKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _currentPwdCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(labelText: 'Current Password *'),
                            validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _newPwdCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(labelText: 'New Password *'),
                            validator: (v) => (v == null || v.length < 6) ? 'Min 6 characters' : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _confirmPwdCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(labelText: 'Confirm Password *'),
                            validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: _savingSecurity ? null : _changePassword,
                            icon: const Icon(Icons.lock_reset_rounded),
                            label: Text(_savingSecurity ? 'Updating...' : 'Update Password'),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 4. Branding & Theme
                  ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        'App Appearance',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      RadioListTile<ThemeMode>(
                        title: const Text('System Default'),
                        value: ThemeMode.system,
                        groupValue: themeMode,
                        onChanged: (m) => ref.read(appSettingsProvider.notifier).setThemeMode(m!),
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('Light Mode'),
                        value: ThemeMode.light,
                        groupValue: themeMode,
                        onChanged: (m) => ref.read(appSettingsProvider.notifier).setThemeMode(m!),
                      ),
                      RadioListTile<ThemeMode>(
                        title: const Text('Dark Mode'),
                        value: ThemeMode.dark,
                        groupValue: themeMode,
                        onChanged: (m) => ref.read(appSettingsProvider.notifier).setThemeMode(m!),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
