import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_digest_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime.utc(2026, 12, 28, 15);

  JourneyPin pin(
    JourneyKind kind, {
    int age = 1,
    String? ticker = 'WEGE3',
    double? pct = 6.2,
    int? count = 429,
  }) => JourneyPin(
    id: '${kind.name}/$age',
    kind: kind,
    date: DateTime.utc(2026, 12, 28 - age),
    since: DateTime.utc(2026),
    ticker: ticker,
    pct: pct,
    amountBrl: 98765.43,
    count: count,
    label: 'Aluguel da Rua X',
  );

  JourneyDigest? build(
    List<JourneyPin>? pins, {
    List<String> sent = const ['WEGE3'],
    int? crossing,
    int? overcome,
    int? streak,
    IncomeTrailReading? trail,
    bool playful = false,
  }) => buildJourneyDigest(
    pins == null
        ? null
        : Journey(pins: pins, years: const [], initialYear: 2026),
    today: today,
    sentTickers: sent,
    playful: playful,
    crossing: crossing,
    overcome: overcome,
    streakMonths: streak,
    trail: trail,
  );

  test('Travessia não pronta ou sem nada a contar: sem resumo', () {
    expect(build(null, crossing: 2, streak: 4), isNull);
    expect(build(const []), isNull);
    expect(build([pin(JourneyKind.start, age: 91)], playful: true), isNull);
    expect(build(const [], streak: 4)!.pins, isEmpty);
  });

  test('só os oito mais recentes, do mais novo ao mais antigo', () {
    final digest = build([
      for (var age = 20; age >= 1; age--)
        pin(JourneyKind.anniversary, age: age),
    ])!;
    expect(
      [for (final pin in digest.pins) pin.date.day],
      [27, 26, 25, 24, 23, 22, 21, 20],
    );
  });

  test('só os de 90 dias, sem data futura', () {
    final digest = build([
      pin(JourneyKind.anniversary, age: 91, count: 1),
      pin(JourneyKind.anniversary, age: 90, count: 2),
      pin(JourneyKind.anniversary, age: 0, count: 3),
      pin(JourneyKind.anniversary, age: -1, count: 4),
    ])!;
    expect([for (final pin in digest.pins) pin.count], [3, 2]);
  });

  test('cada tipo leva só os campos que a API usa', () {
    (String?, double?, int?) read(JourneyKind kind) {
      final sent = build([pin(kind)])!.pins.single;
      expect(sent.kind, kind.name);
      expect(sent.date, DateTime.utc(2026, 12, 27));
      return (sent.ticker, sent.pct, sent.count);
    }

    const nothing = (null, null, null), counted = (null, null, 429);
    const expected = {
      JourneyKind.start: nothing,
      JourneyKind.firstIncome: ('WEGE3', null, null),
      JourneyKind.wealthSummit: counted,
      JourneyKind.incomeRecord: nothing,
      JourneyKind.anniversary: counted,
      // 429 dias.
      JourneyKind.topOvercome: ('WEGE3', 6.2, 14),
      JourneyKind.heldThroughDrop: ('WEGE3', 6.2, null),
      JourneyKind.boughtTheDrop: ('WEGE3', 6.2, null),
      JourneyKind.incomeStep: nothing,
      JourneyKind.contributionStreak: counted,
      JourneyKind.closingStreak: counted,
      JourneyKind.balancedStreak: counted,
      JourneyKind.taxClear: counted,
      JourneyKind.magicNumber: ('WEGE3', null, null),
    };
    expect({for (final kind in JourneyKind.values) kind: read(kind)}, expected);
  });

  test('nunca leva reais, quantidade nem nome de degrau', () {
    final digest = build(
      [for (final kind in JourneyKind.values) pin(kind)],
      crossing: 1,
      overcome: 2,
      streak: 16,
      trail: const IncomeTrailReading(
        averageBrl: 1234.56,
        hasIncome: true,
        lastCovered: -1,
        climb: .85,
        steps: [
          IncomeStepReading(
            step: IncomeStep(
              id: 's1',
              label: 'Aluguel da Rua X',
              monthlyBrl: 1452.42,
            ),
            status: IncomeStepStatus.ongoing,
            percent: 85,
            coveredAt: null,
            height: 1,
          ),
        ],
      ),
    )!;
    expect(digest.nextStepPct, 85);
    expect((digest.crossing, digest.overcome, digest.streakMonths), (1, 2, 16));
    List<Object?> flat(Object? value) => switch (value) {
      final JourneyDigest digest => flat(digest.props),
      final JourneyDigestPin pin => flat(pin.props),
      final List<Object?> list => [for (final item in list) ...flat(item)],
      _ => [value],
    };
    final sent = flat(digest).join('|');
    for (final secret in ['98765', '1234', '1452', 'Aluguel', 'Rua']) {
      expect(sent, isNot(contains(secret)));
    }
  });

  test('ticker: só um que o pedido já leva, e só se for código', () {
    String? ticker(String? raw, List<String> sent) => build([
      pin(JourneyKind.magicNumber, ticker: raw),
    ], sent: sent)!.pins.single.ticker;
    expect(ticker('wege3.SA', ['WEGE3']), 'WEGE3');
    expect(ticker('WEGE3', ['wege3.sa']), 'WEGE3');
    expect(ticker('WEGE3', ['ITSA4']), isNull);
    expect(ticker('CDB DO JOÃO', ['CDB DO JOÃO']), isNull);
    expect(ticker(null, const ['']), isNull);
  });

  test('percentual inválido sai, e a travessia curta conta um mês', () {
    final sent = build([
      pin(JourneyKind.topOvercome, pct: double.infinity, count: 30),
    ])!.pins.single;
    expect((sent.pct, sent.count), (null, 1));
  });

  test('leva a preferência de tom', () {
    expect(build(const [], streak: 1, playful: true)!.playful, isTrue);
  });
}
