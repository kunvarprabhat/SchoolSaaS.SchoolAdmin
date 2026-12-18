import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_saas_school_admin/features/organization_settings/data/organization_profile_repository.dart';

void main() {
  group('OrganizationProfile helpers & presets', () {
    test('parseHexColor parses 6-digit and 8-digit hex strings', () {
      expect(parseHexColor('#1e40af'), const Color(0xFF1E40AF));
      expect(parseHexColor('059669'), const Color(0xFF059669));
      expect(parseHexColor('invalid', fallback: Colors.red), Colors.red);
      expect(parseHexColor(null, fallback: Colors.teal), Colors.teal);
    });

    test('colorToHex formats color as #rrggbb', () {
      expect(colorToHex(const Color(0xFF6366F1)), '#6366f1');
    });

    test('kCorporatePalettePresets has all 8 presets', () {
      expect(kCorporatePalettePresets.length, 8);
      expect(kCorporatePalettePresets.first.id, 'indigo_saas');
      expect(kCorporatePalettePresets.last.id, 'purple_monarch');
    });

    test('resolveOrgFileUrl handles empty, relative and absolute paths', () {
      expect(resolveOrgFileUrl(null), '');
      expect(resolveOrgFileUrl(''), '');
      expect(resolveOrgFileUrl('https://cdn.example.com/logo.png'), 'https://cdn.example.com/logo.png');
      expect(resolveOrgFileUrl('data:image/png;base64,abc'), 'data:image/png;base64,abc');
      expect(
        resolveOrgFileUrl('/uploads/branding/logo.png'),
        endsWith('/uploads/branding/logo.png'),
      );
    });
  });
}
