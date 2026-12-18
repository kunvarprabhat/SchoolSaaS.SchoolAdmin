import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/organization_profile_repository.dart';
import 'widgets/org_asset_upload_card.dart';
import 'widgets/org_preview_audit_tabs.dart';
import 'widgets/org_theme_tab.dart';

class OrganizationSettingsScreen extends ConsumerStatefulWidget {
  final Color brandColor;

  const OrganizationSettingsScreen({super.key, required this.brandColor});

  @override
  ConsumerState<OrganizationSettingsScreen> createState() =>
      _OrganizationSettingsScreenState();
}

class _OrganizationSettingsScreenState
    extends ConsumerState<OrganizationSettingsScreen>
    with SingleTickerProviderStateMixin {
  static const List<({String id, String label, IconData icon})> _tabs = [
    (id: 'general', label: 'General Identity', icon: Icons.badge_outlined),
    (id: 'contact', label: 'Contact & Leadership', icon: Icons.contact_mail_outlined),
    (id: 'social', label: 'Web & Social', icon: Icons.public_rounded),
    (id: 'branding', label: 'Theme Colors', icon: Icons.palette_outlined),
    (id: 'logos', label: 'Logo Management', icon: Icons.image_outlined),
    (id: 'signatures', label: 'Signatures & Seals', icon: Icons.draw_outlined),
    (id: 'report', label: 'Reports Settings', icon: Icons.picture_as_pdf_outlined),
    (id: 'preview', label: 'Live Preview', icon: Icons.desktop_windows_outlined),
    (id: 'history', label: 'Audit & Backup', icon: Icons.history_rounded),
  ];

  static const List<String> _textFieldKeys = [
    // General Identity
    'organizationName', 'shortName', 'displayName', 'schoolName', 'collegeName',
    'universityName', 'campusName', 'affiliationNumber', 'recognitionNumber',
    'schoolCode', 'collegeCode', 'universityCode', 'board', 'university',
    'registrationNumber', 'gstNumber', 'panNumber', 'tanNumber', 'udiseNumber',
    'aisheCode',
    // Contact & Address
    'addressLine1', 'addressLine2', 'landmark', 'city', 'district', 'state',
    'country', 'pincode', 'phone', 'mobile', 'whatsApp', 'email', 'website',
    'helpdeskEmail', 'supportPhone',
    // Leadership
    'principalName', 'directorName', 'chairmanName', 'secretaryName',
    'registrarName', 'vicePrincipalName', 'accountantName',
    // Social Media
    'facebookUrl', 'instagramUrl', 'linkedInUrl', 'twitterUrl', 'youTubeUrl',
    'telegram',
    // Logos & Assets
    'headerLogo', 'footerLogo', 'logoLight', 'logoDark', 'loginLogo', 'favicon',
    'emailLogo', 'pdfLogo', 'splashScreenLogo', 'mobileAppIcon',
    'reportWatermark', 'reportBackground',
    // Signatures & Seals
    'principalSignature', 'directorSignature', 'officialSeal', 'roundSeal',
    'rectangleSeal',
    // Theme & Typography
    'primaryColor', 'secondaryColor', 'accentColor', 'theme', 'fontFamily',
    'fontSize',
    // Reports & Legal
    'reportFooterText', 'copyrightText', 'disclaimer', 'termsAndConditions',
  ];

  late final TabController _tabController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {
    for (final k in _textFieldKeys) k: TextEditingController(),
  };

  Map<String, dynamic> _originalData = {};
  bool _status = true;
  bool _loading = true;
  bool _saving = false;
  bool _isDirty = false;
  bool _loadingAudits = false;
  List<Map<String, dynamic>> _auditHistory = const [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && _tabs[_tabController.index].id == 'history') {
        _loadAuditHistory();
      }
    });
    _loadProfile();
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final ctrl in _controllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctrl(String key) => _controllers[key]!;

  void _markDirty() {
    if (!_isDirty) {
      setState(() => _isDirty = true);
    } else {
      setState(() {});
    }
  }

  void _applyDataToControllers(Map<String, dynamic> data) {
    _originalData = Map<String, dynamic>.from(data);
    for (final key in _textFieldKeys) {
      final val = data[key];
      _controllers[key]!.text = val == null ? '' : val.toString();
    }
    if (_ctrl('primaryColor').text.isEmpty) _ctrl('primaryColor').text = '#1e40af';
    if (_ctrl('secondaryColor').text.isEmpty) _ctrl('secondaryColor').text = '#0d9488';
    if (_ctrl('accentColor').text.isEmpty) _ctrl('accentColor').text = '#f59e0b';
    if (_ctrl('theme').text.isEmpty) _ctrl('theme').text = 'light';
    if (_ctrl('fontFamily').text.isEmpty) _ctrl('fontFamily').text = 'Inter';
    if (_ctrl('fontSize').text.isEmpty) _ctrl('fontSize').text = '14px';

    final rawStatus = data['status'] ?? data['Status'];
    _status = rawStatus is bool ? rawStatus : true;
    _isDirty = false;
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final repo = ref.read(organizationProfileRepositoryProvider);
      final data = await repo.getProfile();
      if (!mounted) return;
      _applyDataToControllers(data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load organization profile: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState != null && !_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill required fields (Organization Name / valid Email).')),
      );
      return;
    }
    if (_ctrl('organizationName').text.trim().isEmpty) {
      _tabController.animateTo(0);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Organization Name is required.')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(organizationProfileRepositoryProvider);
      final payload = <String, dynamic>{
        ..._originalData,
        for (final key in _textFieldKeys) key: _ctrl(key).text.trim(),
        'status': _status,
      };
      final updated = await repo.updateProfile(payload);
      if (!mounted) return;
      _applyDataToControllers(updated.isNotEmpty ? updated : payload);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Organization branding & settings saved successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _triggerReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Branding to Defaults?'),
        content: const Text(
          'Are you sure you want to reset all colors, typography, and branding assets to system defaults?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _loading = true);
    try {
      final repo = ref.read(organizationProfileRepositoryProvider);
      final data = await repo.resetBranding();
      if (!mounted) return;
      _applyDataToControllers(data);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Branding reset to system defaults')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reset failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadAuditHistory() async {
    setState(() => _loadingAudits = true);
    try {
      final repo = ref.read(organizationProfileRepositoryProvider);
      final logs = await repo.getAuditHistory();
      if (!mounted) return;
      setState(() => _auditHistory = logs);
    } catch (_) {
      // Keep empty list on audit log error
    } finally {
      if (mounted) setState(() => _loadingAudits = false);
    }
  }

  Color get _activeBrandColor =>
      parseHexColor(_ctrl('primaryColor').text, fallback: widget.brandColor);

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(organizationProfileRepositoryProvider);
    final activeColor = _activeBrandColor;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Organization Settings'),
        backgroundColor: activeColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loading || _saving ? null : _triggerReset,
            icon: const Icon(Icons.restart_alt_rounded),
            tooltip: 'Reset Defaults',
          ),
          TextButton.icon(
            onPressed: _loading || _saving ? null : _saveProfile,
            icon: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.save_rounded, color: Colors.white),
            label: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: [
            for (final t in _tabs)
              Tab(
                icon: Icon(t.icon, size: 18),
                text: t.label,
              ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildGeneralTab(activeColor),
                  _buildContactLeadershipTab(),
                  _buildSocialTab(),
                  OrgThemeTab(
                    primaryColorCtrl: _ctrl('primaryColor'),
                    secondaryColorCtrl: _ctrl('secondaryColor'),
                    accentColorCtrl: _ctrl('accentColor'),
                    themeCtrl: _ctrl('theme'),
                    fontFamilyCtrl: _ctrl('fontFamily'),
                    fontSizeCtrl: _ctrl('fontSize'),
                    onChanged: _markDirty,
                  ),
                  _buildLogosTab(repo, activeColor),
                  _buildSignaturesTab(repo, activeColor),
                  _buildReportsTab(repo, activeColor),
                  OrgLayoutPreviewTab(
                    repository: repo,
                    organizationName: _ctrl('organizationName').text,
                    shortName: _ctrl('shortName').text,
                    primaryHex: _ctrl('primaryColor').text,
                    secondaryHex: _ctrl('secondaryColor').text,
                    accentHex: _ctrl('accentColor').text,
                    headerLogoPath: _ctrl('headerLogo').text,
                    principalSigPath: _ctrl('principalSignature').text,
                    officialSealPath: _ctrl('officialSeal').text,
                    reportFooterText: _ctrl('reportFooterText').text,
                    copyrightText: _ctrl('copyrightText').text,
                  ),
                  OrgAuditBackupTab(
                    brandColor: activeColor,
                    loadingAudits: _loadingAudits,
                    auditHistory: _auditHistory,
                    onRefreshAudits: _loadAuditHistory,
                    onExport: () => repo.exportBranding(),
                    onImport: (jsonStr) async {
                      final messenger = ScaffoldMessenger.of(context);
                      final imported = await repo.importBranding(jsonStr);
                      if (!mounted) return;
                      _applyDataToControllers(imported);
                      setState(() {});
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Configuration imported successfully')),
                      );
                    },
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _isDirty && !_loading
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: _saving ? null : _saveProfile,
                  style: FilledButton.styleFrom(
                    backgroundColor: activeColor,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.save_rounded),
                  label: Text(_saving ? 'Saving Configurations...' : 'Save Configurations'),
                ),
              ),
            )
          : null,
    );
  }

  Widget _field(
    String key,
    String label, {
    bool required = false,
    bool isEmail = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _ctrl(key),
        maxLines: maxLines,
        keyboardType: keyboardType ?? (isEmail ? TextInputType.emailAddress : null),
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          final v = value?.trim() ?? '';
          if (required && v.isEmpty) return '$label is required';
          if (isEmail && v.isNotEmpty && !v.contains('@')) return 'Enter a valid email';
          return null;
        },
        onChanged: (_) => _markDirty(),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildGeneralTab(Color activeColor) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('Institution Identity'),
        _field('organizationName', 'Organization Name', required: true),
        _field('shortName', 'Short Name'),
        _field('displayName', 'Display Name'),
        _field('schoolName', 'School Name'),
        _field('collegeName', 'College Name'),
        _field('universityName', 'University Name'),
        _field('campusName', 'Campus Name'),
        SwitchListTile(
          value: _status,
          activeColor: activeColor,
          title: const Text('Profile Active Status'),
          subtitle: const Text('Enable or disable organization branding'),
          onChanged: (v) {
            setState(() {
              _status = v;
              _isDirty = true;
            });
          },
        ),
        const Divider(height: 24),
        _sectionTitle('Affiliations & Codes'),
        _field('affiliationNumber', 'Affiliation Number'),
        _field('recognitionNumber', 'Recognition Number'),
        _field('schoolCode', 'School Code'),
        _field('collegeCode', 'College Code'),
        _field('universityCode', 'University Code'),
        _field('board', 'Board (CBSE / ICSE / State)'),
        _field('university', 'University'),
        const Divider(height: 24),
        _sectionTitle('Tax & Government Registrations'),
        _field('registrationNumber', 'Registration Number'),
        _field('gstNumber', 'GST Number'),
        _field('panNumber', 'PAN Number'),
        _field('tanNumber', 'TAN Number'),
        _field('udiseNumber', 'UDISE Number'),
        _field('aisheCode', 'AISHE Code'),
      ],
    );
  }

  Widget _buildContactLeadershipTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('Address Details'),
        _field('addressLine1', 'Address Line 1'),
        _field('addressLine2', 'Address Line 2'),
        _field('landmark', 'Landmark'),
        _field('city', 'City'),
        _field('district', 'District'),
        _field('state', 'State'),
        _field('country', 'Country'),
        _field('pincode', 'Pincode', keyboardType: TextInputType.number),
        const Divider(height: 24),
        _sectionTitle('Communication Channels'),
        _field('phone', 'Phone', keyboardType: TextInputType.phone),
        _field('mobile', 'Mobile', keyboardType: TextInputType.phone),
        _field('whatsApp', 'WhatsApp Number', keyboardType: TextInputType.phone),
        _field('email', 'Official Email', isEmail: true),
        _field('website', 'Website URL', keyboardType: TextInputType.url),
        _field('helpdeskEmail', 'Helpdesk Email', isEmail: true),
        _field('supportPhone', 'Support Phone', keyboardType: TextInputType.phone),
        const Divider(height: 24),
        _sectionTitle('Leadership & Key Officials'),
        _field('principalName', 'Principal Name'),
        _field('vicePrincipalName', 'Vice Principal Name'),
        _field('directorName', 'Director Name'),
        _field('chairmanName', 'Chairman Name'),
        _field('secretaryName', 'Secretary Name'),
        _field('registrarName', 'Registrar Name'),
        _field('accountantName', 'Accountant Name'),
      ],
    );
  }

  Widget _buildSocialTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('Web & Social Media Links'),
        _field('facebookUrl', 'Facebook URL', keyboardType: TextInputType.url),
        _field('instagramUrl', 'Instagram URL', keyboardType: TextInputType.url),
        _field('linkedInUrl', 'LinkedIn URL', keyboardType: TextInputType.url),
        _field('twitterUrl', 'Twitter / X URL', keyboardType: TextInputType.url),
        _field('youTubeUrl', 'YouTube URL', keyboardType: TextInputType.url),
        _field('telegram', 'Telegram Handle / URL', keyboardType: TextInputType.url),
      ],
    );
  }

  Widget _buildLogosTab(OrganizationProfileRepository repo, Color activeColor) {
    const slots = [
      (key: 'headerLogo', title: 'Header Logo', subtitle: 'Main navbar & app bar logo'),
      (key: 'footerLogo', title: 'Footer Logo', subtitle: 'Footer & bottom branding logo'),
      (key: 'logoLight', title: 'Light Mode Logo', subtitle: 'Used on light backgrounds'),
      (key: 'logoDark', title: 'Dark Mode Logo', subtitle: 'Used on dark backgrounds'),
      (key: 'loginLogo', title: 'Login Screen Logo', subtitle: 'Displayed on sign-in pages'),
      (key: 'favicon', title: 'Favicon', subtitle: 'Browser tab icon (.ico / .png)'),
      (key: 'emailLogo', title: 'Email Header Logo', subtitle: 'Transactional email templates'),
      (key: 'pdfLogo', title: 'PDF / Receipt Logo', subtitle: 'Fee receipts & mark sheets'),
      (key: 'splashScreenLogo', title: 'Splash Screen Logo', subtitle: 'Mobile app launch splash'),
      (key: 'mobileAppIcon', title: 'Mobile App Icon', subtitle: 'Square app icon branding'),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final slot in slots)
          OrgAssetUploadCard(
            title: slot.title,
            subtitle: slot.subtitle,
            fieldKey: slot.key,
            controller: _ctrl(slot.key),
            repository: repo,
            brandColor: activeColor,
            onChanged: _markDirty,
          ),
      ],
    );
  }

  Widget _buildSignaturesTab(OrganizationProfileRepository repo, Color activeColor) {
    const slots = [
      (
        key: 'principalSignature',
        title: 'Principal Signature',
        subtitle: 'Printed on certificates, ID cards & report cards',
      ),
      (
        key: 'directorSignature',
        title: 'Director Signature',
        subtitle: 'Printed on official letters & approvals',
      ),
      (
        key: 'officialSeal',
        title: 'Official School Seal',
        subtitle: 'Primary institutional stamp',
      ),
      (
        key: 'roundSeal',
        title: 'Round Seal',
        subtitle: 'Circular stamp for mark sheets & TCs',
      ),
      (
        key: 'rectangleSeal',
        title: 'Rectangle Seal',
        subtitle: 'Rectangular stamp for office use',
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final slot in slots)
          OrgAssetUploadCard(
            title: slot.title,
            subtitle: slot.subtitle,
            fieldKey: slot.key,
            controller: _ctrl(slot.key),
            repository: repo,
            brandColor: activeColor,
            allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'svg'],
            onChanged: _markDirty,
          ),
      ],
    );
  }

  Widget _buildReportsTab(OrganizationProfileRepository repo, Color activeColor) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _sectionTitle('Report Assets'),
        OrgAssetUploadCard(
          title: 'Report Watermark',
          subtitle: 'Background watermark for PDFs & receipts',
          fieldKey: 'reportWatermark',
          controller: _ctrl('reportWatermark'),
          repository: repo,
          brandColor: activeColor,
          allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'svg', 'pdf'],
          onChanged: _markDirty,
        ),
        OrgAssetUploadCard(
          title: 'Report Background',
          subtitle: 'Full-page background template for certificates',
          fieldKey: 'reportBackground',
          controller: _ctrl('reportBackground'),
          repository: repo,
          brandColor: activeColor,
          allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp', 'svg', 'pdf'],
          onChanged: _markDirty,
        ),
        const SizedBox(height: 8),
        _sectionTitle('Footer & Legal Text'),
        _field('reportFooterText', 'Report Footer Text', maxLines: 2),
        _field('copyrightText', 'Copyright Text'),
        _field('disclaimer', 'Disclaimer', maxLines: 3),
        _field('termsAndConditions', 'Terms & Conditions', maxLines: 4),
      ],
    );
  }
}
