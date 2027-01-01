import 'package:comprei_no_topo_app/features/insights/domain/services/letter_week.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a virada do ano usa o ano da semana', () {
    for (final (day, week) in [
      (DateTime.utc(2026, 12, 27, 12), '2026-S52'),
      (DateTime.utc(2026, 12, 28, 12), '2026-S53'),
      (DateTime.utc(2027, 1, 1, 12), '2026-S53'),
      (DateTime.utc(2027, 1, 3, 12), '2026-S53'),
      (DateTime.utc(2027, 1, 4, 12), '2027-S01'),
      // 31/12/2029 é uma segunda-feira, já da primeira semana de 2030.
      (DateTime.utc(2029, 12, 31, 12), '2030-S01'),
      (DateTime.utc(2024, 2, 29, 12), '2024-S09'),
    ]) {
      expect(letterWeek(day), week, reason: '$day');
    }
  });

  test('a semana vira à meia-noite de Brasília, e não de UTC', () {
    expect(letterWeek(DateTime.utc(2027, 1, 4, 2, 59, 59)), '2026-S53');
    expect(letterWeek(DateTime.utc(2027, 1, 4, 3)), '2027-S01');
  });

  test('o fuso do aparelho não muda a semana', () {
    final instant = DateTime.utc(2027, 1, 4, 2, 59);
    expect(letterWeek(instant.toLocal()), letterWeek(instant));
  });
}
