import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/contribution_streak.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';

/// Os meses até dezembro de 2026, o corrente: "a" aporte, "-" sem aporte e "?"
/// sem informação.
List<MonthBalance> _months(String row) {
  final first = 2026 * 12 + 12 - row.length;
  return [
    for (final (i, mark) in row.split('').indexed)
      (
        month: ClosingMonths.key(first + i),
        label: '',
        date: null,
        wealth: 1,
        invested: 1,
        contribution: switch (mark) {
          'a' => 500,
          '-' => 0,
          _ => null,
        },
      ),
  ];
}

ContributionStreak _read(String row) =>
    ContributionStreak.of(_months(row), journeyNow);

/// As situações, na ordem: "a" aporte, "f" folga, "s" sem aporte.
String _status(ContributionStreak streak) => [
  for (final status in streak.months.values)
    switch (status) {
      ContributionStatus.contribution => 'a',
      ContributionStatus.grace => 'f',
      ContributionStatus.missed => 's',
    },
].join();

void main() {
  test('uma folga em doze meses não quebra e conta na sequência', () {
    final streak = _read('aaaaa-aaaaaa');
    expect(streak.length, 12);
    expect(streak.contributed, 11);
    expect(_status(streak), 'aaaaafaaaaaa');
    expect(streak.current!.grace, 2026 * 12 + 5);
  });

  test(
    'duas folgas em doze meses quebram; a janela são os onze anteriores',
    () {
      // Dez meses com aporte entre elas: a primeira está no 11º mês anterior.
      final broken = _read('a-${'a' * 10}-a');
      expect(broken.length, 1);
      expect(broken.longest, 12);
      expect(_status(broken), 'af${'a' * 10}sa');
      // Onze: já saiu da janela.
      final kept = _read('a-${'a' * 11}-a');
      expect(kept.length, 15);
      expect(_status(kept), 'af${'a' * 11}fa');
    },
  );

  test('dois meses seguidos sem aporte quebram, e nenhum é folga', () {
    final streak = _read('aaa--aa');
    expect(_status(streak), 'aaassaa');
    expect(streak.length, 2);
    expect(streak.longest, 3);
    // A folga desfeita não gasta a do período.
    expect(_read('aaa--aa-a').length, 4);
  });

  test('o mês corrente sem aporte não conta nem quebra; com aporte, conta', () {
    final waiting = _read('aaaaaaaa-');
    expect(waiting.length, 8);
    expect(_status(waiting), 'aaaaaaaa');
    expect(_read('aaaaaaaaa').length, 9);
  });

  test('uma lacuna de um mês é atravessada; de dois, não', () {
    final one = _read('aaa?aaa');
    expect(one.length, 6);
    expect(_status(one), 'aaaaaa');
    final two = _read('aaa??aaa');
    expect((two.length, two.longest), (3, 3));
    // Um mês que falta na lista vale como lacuna.
    expect(
      ContributionStreak.of(_months('aaaaaaa')..removeAt(3), journeyNow).length,
      6,
    );
  });

  test('retirada no mês não é aporte', () {
    final points = [..._months('aaa')];
    final last = points[1];
    points[1] = (
      month: last.month,
      label: '',
      date: null,
      wealth: 1,
      invested: 1,
      contribution: -300,
    );
    expect(_status(ContributionStreak.of(points, journeyNow)), 'afa');
  });

  test('uma folga no fim espera o próximo aporte para contar', () {
    final streak = _read('aaaa--');
    expect(streak.length, 4);
    expect(streak.active, isTrue);
    expect(_status(streak), 'aaaaf');
  });

  test('a sequência encerrada continua no recorde', () {
    final streak = _read('aaaaaaaaa---');
    expect(streak.length, 0);
    expect(streak.current, isNull);
    expect(streak.ended!.length, 9);
    expect(streak.longest, 9);
    expect(_read('').runs, isEmpty);
  });

  group('marcos', () {
    List<JourneyPin> pins(String row) => [
      for (final pin in JourneyEngine.pins(
        journeyInput(balances: _months(row)),
      ))
        if (pin.kind == JourneyKind.contributionStreak) pin,
    ];

    test('aos 6, 12 e 24, e depois a cada 12', () {
      expect([for (final pin in pins('a' * 5)) pin.count], isEmpty);
      expect(
        [for (final pin in pins('a' * 85)) pin.count],
        [6, 12, 24, 36, 48, 60, 72, 84],
      );
    });

    test('data do fim do mês que completou e id estável', () {
      final pin = pins('${'a' * 7}-').single;
      expect(pin.id, 'streak/2026-05/6');
      expect(pin.date, DateTime.utc(2026, 10, 31));
      expect(pin.kind.group, JourneyGroup.habits);
      // O mês corrente ainda não acabou.
      expect(pins('a' * 6).single.date.isAfter(journeyNow), isFalse);
    });

    test('a folga só completa a conta com o aporte seguinte', () {
      // O sexto mês é a folga de novembro; dezembro completa.
      final pin = pins('aaaaa-a').single;
      expect(pin.date.month, 12);
    });
  });
}
