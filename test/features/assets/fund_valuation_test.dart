import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/fund_valuation.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2027, 1, 1, 12);

const _origin = YieldOrigin(source: 'brapi');

TickerFundamentals _reading({
  double? vacancy,
  double? dividendYield,
  Set<FundamentalKey> withheld = const {},
  FinancialVacancy? financial,
  YieldOrigin? yieldOrigin,
}) => TickerFundamentals(
  ticker: 'CNTF11',
  assetClass: 'FIIs',
  source: 'CVM+B3',
  collectedAt: DateTime(2026, 12, 31),
  stale: false,
  values: {
    FundamentalKey.vacancyPct: ?vacancy,
    FundamentalKey.dividendYieldPct: ?dividendYield,
  },
  origins: {
    for (final key in withheld)
      key: const IndicatorOrigin(
        source: IndicatorOrigin.withheld,
        agreement: IndicatorAgreement.single,
      ),
  },
  financialVacancy: financial,
  yieldOrigin: yieldOrigin,
);

FinancialVacancy _financial(DateTime until) => FinancialVacancy(
  valuePct: 1.1,
  referenceMonth: DateTime(2026, 11),
  validUntil: until,
  source: 'manager_report',
);

FiiInsight _fund({double? vacancy = 10.1, double? dividendYield = 9.9}) =>
    FiiInsight(
      ticker: 'CNTF11',
      name: 'Fundo fictício',
      source: 'brapi',
      fetchedAt: DateTime(2026, 12, 31),
      asOfDate: DateTime(2026, 11),
      indicators: {FiiIndicator.dividendYield12mPct: ?dividendYield},
      vacancy: FiiVacancy(
        referenceDate: DateTime(2026, 9, 30),
        propertyCount: 12,
        vacancyPct: vacancy,
      ),
    );

void main() {
  FundValuation of(
    TickerFundamentals? reading,
    FiiInsight? fund, [
    double? profileYield,
    YieldOrigin? profileOrigin,
  ]) => FundValuation.of(
    reading: reading,
    fund: fund,
    profileYieldPct: profileYield,
    profileYieldOrigin: profileOrigin,
    now: _now,
  );

  group('vacância física', () {
    test('a da leitura vem antes da seção, e zero é valor', () {
      for (final number in [9.8, 0.0]) {
        final value = of(_reading(vacancy: number), _fund());
        expect((value.vacancyPct, value.vacancyFromFund), (number, false));
      }
    });

    test('retida ou ausente na leitura, vale a da seção', () {
      for (final reading in [
        null,
        _reading(),
        _reading(vacancy: 9.8, withheld: {FundamentalKey.vacancyPct}),
      ]) {
        final value = of(reading, _fund());
        expect((value.vacancyPct, value.vacancyFromFund), (10.1, true));
      }
    });

    test('retida e sem a seção, não sai número nenhum', () {
      final kept = _reading(
        vacancy: 9.8,
        withheld: {FundamentalKey.vacancyPct},
      );
      for (final fund in [null, _fund(vacancy: null)]) {
        final value = of(kept, fund);
        expect((value.vacancyPct, value.vacancyFromFund), (null, false));
      }
    });
  });

  group('vacância financeira', () {
    test('vale até o último dia, sem trocar a física', () {
      final declared = _financial(DateTime(2027));
      final value = of(_reading(vacancy: 10.1, financial: declared), null);
      expect(value.financialVacancy, declared);
      expect(value.vacancyPct, 10.1);
    });

    test('vencida, some', () {
      final old = _financial(DateTime(2026, 12, 31));
      expect(of(_reading(financial: old), _fund()).financialVacancy, isNull);
    });

    test('não ocupa o lugar da física que falta', () {
      final declared = _financial(DateTime(2027, 2, 28));
      final value = of(_reading(financial: declared), null);
      expect(value.vacancyPct, isNull);
      expect(value.financialVacancy, declared);
    });
  });

  group('DY', () {
    test('o da leitura vem antes do da seção', () {
      final value = of(_reading(dividendYield: 9.4), _fund(), 8, _origin);
      expect((value.dividendYieldPct, value.yieldFromFund), (9.4, false));
      expect(value.yieldOrigin, isNull);
    });

    test('completado pela API, leva a origem dela', () {
      final reading = _reading(dividendYield: 9.9, yieldOrigin: _origin);
      final value = of(reading, _fund());
      expect((value.yieldFromFund, value.yieldOrigin), (false, _origin));
    });

    test('ausente na leitura, vale o da seção, e não o do perfil', () {
      final value = of(_reading(), _fund(), 8, _origin);
      expect((value.dividendYieldPct, value.yieldFromFund), (9.9, true));
      expect(value.yieldOrigin, isNull);
    });

    test('sem leitura, o do perfil, com a origem, e depois o da seção', () {
      final profile = of(null, _fund(), 8, _origin);
      expect((profile.dividendYieldPct, profile.yieldOrigin), (8, _origin));
      expect(of(null, _fund()).dividendYieldPct, 9.9);
    });

    test('retido continua retido', () {
      final kept = _reading(
        withheld: {FundamentalKey.dividendYieldPct},
        yieldOrigin: _origin,
      );
      final value = of(kept, _fund(), 8);
      expect((value.dividendYieldPct, value.yieldOrigin), (null, null));
    });

    test('sem fonte nenhuma, falta', () {
      final value = of(_reading(), _fund(dividendYield: null), 8);
      expect((value.dividendYieldPct, value.yieldFromFund), (null, false));
    });
  });
}
