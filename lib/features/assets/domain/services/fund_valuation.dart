import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';

/// O DY e as vacâncias de um ativo que abrem os fundamentos. Junta a leitura por
/// ativo com a do fundo, que a mesma tela mostra mais abaixo, para o que falta
/// na primeira.
final class FundValuation {
  const FundValuation._({
    this.vacancyPct,
    this.vacancyFromFund = false,
    this.financialVacancy,
    this.dividendYieldPct,
    this.yieldFromFund = false,
    this.yieldOrigin,
  });

  /// [profileYieldPct] só vale sem [reading]: ela manda no que traz e no que
  /// retém. O que falta nela vem de [fund].
  factory FundValuation.of({
    required TickerFundamentals? reading,
    required FiiInsight? fund,
    required double? profileYieldPct,
    required DateTime now,
    YieldOrigin? profileYieldOrigin,
  }) {
    double? read(FundamentalKey key) =>
        reading == null || reading.withheld(key) ? null : reading.values[key];

    final informed = read(FundamentalKey.vacancyPct);
    final reserve = informed == null ? fund?.vacancy?.vacancyPct : null;
    final declared = reading?.financialVacancy;

    const yieldKey = FundamentalKey.dividendYieldPct;
    final known = reading == null ? profileYieldPct : read(yieldKey);
    final monthly = fund?.indicators[FiiIndicator.dividendYield12mPct];
    final fillYield =
        known == null &&
        monthly != null &&
        !(reading?.withheld(yieldKey) ?? false);

    return FundValuation._(
      vacancyPct: informed ?? reserve,
      vacancyFromFund: reserve != null,
      financialVacancy: declared != null && declared.validAt(now)
          ? declared
          : null,
      dividendYieldPct: fillYield ? monthly : known,
      yieldFromFund: fillYield,
      yieldOrigin: known == null
          ? null
          : reading == null
          ? profileYieldOrigin
          : reading.yieldOrigin,
    );
  }

  /// A física, em porcento, como [dividendYieldPct].
  final double? vacancyPct;

  /// Nula depois da validade.
  final FinancialVacancy? financialVacancy;

  /// O número é o da leitura do fundo, com a data de referência dela.
  final bool vacancyFromFund, yieldFromFund;
  final double? dividendYieldPct;

  /// A fonte e a data do DY, quando diferem das dos demais indicadores.
  final YieldOrigin? yieldOrigin;
}
