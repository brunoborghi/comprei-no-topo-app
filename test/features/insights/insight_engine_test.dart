import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/insight_input.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/thesis.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/insight_engine.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2027, 1, 15);

InsightAsset _asset(
  String ticker,
  double weight, {
  AssetClass assetClass = AssetClass.acoesBr,
}) => (ticker: ticker, assetClass: assetClass, sector: null, weightPct: weight);

InsightIncome _paid(String ticker, DateTime day, double total) =>
    (ticker: ticker, date: day, exDate: null, totalBrl: total, received: true);

InsightIncome _due(String ticker, DateTime exDate) => (
  ticker: ticker,
  date: exDate.add(const Duration(days: 20)),
  exDate: exDate,
  totalBrl: 10,
  received: false,
);

/// 100 em 2025, em dois pagamentos, e [after] em 2026.
List<InsightIncome> _income(double after, {String ticker = 'AAAA3'}) => [
  _paid(ticker, DateTime.utc(2025, 3, 10), 50),
  _paid(ticker, DateTime.utc(2025, 9, 10), 50),
  _paid(ticker, DateTime.utc(2026, 6, 10), after),
];

/// Os doze meses de 2026.
List<InsightMonth> _months(double portfolio, {double? cdi = 1}) => [
  for (var month = 1; month <= 12; month++)
    (
      month: '2026-${'$month'.padLeft(2, '0')}',
      portfolioPct: month == 12 ? portfolio : 0,
      cdiPct: month == 12 ? cdi : 0,
    ),
];

Thesis _thesis(ThesisStatus status, DateTime day, {String ticker = 'AAAA3'}) =>
    Thesis(
      ticker: ticker,
      text: 'Paga bem.',
      version: 1,
      updatedAt: day,
      check: ThesisCheck(status: status, checkedAt: day),
    );

List<InsightVacancy> _vacancy(double before, double after) => [
  (month: '2026-03', vacancyPct: before),
  (month: '2026-06', vacancyPct: 50),
  (month: '2026-09', vacancyPct: after),
];

InsightInput _input({
  bool complete = true,
  List<InsightAsset> assets = const [],
  List<InsightClass> classes = const [],
  double? topThreePct,
  List<InsightShare> incomeShare = const [],
  List<InsightIncome> income = const [],
  DateTime? since,
  List<InsightPair> pairs = const [],
  double? fromPeakPct,
  List<InsightMonth> months = const [],
  List<InsightShare>? sectors,
  List<Thesis>? theses,
  Map<String, List<InsightVacancy>>? vacancy,
}) => InsightInput(
  complete: complete,
  now: _now,
  assets: assets,
  classes: classes,
  topThreePct: topThreePct,
  incomeShare: incomeShare,
  incomeEntries: income,
  incomeEntriesSince: since,
  pairs: pairs,
  fromPeakPct: fromPeakPct,
  months: months,
  sectors: sectors,
  theses: theses,
  vacancy: vacancy,
);

List<Insight> _of(InsightInput input) => InsightEngine.findings(input);

Insight _only(InsightInput input) => _of(input).single;

InsightClass _class(double actual, double target) => (
  assetClass: AssetClass.acoesBr,
  actualPct: actual,
  targetPct: target,
  deviationPp: actual - target,
);

