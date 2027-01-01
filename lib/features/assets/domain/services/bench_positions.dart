import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_insights.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/position_returns.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_risk_metrics.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';

enum BenchGroup {
  price('Preço'),
  position('Posição'),
  business('Fundamentos');

  const BenchGroup(this.label);
  final String label;
}

/// As colunas da tabela, na ordem em que aparecem. O nome de cada uma é o que
/// fica gravado no aparelho.
enum BenchColumn {
  quote('Cotação', BenchGroup.price),
  session('Hoje', BenchGroup.price),
  trend('5 dias', BenchGroup.price),
  average('Preço médio', BenchGroup.position),
  quantity('Quantidade', BenchGroup.position),
  cost('Custo', BenchGroup.position),
  result('Resultado', BenchGroup.position),
  variation('Resultado %', BenchGroup.position),
  profitability('Rentabilidade', BenchGroup.position),
  summit.of(CntTerm.distanciaDoPico, BenchGroup.position),
  volatility('Volat.', BenchGroup.position),
  priceEarnings.of(CntTerm.precoLucro, BenchGroup.business),
  priceBook.of(CntTerm.precoPatrimonio, BenchGroup.business),
  yield('DY', BenchGroup.business),
  returnOnEquity.of(CntTerm.retornoPatrimonio, BenchGroup.business),
  costYield('YoC', BenchGroup.business),
  income('Proventos', BenchGroup.business),
  weight('% da carteira', BenchGroup.position),
  balance('Saldo', BenchGroup.position);

  const BenchColumn(String this._label, this.group) : _term = null;
  const BenchColumn.of(CntTerm this._term, this.group) : _label = null;

  final String? _label;
  final CntTerm? _term;
  final BenchGroup group;

  /// O título da coluna, na forma curta.
  String get label => _label ?? _term!.shortLabel;

  /// Por extenso, onde a largura deixa.
  String get fullLabel => _label ?? _term!.label;

  /// O nome dela no arranjo da conta, em minúsculas e com hífen.
  String get id => name.split(RegExp('(?=[A-Z])')).join('-').toLowerCase();

  static BenchColumn byId(String id) =>
      values.firstWhere((column) => column.id == id);

  static List<BenchColumn> defaults(CntLens lens) => switch (lens) {
    CntLens.price => const [
      quote,
      session,
      trend,
      profitability,
      summit,
      volatility,
      balance,
    ],
    CntLens.business => const [
      quote,
      average,
      priceEarnings,
      priceBook,
      yield,
      returnOnEquity,
      costYield,
      income,
      balance,
    ],
  };

  /// As colunas gravadas, na ordem da tabela. Um nome que o app não conhece
  /// mais sai. Se nenhum sobra, valem as da visão.
  static List<BenchColumn> chosen(CntLens lens, List<String>? stored) {
    if (stored == null) return defaults(lens);
    final known = [
      for (final column in values)
        if (stored.contains(column.name)) column,
    ];
    return known.isEmpty && stored.isNotEmpty ? defaults(lens) : known;
  }
}

/// [estimated] diz que a volatilidade usa meses estimados.
typedef BenchReading = ({double? below, double? volatility, bool estimated});

/// O que o relatório do servidor diz de cada ativo, lido uma vez por relatório.
class BenchReport {
  BenchReport(this.source, Iterable<Asset> assets)
    : _byTicker = {
        for (final asset in assets) asset.ticker: _read(source, asset.ticker),
      };

  final ReturnReport? source;
  final Map<String, BenchReading> _byTicker;

  static BenchReading _read(ReturnReport? report, String ticker) {
    final points = WealthHistory.position(report, ticker);
    final volatility = positionRisk(report?.risk, ticker)?.volatility;
    return (
      below: CntHighWater.of(points.length, (i) => points[i].wealth)?.distance,
      volatility: PortfolioRiskMetrics.read(volatility),
      estimated: volatility?.estimate != null,
    );
  }

  bool covers(ReturnReport? report, Iterable<Asset> assets) =>
      identical(report, source) &&
      assets.every((asset) => _byTicker.containsKey(asset.ticker));
}

/// Uma posição com os números de cada coluna.
class BenchRow {
  BenchRow(
    this.asset,
    PositionInsights insights,
    BenchReport report, {
    this.indicators,
  }) : quote = insights.quoteFor(asset)?.price,
       quoteCurrency =
           insights.quoteFor(asset)?.currency.toUpperCase() ??
           asset.currency.code,
       history = insights.quoteFor(asset)?.sparkline ?? const [],
       _report = report._byTicker[asset.ticker];

  final Asset asset;

  /// Nulos quando a leitura da carteira não chegou ou não traz o ativo.
  final PositionFundamentals? indicators;
  final double? quote;
  final String quoteCurrency;

  /// Os últimos fechamentos. O contrato traz até cinco.
  final List<double> history;
  final BenchReading? _report;
  bool get estimatedVolatility => _report?.estimated ?? false;

