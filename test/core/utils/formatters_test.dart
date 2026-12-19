import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppFormatters', () {
    test('formats BRL and USD values in pt_BR locale', () {
      expect(AppFormatters.brl(1234.56).replaceAll('\u00A0', ' '), 'R\$ 1.234,56');
      expect(AppFormatters.usd(98.5).replaceAll('\u00A0', ' '), 'US\$ 98,50');
    });

    test('formats percentages with explicit sign', () {
      expect(AppFormatters.percent(12.34), '+12,34%');
      expect(AppFormatters.percent(-4.5), '-4,50%');
      expect(AppFormatters.percent(0), '0,00%');
      expect(AppFormatters.percent(12.34, showPlusSign: false), '12,34%');
      expect(
        AppFormatters.percent(0.8, showPlusSign: false, decimals: 1),
        '0,8%',
      );
      expect(
        AppFormatters.percent(-0.4, decimals: 1),
        '-0,4%',
      );
    });

    test('sanitizeDocId enforces contract regex and max length 64', () {
      expect(AppFormatters.sanitizeDocId('PETR4.SA / 2026'), 'PETR4_SA___2026');
      expect(AppFormatters.sanitizeDocId('   '), 'doc');

      final longId = 'a' * 80;
      expect(AppFormatters.sanitizeDocId(longId).length, 64);
    });

    test('computeInitials extracts up to 2 uppercase initials', () {
      expect(AppFormatters.computeInitials('Bruno Silva'), 'BS');
      expect(AppFormatters.computeInitials('Maria'), 'MA');
      expect(AppFormatters.computeInitials('   '), 'US');
    });
  });
}
