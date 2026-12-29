import 'package:comprei_no_topo_app/core/utils/brazil_business_days.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DateTime day(String date) => DateTime.parse(date);
  int between(String a, String b) => BrazilBusinessDays.between(day(a), day(b));

  test('Fim de semana e feriado nacional não contam como atraso', () {
    expect(between('2026-12-22', '2026-12-23'), 1);
    expect(between('2026-12-18', '2026-12-21'), 1);
    // Natal na sexta, depois do fim de semana.
    expect(between('2026-12-24', '2026-12-28'), 1);
    expect(between('2026-12-23', '2026-12-23'), 0);
    expect(between('2026-12-23', '2026-12-22'), 0);
  });

  test('Feriados móveis seguem a Páscoa e 20 de novembro vale desde 2024', () {
    for (final date in [
      '2026-02-16',
      '2026-02-17',
      '2026-04-03',
      '2026-06-04',
      '2025-04-18',
      '2024-11-20',
    ]) {
      expect(
        BrazilBusinessDays.isBusinessDay(day(date)),
        isFalse,
        reason: date,
      );
    }
    for (final date in ['2026-02-18', '2026-04-06', '2023-11-20']) {
      expect(BrazilBusinessDays.isBusinessDay(day(date)), isTrue, reason: date);
    }
  });
}
