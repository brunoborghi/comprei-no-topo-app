import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/repositories/tax_report_repository.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/magic_number_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/usecases/query_tax_report.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_assessment.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_memory.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/closing_streaks.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_recall.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_habits.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/prepare_month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../support/journey_fixture.dart';
import '../../../support/journey_income_fixture.dart';

class _Reports extends Mock implements TaxReportRepository {}

ClassAllocationEntry _class(AssetClass type, double actual, double target) =>
    ClassAllocationEntry(
      assetClass: type,
      balanceBrl: actual,
      actualPct: actual,
      targetPct: target,
      deviationPp: actual - target,
    );

MonthClosing closing(
  String month, {
  bool? balanced,
  ClosingTax? tax,
  List<String> magic = const [],
  DateTime? at,
}) => MonthClosing(
  month: month,
  closedAt:
      at ??
      DateTime.utc(
        ClosingMonths.index(month)! ~/ 12,
        ClosingMonths.index(month)! % 12 + 2,
        3,
        15,
      ),
  record: ClosingRecord(balanced: balanced, tax: tax, magic: magic),
);

List<MonthClosing> _run(
  String from,
  int length, {
  bool? Function(int i)? balanced,
  ClosingTax? Function(int i)? tax,
}) => [
  for (var i = 0; i < length; i++)
    closing(
      ClosingMonths.key(ClosingMonths.index(from)! + i),
      balanced: balanced?.call(i),
      tax: tax?.call(i),
    ),
];