  static double? _finite(double? value) =>
      value?.isFinite == true ? value : null;

  /// Múltiplo negativo não se compara: em ordem crescente, passaria por barato.
  double? _multiple(FundamentalKey key) => switch (indicators?.values[key]) {
    final value? when value > 0 => value,
    _ => null,
  };

  /// Nulo quando não há dado, e nunca zero no lugar dele.
  double? value(BenchColumn column) => _finite(switch (column) {
    BenchColumn.quote => quote,
    BenchColumn.session => asset.sessionMove,
    BenchColumn.trend =>
      history.length < 2 || history.first <= 0
          ? null
          : (history.last / history.first - 1) * 100,
    BenchColumn.average =>
      asset.listed && asset.avgPrice > 0 ? asset.avgPrice : null,
    BenchColumn.quantity => asset.quantity > 0 ? asset.quantity : null,
    BenchColumn.cost => asset.displayCost,
    BenchColumn.result => asset.comparableGain,
    BenchColumn.variation => asset.observedVariation,
    BenchColumn.profitability => asset.observedReturn,
    BenchColumn.summit => switch (_report?.below) {
      null => null,
      final below => -below,
    },
    BenchColumn.volatility => _report?.volatility,
    BenchColumn.priceEarnings => _multiple(FundamentalKey.pl),
    BenchColumn.priceBook => _multiple(FundamentalKey.pvp),
    // A leitura manda no ativo que ela traz. Nos demais, vale o da posição.
    BenchColumn.yield => switch (indicators) {
      null => asset.dy12m,
      final read => read.values[FundamentalKey.dividendYieldPct],
    },
    BenchColumn.returnOnEquity => indicators?.values[FundamentalKey.roePct],
    BenchColumn.costYield => asset.yoc12m,
    BenchColumn.income => asset.totalDividendsBrl,
    BenchColumn.weight => asset.lacksValuation ? null : asset.weightPct,
    BenchColumn.balance => asset.lacksValuation ? null : asset.balanceBrl,
  });
}

/// Em ordem de [column], ou do código quando ela é nula. Quem não tem o dado
/// fica no fim nos dois sentidos.
List<BenchRow> orderBench(
  Iterable<BenchRow> rows,
  BenchColumn? column, {
  required bool descending,
}) {
  final keyed = [
    for (final row in rows)
      (row: row, value: column == null ? null : row.value(column)),
  ];
  keyed.sort((a, b) {
    final name = a.row.asset.ticker.compareTo(b.row.asset.ticker);
    if (column == null) return descending ? -name : name;
    final left = a.value, right = b.value;
    if (left == null || right == null) {
      return left == right
          ? name
          : left == null
          ? 1
          : -1;
    }
    final diff = left.compareTo(right);
    return diff == 0
        ? name
        : descending
        ? -diff
        : diff;
  });
  return [for (final item in keyed) item.row];
}

/// O pé de uma coluna. [counted] são as posições com o dado.
typedef BenchTotal = ({double value, int counted});

/// Soma do dinheiro e do peso, e média ponderada pelo saldo de hoje e dos
/// rendimentos. Nulo onde nem a soma nem a média querem dizer algo: a oscilação
/// média, por exemplo, não é a da carteira.
BenchTotal? benchTotal(List<BenchRow> rows, BenchColumn column) {
  double sum = 0, weights = 0;
  var counted = 0;
  switch (column) {
    case BenchColumn.cost ||
        BenchColumn.result ||
        BenchColumn.income ||
        BenchColumn.weight ||
        BenchColumn.balance:
      for (final row in rows) {
        final value = row.value(column);
        if (value == null) continue;
        sum += value;
        counted++;
      }
      return counted == 0 ? null : (value: sum, counted: counted);
    case BenchColumn.session || BenchColumn.yield || BenchColumn.costYield:
      for (final row in rows) {
        final value = row.value(column);
        final balance = row.value(BenchColumn.balance);
        if (value == null || balance == null || balance <= 0) continue;
        sum += value * balance;
        weights += balance;
        counted++;
      }
      return weights == 0 ? null : (value: sum / weights, counted: counted);
    case BenchColumn.variation:
      // A conta exata, sobre as mesmas posições.
      for (final row in rows) {
        final result = row.value(BenchColumn.result);
        final cost = row.value(BenchColumn.cost);
        if (result == null || cost == null || cost <= 0) continue;
        sum += result;
        weights += cost;
        counted++;
      }
      return weights == 0
          ? null
          : (value: sum * 100 / weights, counted: counted);
    case BenchColumn.quote ||
        BenchColumn.trend ||
        BenchColumn.average ||
        BenchColumn.quantity ||
        BenchColumn.profitability ||
        BenchColumn.summit ||
        BenchColumn.volatility ||
        BenchColumn.priceEarnings ||
        BenchColumn.priceBook ||
        BenchColumn.returnOnEquity:
      return null;
  }
}
