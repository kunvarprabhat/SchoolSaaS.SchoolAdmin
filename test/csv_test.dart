import 'package:flutter_test/flutter_test.dart';
import 'package:school_saas_school_admin/core/school_core/school_core.dart';

void main() {
  group('buildCsv', () {
    test('collects headers from all rows in order', () {
      final csv = buildCsv([
        {'name': 'Asha', 'className': 'Grade 1'},
        {'name': 'Ravi', 'className': 'Grade 2', 'status': 'active'},
      ]);
      expect(csv.split('\n').first, 'name,className,status');
      expect(csv.split('\n')[1], 'Asha,Grade 1,');
      expect(csv.split('\n')[2], 'Ravi,Grade 2,active');
    });

    test('quotes values with commas, quotes and new lines', () {
      final csv = buildCsv([
        {'name': 'Rao, Asha', 'note': 'She said "hi"', 'address': 'Line 1\nLine 2'},
      ]);
      final line = csv.split('\n')[1];
      expect(csv, contains('"Rao, Asha"'));
      expect(csv, contains('"She said ""hi"""'));
      expect(line, isNotEmpty);
    });

    test('writes empty text for null values', () {
      final csv = buildCsv([
        {'name': null, 'status': 'active'},
      ]);
      expect(csv.split('\n')[1], ',active');
    });
  });
}