void main() {
  group('sem o que afirmar', () {
    test('leitura incompleta não tem achado', () {
      expect(
        _of(_input(complete: false, assets: [_asset('AAAA3', 90)])),
        isEmpty,
      );
    });

    test('carteira vazia não tem achado', () => expect(_of(_input()), isEmpty));
  });

  group('asset_weight', () {
    Insight? at(double weight) =>
        _of(_input(assets: [_asset('AAAA3', weight)])).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(24.9), isNull);
      expect(at(topPositionMinPct)!.metrics, {
        InsightMetric.pct: 25,
        InsightMetric.limit: topPositionMinPct,
      });
      final found = at(31)!;
      expect(found.id, 'asset_weight:AAAA3:2027T1');
      expect(found.level, InsightLevel.attention);
      expect(found.target, InsightTarget.asset);
    });

    test('a soma com erro binário no limiar conta', () {
      expect(at(24.999999999999), isNotNull);
    });
  });

  group('top_three', () {
    List<InsightAsset> positions(int count) => [
      for (var i = 0; i < count; i++) _asset('AAA${i}3', 10),
    ];
    Insight? at(double? pct, {int count = 6}) =>
        _of(_input(assets: positions(count), topThreePct: pct)).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(59.9), isNull);
      final found = at(60)!;
      expect(found.id, 'top_three:carteira:2027T1');
      expect(found.level, InsightLevel.info);
      expect(found.subject, isEmpty);
      expect(found.target, InsightTarget.positions);
      expect(at(72)!.metrics[InsightMetric.pct], 72);
    });

    test('com cinco posições não vale, nem sem a soma', () {
      expect(at(90, count: 5), isNull);
      expect(at(null), isNull);
    });

    test('posição sem saldo não conta', () {
      final assets = [...positions(5), _asset('ZERO3', 0)];
      expect(_of(_input(assets: assets, topThreePct: 90)), isEmpty);
    });
  });

  group('sector_weight', () {
    Insight? at(double pct) =>
        _of(_input(sectors: [(name: 'Bancos', sharePct: pct)])).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(39.9), isNull);
      final found = at(40)!;
      expect(found.id, 'sector_weight:Bancos:2027T1');
      expect(found.level, InsightLevel.attention);
      expect(found.target, InsightTarget.risk);
      expect(at(55), isNotNull);
    });

    test('classe e grupo sem setor não são setor', () {
      for (final name in ['Renda Fixa', 'FIIs', 'Caixa', 'Sem classificação']) {
        expect(_of(_input(sectors: [(name: name, sharePct: 80)])), isEmpty);
      }
    });

    test('sem a leitura de setores não há achado', () {
      expect(_of(_input()), isEmpty);
    });
  });

  group('class_drift', () {
    Insight? at(double actual, double target) =>
        _of(_input(classes: [_class(actual, target)])).firstOrNull;

    test('no limiar, abaixo e acima, para os dois lados', () {
      expect(at(44.9, 40), isNull);
      expect(at(45, 40)!.level, InsightLevel.info);
      expect(at(35, 40)!.metrics[InsightMetric.gapPp], -goalDriftMinPp);
      expect(at(49.9, 40)!.level, InsightLevel.info);
      final found = at(51, 40)!;
      expect(found.level, InsightLevel.attention);
      expect(at(30, 40)!.level, InsightLevel.attention);
      expect(found.id, 'class_drift:Ações BR:2027T1');
      expect(found.target, InsightTarget.goals);
      expect(found.metrics, {
        InsightMetric.pct: 51,
        InsightMetric.targetPct: 40,
        InsightMetric.gapPp: 11,
      });
    });

    test('classe sem meta não entra', () => expect(at(12, 0), isNull));
  });

  group('income_cut e income_raise', () {
    Insight? at(double after, {DateTime? since, String held = 'AAAA3'}) => _of(
      _input(assets: [_asset(held, 10)], income: _income(after), since: since),
    ).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(81), isNull);
      expect(at(119), isNull);
      final cut = at(80)!, raise = at(120)!;
      expect(cut.kind, InsightKind.incomeCut);
      expect(cut.level, InsightLevel.attention);
      expect(cut.metrics[InsightMetric.pct], closeTo(-20, 1e-9));
      expect(cut.id, 'income_cut:AAAA3:2026-12');
      expect(cut.target, InsightTarget.asset);
      expect(raise.kind, InsightKind.incomeRaise);
      expect(raise.level, InsightLevel.info);
      expect(at(65)!.metrics[InsightMetric.pct], closeTo(-35, 1e-9));
    });

    test('ativo que parou de pagar caiu 100%', () {
      expect(at(0)!.metrics[InsightMetric.pct], -100);
    });

    test('ativo fora da carteira não entra', () {
      expect(at(10, held: 'BBBB3'), isNull);
    });

    test('a leitura precisa cobrir os 24 meses', () {
      expect(at(65, since: DateTime.utc(2025, 10, 15)), isNull);
      expect(at(65, since: DateTime.utc(2025, 1, 1)), isNull);
      expect(at(65, since: DateTime.utc(2024, 12, 31)), isNotNull);
    });

    test('um pagamento só na janela anterior não basta', () {
      final income = [
        _paid('AAAA3', DateTime.utc(2025, 3, 10), 100),
        _paid('AAAA3', DateTime.utc(2026, 6, 10), 10),
      ];
      expect(
        _of(_input(assets: [_asset('AAAA3', 10)], income: income)),
        isEmpty,
      );
    });

    test('o mês corrente e o que não caiu na conta ficam fora', () {
      final income = [
        ..._income(65),
        _paid('AAAA3', DateTime.utc(2027, 1, 5), 500),
        (
          ticker: 'AAAA3',
          date: DateTime.utc(2026, 7, 1),
          exDate: null,
          totalBrl: 500.0,
          received: false,
        ),
      ];
      expect(
        _only(_input(assets: [_asset('AAAA3', 10)], income: income)).kind,
        InsightKind.incomeCut,
      );
    });
  });

  group('income_dependency', () {
    Insight? at(double pct) =>
        _of(_input(incomeShare: [(name: 'AAAA3', sharePct: pct)])).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(39.9), isNull);
      final found = at(40)!;
      expect(found.level, InsightLevel.info);
      expect(found.id, 'income_dependency:AAAA3:2026-12');
      expect(found.target, InsightTarget.dividends);
      expect(at(44)!.metrics[InsightMetric.limit], 40);
    });
  });

  group('twin_assets', () {
    Insight? at(
      double correlation, {
      int months = 24,
      double weight = 10,
      String second = 'AAAA3',
    }) => _of(
      _input(
        assets: [_asset('BBBB3', 10), _asset('AAAA3', weight)],
        pairs: [
          (
            first: 'BBBB3',
            second: second,
            correlation: correlation,
            months: months,
          ),
        ],
      ),
    ).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(.849), isNull);
      final found = at(.85)!;
      expect(found.id, 'twin_assets:AAAA3-BBBB3:2027T1');
      expect((found.subject, found.otherSubject), ('AAAA3', 'BBBB3'));
      expect(found.level, InsightLevel.info);
      expect(found.target, InsightTarget.risk);
      expect(found.metrics, {
        InsightMetric.correlation: .85,
        InsightMetric.limit: .85,
        InsightMetric.months: 24,
      });
      expect(at(.92), isNotNull);
    });

    test('amostra curta, peso pequeno e o ativo com ele mesmo não valem', () {
      expect(at(.92, months: 11), isNull);
      expect(at(.92, months: 12), isNotNull);
      expect(at(.92, weight: 4.9), isNull);
      expect(at(.92, weight: 5), isNotNull);
      expect(at(1, second: 'BBBB3'), isNull);
    });
  });

  group('below_peak', () {
    Insight? at(double? pct) => _of(_input(fromPeakPct: pct)).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(null), isNull);
      expect(at(-9.9), isNull);
      expect(at(-10)!.level, InsightLevel.info);
      expect(at(-19.9)!.level, InsightLevel.info);
      final found = at(-20)!;
      expect(found.level, InsightLevel.attention);
      expect(found.metrics, {InsightMetric.pct: 20});
      expect(found.id, 'below_peak:carteira:2027T1');
      expect(found.target, InsightTarget.journeyLine);
    });
  });

  group('behind_cdi', () {
    Insight? at(double portfolio, {double? cdi = 12}) =>
        _of(_input(months: _months(portfolio, cdi: cdi))).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(10.1), isNull);
      final found = at(10)!;
      expect(found.metrics[InsightMetric.gapPp], closeTo(-2, 1e-9));
      expect(found.level, InsightLevel.info);
      expect(found.id, 'behind_cdi:carteira:2027T1');
      expect(found.target, InsightTarget.overview);
      expect(at(4), isNotNull);
    });

    test('os retornos dos meses se compõem', () {
      final months = [
        for (final item in _months(0))
          (month: item.month, portfolioPct: 0.0, cdiPct: 1.0),
      ];
      expect(
        _only(_input(months: months)).metrics[InsightMetric.gapPp],
        closeTo(-12.6825, 1e-4),
      );
    });

    test('faltando um mês ou o CDI de um mês, não compara', () {
      expect(at(0, cdi: null), isNull);
      expect(_of(_input(months: _months(0, cdi: 12).sublist(1))), isEmpty);
      final hole = [
        (month: '2025-12', portfolioPct: 0.0, cdiPct: 0.0),
        ..._months(0, cdi: 12)..removeAt(4),
      ];
      expect(_of(_input(months: hole)), isEmpty);
    });

    test('doze meses antigos não são os últimos doze', () {
      final old = [
        for (final item in _months(0, cdi: 12))
          (
            month: item.month.replaceFirst('2026', '2025'),
            portfolioPct: item.portfolioPct,
            cdiPct: item.cdiPct,
          ),
      ];
      expect(_of(_input(months: old)), isEmpty);
    });
  });

  group('ex_date_soon', () {
    Insight? at(int days) =>
        _of(_input(income: [_due('AAAA3', _now.add(Duration(days: days)))]))
            .firstOrNull;

    test('no limiar, antes e depois', () {
      expect(at(-1), isNull);
      expect(at(0)!.metrics, {InsightMetric.days: 0});
      expect(at(8), isNull);
      final found = at(7)!;
      expect(found.date, DateTime.utc(2027, 1, 22));
      expect(found.id, 'ex_date_soon:AAAA3:2027-01-22');
      expect(found.level, InsightLevel.info);
      expect(found.target, InsightTarget.receivables);
    });

    test('dois pagamentos da mesma data-com são um achado', () {
      final day = _now.add(const Duration(days: 5));
      expect(
        _of(_input(income: [_due('AAAA3', day), _due('AAAA3', day)])),
        hasLength(1),
      );
    });
  });

  group('thesis_changed', () {
    Insight? at(ThesisStatus status, int daysAgo, {String held = 'AAAA3'}) =>
        _of(
          _input(
            assets: [_asset(held, 10)],
            theses: [
              // Meio-dia: o mesmo dia em Brasília.
              _thesis(status, _now.add(Duration(hours: 12 - daysAgo * 24))),
            ],
          ),
        ).firstOrNull;

    test('no limiar, antes e depois', () {
      expect(at(ThesisStatus.doubtful, 31), isNull);
      final doubtful = at(ThesisStatus.doubtful, 30)!;
      expect(doubtful.level, InsightLevel.info);
      expect(doubtful.id, 'thesis_changed:AAAA3:2026-12-16');
      expect(doubtful.date, DateTime.utc(2026, 12, 16));
      expect(at(ThesisStatus.broken, 1)!.level, InsightLevel.attention);
      expect(at(ThesisStatus.broken, 1)!.target, InsightTarget.asset);
    });

    test('tese de pé, sem dado ou de ativo fora da carteira não entra', () {
      expect(at(ThesisStatus.standing, 1), isNull);
      expect(at(ThesisStatus.noData, 1), isNull);
      expect(at(ThesisStatus.broken, 1, held: 'BBBB3'), isNull);
    });

    test('o dia da conferência é o de Brasília', () {
      final late = _thesis(ThesisStatus.broken, DateTime.utc(2027, 1, 15, 1));
      expect(
        _only(_input(assets: [_asset('AAAA3', 10)], theses: [late])).date,
        DateTime.utc(2027, 1, 14),
      );
    });
  });

  group('vacancy_up', () {
    Insight? at(
      double before,
      double after, {
      AssetClass assetClass = AssetClass.fiis,
    }) => _of(
      _input(
        assets: [_asset('FIIA11', 10, assetClass: assetClass)],
        vacancy: {'FIIA11': _vacancy(before, after)},
      ),
    ).firstOrNull;

    test('no limiar, abaixo e acima', () {
      expect(at(6, 7.9), isNull);
      expect(at(6, 8)!.level, InsightLevel.info);
      expect(at(6, 10.9)!.level, InsightLevel.info);
      expect(at(6, 11)!.level, InsightLevel.attention);
      final found = at(6, 9)!;
      expect(found.metrics, {InsightMetric.pct: 9, InsightMetric.gapPp: 3});
      expect(found.id, 'vacancy_up:FIIA11:2026-09');
      expect(found.target, InsightTarget.asset);
    });

    test('só fundo imobiliário da carteira', () {
      expect(at(6, 20, assetClass: AssetClass.acoesBr), isNull);
      expect(_of(_input(vacancy: {'FIIA11': _vacancy(6, 20)})), isEmpty);
    });

    test('sem o mês de seis meses antes, ou com leitura velha, não há', () {
      List<Insight> with_(List<InsightVacancy> history) => _of(
        _input(
          assets: [_asset('FIIA11', 10, assetClass: AssetClass.fiis)],
          vacancy: {'FIIA11': history},
        ),
      );
      expect(with_(const []), isEmpty);
      expect(
        with_([
          (month: '2026-06', vacancyPct: 1),
          (month: '2026-09', vacancyPct: 20),
        ]),
        isEmpty,
      );
      expect(
        with_([
          (month: '2023-03', vacancyPct: 1),
          (month: '2023-09', vacancyPct: 20),
        ]),
        isEmpty,
      );
    });
  });

  group('lista', () {
    final input = _input(
      assets: [_asset('AAAA3', 26), _asset('BBBB3', 40), _asset('CCCC3', 10)],
      classes: [_class(46, 40)],
      fromPeakPct: -25,
      incomeShare: [(name: 'AAAA3', sharePct: 50)],
      income: [
        _due('CCCC3', _now.add(const Duration(days: 6))),
        _due('AAAA3', _now.add(const Duration(days: 2))),
      ],
    );

    test('atenção antes, depois a ordem dos tipos e a maior medida', () {
      expect(
        [for (final item in _of(input)) item.id],
        [
          'asset_weight:BBBB3:2027T1',
          'asset_weight:AAAA3:2027T1',
          'below_peak:carteira:2027T1',
          'class_drift:Ações BR:2027T1',
          'income_dependency:AAAA3:2026-12',
          'ex_date_soon:AAAA3:2027-01-17',
          'ex_date_soon:CCCC3:2027-01-21',
        ],
      );
    });

    test('a mesma carteira dá os mesmos achados', () {
      expect(_of(input), _of(input));
    });

    test('número que não é finito não vira achado', () {
      expect(
        _of(
          _input(
            assets: [_asset('AAAA3', double.nan)],
            fromPeakPct: double.negativeInfinity,
          ),
        ),
        isEmpty,
      );
    });
  });
}