void main() {
  final prepare = PrepareMonthClosing(const MagicNumberService());
  JourneyInput input({
    List<MonthClosing> closings = const [],
    DateTime? now,
    DateTime? since,
    bool complete = true,
  }) => journeyInput(
    transactions: [journeyTx('2026-02-10')],
    balances: journeyBalances(
      '2026-02',
      List.filled(10, 1000),
      contributions: {'2026-11': 500, '2026-10': 0},
    ),
    income: [
      journeyIncome('2026-11-10', 40),
      journeyIncome('2026-11-14', 60, ticker: 'KNCR11'),
      journeyIncome('2026-11-20', 9, status: 'A Receber'),
      journeyIncome('2026-10-10', 30),
    ],
    now: now,
    incomeEntriesSince: since,
    complete: complete,
  ).withClosings(closings);
  ClosingPortfolio portfolio({
    List<ClassAllocationEntry>? classes,
    bool hasTargets = true,
  }) => ClosingPortfolio(
    assets: [
      incomeAsset('MXRF11', quantity: 100),
      incomeAsset('KNCR11', quantity: 99),
    ],
    allocations:
        classes ??
        [_class(AssetClass.fiis, 63.2, 60), _class(AssetClass.etfs, 36.8, 40)],
    hasTargets: hasTargets,
  );

  group('PrepareMonthClosing', () {
    test('monta os passos de novembro', () {
      final draft = prepare(input(), portfolio(), '2026-11')!;
      expect(draft.incomeBrl, 100);
      // Do mais recente ao mais antigo, sem o que ainda vai cair.
      expect(
        [
          for (final it in draft.received!)
            (it.ticker, it.day.day, it.totalBrl),
        ],
        [('KNCR11', 14, 60), ('MXRF11', 10, 40)],
      );
      expect(draft.incomeYear, [...List.filled(10, null), 30, 100]);
      expect(
        [for (final it in draft.classes) it.assetClass],
        [AssetClass.fiis, AssetClass.etfs],
      );
      expect(draft.contributed, isTrue);
      expect((draft.balanced, draft.maxGapPp), (true, 3.2));
      expect(draft.magic, ['MXRF11']);
      expect(
        draft.record(ClosingTax.none),
        const ClosingRecord(
          balanced: true,
          maxGapPp: 3.2,
          tax: ClosingTax.none,
          magic: ['MXRF11'],
        ),
      );
    });

    test('mês sem aporte e mês sem informação', () {
      expect(prepare(input(), portfolio(), '2026-10')!.contributed, isFalse);
      final january = input(now: DateTime.utc(2026, 9, 4));
      expect(prepare(january, portfolio(), '2026-08')!.contributed, isNull);
    });

    test('cinco pontos ainda estão dentro da meta', () {
      for (final (gap, balanced) in [
        (5.0, true),
        (5.004, true),
        (5.1, false),
      ]) {
        final draft = prepare(
          input(),
          portfolio(classes: [_class(AssetClass.fiis, 60 + gap, 60)]),
          '2026-11',
        )!;
        expect(draft.balanced, balanced, reason: '$gap');
      }
    });

    test('sem metas por classe, ou sem os pesos, nada é guardado', () {
      final none = prepare(input(), portfolio(hasTargets: false), '2026-11')!;
      expect((none.balanced, none.maxGapPp), (null, null));
      expect(none.classes, isEmpty);
      final unknown = prepare(
        input(),
        const ClosingPortfolio(hasTargets: true),
        '2026-11',
      )!;
      expect((unknown.balanced, unknown.maxGapPp), (null, null));
    });

    test('só o mês anterior e o que veio antes dele', () {
      final opened = [
        for (final month in ['2026-09', '2026-10', '2026-11', '2026-12'])
          if (prepare(input(), portfolio(), month) != null) month,
      ];
      expect(opened, ['2026-10', '2026-11']);
      // No dia 1º, o mês que acabou abre, e o mais antigo sai.
      final january = input(now: DateTime.utc(2027));
      expect(prepare(january, portfolio(), '2026-12'), isNotNull);
      expect(prepare(january, portfolio(), '2026-10'), isNull);
    });

    test('mês fechado, antes da carteira ou com história cortada', () {
      expect(
        prepare(input(closings: [closing('2026-11')]), portfolio(), '2026-11'),
        isNull,
      );
      final march = input(now: DateTime.utc(2026, 3, 2));
      expect(prepare(march, portfolio(), '2026-02'), isNotNull);
      expect(prepare(march, portfolio(), '2026-01'), isNull);
      expect(prepare(input(complete: false), portfolio(), '2026-11'), isNull);
    });

    test('proventos sem leitura ou com a lista cortada', () {
      final cut = prepare(
        input(since: DateTime.utc(2026, 11, 5)),
        portfolio(),
        '2026-11',
      )!;
      expect((cut.incomeBrl, cut.received), (100, null));
      final unread = prepare(
        input(),
        const ClosingPortfolio(incomeKnown: false),
        '2026-11',
      )!;
      expect((unread.incomeBrl, unread.received), (null, null));
      expect(unread.incomeYear, isNull);
    });
  });

  group('imposto', () {
    TaxReport report(
      Map<String, dynamic> settlement, {
      DateTime? asOf,
      int month = 11,
    }) => TaxReport(
      year: 2026,
      exercise: 2027,
      version: '1',
      years: const [2026],
      revision: 1,
      asOf: asOf ?? DateTime.utc(2026, 12, 3),
      fields: {
        'assessment': {
          'periods': [
            {'month': month, 'settlement': settlement},
          ],
        },
      },
    );
    Future<ClosingTax?> read(Result<TaxReport> answer) {
      final reports = _Reports();
      when(() => reports.isCurrent).thenReturn(true);
      when(() => reports.read(2026)).thenAnswer((_) async => answer);
      return PrepareMonthClosing.readTax(QueryTaxReport(reports), '2026-11');
    }

    test('cada situação', () async {
      for (final (fields, tax) in <(Map<String, dynamic>, ClosingTax?)>[
        ({'principal': 90, 'outstanding': 0}, ClosingTax.paid),
        ({'principal': 90, 'outstanding': 90}, ClosingTax.due),
        ({'principal': 90, 'outstanding': -1}, null),
        ({'principal': 0, 'deferred': 4}, ClosingTax.below),
        ({'principal': 0}, ClosingTax.none),
        ({}, null),
      ]) {
        expect(await read(Success(report(fields))), tax, reason: '$fields');
      }
    });

    test('o fechamento diz o mesmo que Imposto de Renda', () async {
      for (final fields in <Map<String, dynamic>>[
        {'principal': 90, 'outstanding': 0, 'provisional': true},
        {'principal': 90, 'outstanding': 90, 'provisional': true},
        {'principal': 90, 'outstanding': -1},
        {'principal': 0, 'deferred': 4, 'provisional': true},
        {'principal': 0, 'provisional': true},
        {'provisional': true},
      ]) {
        for (final asOf in [null, DateTime.utc(2026, 11, 29)]) {
          expect(
            closingTaxLabel(await read(Success(report(fields, asOf: asOf)))),
            taxGuideStatus(fields).label,
            reason: '$fields',
          );
        }
      }
    });

    test('falha ou mês fora do relatório: a conferir', () async {
      for (final answer in <Result<TaxReport>>[
        Success(report({'principal': 0}, month: 10)),
        const Err(NetworkFailure()),
      ]) {
        expect(await read(answer), isNull);
      }
    });
  });

  group('marcos', () {
    List<JourneyPin> pins(List<MonthClosing> closings, [JourneyKind? kind]) => [
      for (final pin in JourneyEngine.pins(
        journeyInput().withClosings(closings),
      ))
        if (kind == null || pin.kind == kind) pin,
    ];
    List<int?> counts(List<MonthClosing> closings, JourneyKind kind) => [
      for (final pin in pins(closings, kind)) pin.count,
    ];

    test('sem fechamento, a saída não muda', () {
      expect(pins(const []), isEmpty);
    });

    test('meses fechados: 3, 6, 12, 24 e a cada 12', () {
      expect(counts(_run('2023-10', 37), JourneyKind.closingStreak), [
        3,
        6,
        12,
        24,
        36,
      ]);
      final three = pins(_run('2026-09', 3)).single;
      expect(three.id, 'closing/2026-09/3');
      expect(three.date, DateTime.utc(2026, 12, 3));
      expect(three.kind.group, JourneyGroup.habits);
      // Um mês pulado recomeça a conta.
      expect(pins([..._run('2026-06', 2), ..._run('2026-09', 2)]), isEmpty);
    });

    test('dentro da meta: nulo e fora da meta interrompem', () {
      expect(
        counts(
          _run('2024-11', 24, balanced: (_) => true),
          JourneyKind.balancedStreak,
        ),
        [3, 6, 12],
      );
      for (final broken in [null, false]) {
        expect(
          counts(
            _run('2026-07', 5, balanced: (i) => i == 2 ? broken : true),
            JourneyKind.balancedStreak,
          ),
          isEmpty,
        );
      }
    });

    test('imposto em dia: doze seguidos, e nulo interrompe', () {
      const clear = [ClosingTax.paid, ClosingTax.below, ClosingTax.none];
      final pin = pins(
        _run('2025-12', 12, tax: (i) => clear[i % 3]),
        JourneyKind.taxClear,
      ).single;
      expect(pin.id, 'tax/2025-12/12');
      for (final broken in [null, ClosingTax.due]) {
        expect(
          counts(
            _run('2025-12', 12, tax: (i) => i == 5 ? broken : ClosingTax.none),
            JourneyKind.taxClear,
          ),
          isEmpty,
        );
      }
    });

    test('Magic Number só no primeiro fechamento em que aparece', () {
      final found = pins([
        closing('2026-09', magic: ['MXRF11']),
        closing('2026-10', magic: ['MXRF11', 'KNCR11']),
      ], JourneyKind.magicNumber);
      expect(
        [for (final pin in found) (pin.id, pin.date.month)],
        [('magic/MXRF11', 10), ('magic/KNCR11', 11)],
      );
    });

    test('o mês anterior fechado depois data a sequência', () {
      final pin = pins([
        closing('2026-09'),
        closing('2026-10', at: DateTime.utc(2026, 12, 20, 15)),
        closing('2026-11'),
      ]).single;
      expect(pin.date, DateTime.utc(2026, 12, 20));
    });
  });

  test('a sequência de hoje espera o mês que ainda pode ser fechado', () {
    ClosingRun? current(List<MonthClosing> closings) =>
        currentClosingRun(closings, closingAny, journeyNow);
    expect(current(_run('2026-07', 3))!.length, 3);
    expect(current(_run('2026-06', 3)), isNull);
    final balanced = _run('2026-09', 3, balanced: (i) => i < 2);
    expect(currentClosingRun(balanced, closingBalanced, journeyNow), isNull);
  });

  group('BuildHabits', () {
    final build = BuildHabits(prepare);

    test('oferece os dois meses; sem os fechamentos lidos, nenhum', () {
      final habits = build(input(), portfolio(), closingsKnown: true);
      expect(habits.closings!.month, '2026-11');
      expect(habits.closings!.latest!.month, '2026-11');
      expect(habits.closings!.previous!.month, '2026-10');
      final unread = build(input(), portfolio(), closingsKnown: false);
      expect(unread.closings, isNull);
      expect(unread.contributions, habits.contributions);
    });

    test('novembro fechado', () {
      final closings = build(
        input(closings: [closing('2026-11')]),
        portfolio(),
        closingsKnown: true,
      ).closings!;
      expect((closings.closed, closings.latest), (true, null));
      expect(closings.closedRun!.length, 1);
    });
  });

  group('aviso', () {
    JourneyMemory? pick(
      int day, {
      List<MonthClosing> closings = const [],
      Set<String> seen = const {},
      bool known = true,
    }) => JourneyRecall.pick(
      input(closings: closings, now: DateTime.utc(2026, 12, day)),
      pins: [
        JourneyPin(
          id: 'marco',
          kind: JourneyKind.anniversary,
          date: DateTime.utc(2026, 12, day),
        ),
      ],
      assets: const [],
      seen: seen,
      closingsKnown: known,
    );

    test('do dia 1 ao dia 10, antes das outras lembranças', () {
      for (final day in [1, 10]) {
        expect(pick(day)!.id, 'closing-available/2026-11');
      }
      expect(pick(11)!.id, 'marco');
    });

    test('fechado, dispensado ou sem saber: vale a outra', () {
      expect(pick(3, closings: [closing('2026-11')])!.id, 'marco');
      expect(pick(3, seen: {'closing-available/2026-11'})!.id, 'marco');
      expect(pick(3, known: false)!.id, 'marco');
      // O de outubro não impede o de novembro.
      expect(pick(3, seen: {'closing-available/2026-10'})!.id, contains('-11'));
    });
  });
}
