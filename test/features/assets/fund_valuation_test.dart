import 'package:comprei_no_topo_app/features/assets/domain/services/fund_valuation.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:flutter_test/flutter_test.dart';

TickerFundamentals _reading({
  double? vacancy,
  double? dividendYield,
  String? vacancySource,
  String? yieldSource,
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
    if (vacancySource != null)
      FundamentalKey.vacancyPct: IndicatorOrigin(
        source: vacancySource,
        agreement: IndicatorAgreement.single,
      ),
    if (yieldSource != null)
      FundamentalKey.dividendYieldPct: IndicatorOrigin(
        source: yieldSource,
        agreement: IndicatorAgreement.single,
      ),
  },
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
  ]) => FundValuation.of(
    reading: reading,
    fund: fund,
    profileYieldPct: profileYield,
  );

  group('vacância', () {
    test('a do gestor é a financeira, e não troca de número', () {
      final value = of(
        _reading(vacancy: 1.1, vacancySource: 'CVM+B3'),
        _fund(),
      );
      expect(
        (value.vacancyPct, value.vacancyKind),
        (1.1, VacancyKind.financial),
      );
      expect(value.vacancyFromFund, isFalse);
    });

    test('a física é a mesma da seção', () {
      final value = of(_reading(vacancy: 9.8, vacancySource: 'brapi'), _fund());
      expect(
        (value.vacancyPct, value.vacancyKind),
        (10.1, VacancyKind.physical),
      );
      expect(value.vacancyFromFund, isTrue);
    });

    test('sem a seção, a da leitura diz qual é', () {
      final physical = _reading(vacancy: 9.8, vacancySource: 'brapi');
      expect(of(physical, null).vacancyPct, 9.8);
      expect(of(physical, null).vacancyKind, VacancyKind.physical);
      expect(
        of(_reading(vacancy: 9.8), null).vacancyKind,
        VacancyKind.unspecified,
      );
    });

    test('retida ou ausente na leitura, vale a da seção', () {
      for (final reading in [
        null,
        _reading(),
        _reading(vacancySource: IndicatorOrigin.withheld),
      ]) {
        final value = of(reading, _fund());
        expect(
          (value.vacancyPct, value.vacancyKind),
          (10.1, VacancyKind.physical),
        );
      }
    });

    test('retida e sem a seção, não sai número nenhum', () {
      final kept = _reading(
        vacancy: 1.1,
        vacancySource: IndicatorOrigin.withheld,
      );
      expect(of(kept, null).vacancyPct, isNull);
      expect(of(kept, _fund(vacancy: null)).vacancyPct, isNull);
    });

    test('zero é valor', () {
      final value = of(_reading(vacancy: 0, vacancySource: 'CVM+B3'), _fund());
      expect((value.vacancyPct, value.vacancyKind), (0, VacancyKind.financial));
    });
  });

  group('DY', () {
    test('o da leitura vem antes do da seção', () {
      final value = of(_reading(dividendYield: 9.4), _fund(), 8);
      expect((value.dividendYieldPct, value.yieldFromFund), (9.4, false));
    });

    test('ausente na leitura, vale o da seção, e não o do perfil', () {
      final value = of(_reading(), _fund(), 8);
      expect((value.dividendYieldPct, value.yieldFromFund), (9.9, true));
    });

    test('sem leitura, o do perfil e depois o da seção', () {
      expect(of(null, _fund(), 8).dividendYieldPct, 8);
      expect(of(null, _fund()).dividendYieldPct, 9.9);
    });

    test('retido continua retido', () {
      final kept = _reading(yieldSource: IndicatorOrigin.withheld);
      expect(of(kept, _fund(), 8).dividendYieldPct, isNull);
    });

    test('sem fonte nenhuma, falta', () {
      final value = of(_reading(), _fund(dividendYield: null), 8);
      expect((value.dividendYieldPct, value.yieldFromFund), (null, false));
    });
  });
}
