import 'package:flutter/material.dart';
import '../../data/organization_profile_repository.dart';

class OrgThemeTab extends StatelessWidget {
  final TextEditingController primaryColorCtrl;
  final TextEditingController secondaryColorCtrl;
  final TextEditingController accentColorCtrl;
  final TextEditingController themeCtrl;
  final TextEditingController fontFamilyCtrl;
  final TextEditingController fontSizeCtrl;
  final VoidCallback onChanged;

  const OrgThemeTab({
    super.key,
    required this.primaryColorCtrl,
    required this.secondaryColorCtrl,
    required this.accentColorCtrl,
    required this.themeCtrl,
    required this.fontFamilyCtrl,
    required this.fontSizeCtrl,
    required this.onChanged,
  });

  static const List<String> _fontFamilies = [
    'Inter',
    'Outfit',
    'Roboto',
    'Plus Jakarta Sans',
    'Poppins',
    'Open Sans',
  ];

  static const List<String> _themeOptions = ['light', 'dark', 'system'];

  void _applyPreset(CorporatePalettePreset preset) {
    primaryColorCtrl.text = preset.primary;
    secondaryColorCtrl.text = preset.secondary;
    accentColorCtrl.text = preset.accent;
    fontFamilyCtrl.text = preset.fontFamily;
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = parseHexColor(primaryColorCtrl.text, fallback: const Color(0xFF1e40af));
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Corporate Palette Presets',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Tap any preset to apply primary, secondary, accent colors and font immediately.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: kCorporatePalettePresets.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.15,
          ),
          itemBuilder: (context, index) {
            final preset = kCorporatePalettePresets[index];
            final isSelected =
                primaryColorCtrl.text.trim().toLowerCase() == preset.primary.toLowerCase();
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _applyPreset(preset),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? primaryColor : colorScheme.outlineVariant,
                    width: isSelected ? 2 : 1,
                  ),
                  color: isSelected
                      ? primaryColor.withValues(alpha: 0.08)
                      : colorScheme.surface,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        _ColorDot(color: parseHexColor(preset.primary)),
                        const SizedBox(width: 4),
                        _ColorDot(color: parseHexColor(preset.secondary)),
                        const SizedBox(width: 4),
                        _ColorDot(color: parseHexColor(preset.accent)),
                        const Spacer(),
                        if (isSelected)
                          Icon(Icons.check_circle_rounded, size: 16, color: primaryColor),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      preset.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Custom Colors & Typography',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        _ColorInputField(
          label: 'Primary Color Hex',
          controller: primaryColorCtrl,
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
        _ColorInputField(
          label: 'Secondary Color Hex',
          controller: secondaryColorCtrl,
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
        _ColorInputField(
          label: 'Accent Color Hex',
          controller: accentColorCtrl,
          onChanged: onChanged,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _themeOptions.contains(themeCtrl.text.trim().toLowerCase())
              ? themeCtrl.text.trim().toLowerCase()
              : 'light',
          decoration: const InputDecoration(
            labelText: 'Default App Theme',
            border: OutlineInputBorder(),
          ),
          items: _themeOptions
              .map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase())))
              .toList(),
          onChanged: (v) {
            if (v != null) {
              themeCtrl.text = v;
              onChanged();
            }
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _fontFamilies.contains(fontFamilyCtrl.text.trim())
              ? fontFamilyCtrl.text.trim()
              : 'Inter',
          decoration: const InputDecoration(
            labelText: 'Font Family',
            border: OutlineInputBorder(),
          ),
          items: _fontFamilies
              .map((f) => DropdownMenuItem(value: f, child: Text(f)))
              .toList(),
          onChanged: (v) {
            if (v != null) {
              fontFamilyCtrl.text = v;
              onChanged();
            }
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: fontSizeCtrl,
          decoration: const InputDecoration(
            labelText: 'Base Font Size (e.g. 14px)',
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => onChanged(),
        ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  final Color color;
  const _ColorDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black12),
      ),
    );
  }
}

class _ColorInputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  const _ColorInputField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final preview = parseHexColor(controller.text, fallback: Colors.grey);
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: '#1e40af',
        border: const OutlineInputBorder(),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(10),
          child: CircleAvatar(radius: 10, backgroundColor: preview),
        ),
      ),
      onChanged: (_) => onChanged(),
    );
  }
}
