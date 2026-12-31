import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';

/// Qual vacância é. A física pesa pela área, e a financeira, pelo aluguel: o
/// mesmo fundo pode ter 10% de uma e 1% da outra.
enum VacancyKind {
  physical,
  financial,

  /// A leitura não diz de onde o número veio.
  unspecified,
}

/// O DY e a vacância de um ativo que abrem os fundamentos. Junta a leitura por
/// ativo com a do fundo, que a mesma tela mostra mais abaixo, para as duas não
/// se contradizerem.
final class FundValuation {
  const FundValuation._({
    this.vacancyPct,
    this.vacancyKind = VacancyKind.unspecified,
    this.vacancyFromFund = false,
    this.dividendYieldPct,
    this.yieldFromFund = false,
  });

  /// [profileYieldPct] só vale sem [reading]: ela manda no que traz e no que
  /// retém. O que falta nela vem de [fund].
  factory FundValuation.of({
    required TickerFundamentals? reading,
    required FiiInsight? fund,
    required double? profileYieldPct,
  }) {
    double? read(FundamentalKey key) =>
        reading == null || reading.withheld(key) ? null : reading.values[key];

    final informed = read(FundamentalKey.vacancyPct);
    final kind = _kindOf(reading);
    final physical = fund?.vacancy?.vacancyPct;
    final useFund =
        physical != null && (informed == null || kind != VacancyKind.financial);

    const yieldKey = FundamentalKey.dividendYieldPct;
    final known = reading == null ? profileYieldPct : read(yieldKey);
    final monthly = fund?.indicators[FiiIndicator.dividendYield12mPct];
    final fillYield =
        known == null &&
        monthly != null &&
        !(reading?.withheld(yieldKey) ?? false);

    return FundValuation._(
      vacancyPct: useFund ? physical : informed,
      vacancyKind: useFund ? VacancyKind.physical : kind,
      vacancyFromFund: useFund,
      dividendYieldPct: fillYield ? monthly : known,
      yieldFromFund: fillYield,
    );
  }

  /// Em porcento, como [dividendYieldPct].
  final double? vacancyPct;
  final VacancyKind vacancyKind;

  /// O número é o da leitura do fundo, com a data de referência dela.
  final bool vacancyFromFund, yieldFromFund;
  final double? dividendYieldPct;

  /// A BRAPI traz a do informe trimestral, ponderada pela área. A única outra
  /// origem de vacância na API é o relatório do gestor, que é a financeira.
  static VacancyKind _kindOf(TickerFundamentals? reading) =>
      switch (reading?.origins[FundamentalKey.vacancyPct]?.source) {
        null || '' || IndicatorOrigin.withheld => VacancyKind.unspecified,
        IndicatorOrigin.provider => VacancyKind.physical,
        _ => VacancyKind.financial,
      };
}
