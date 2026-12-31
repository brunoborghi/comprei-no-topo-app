import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/explore_catalog_service.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:material_ui/material_ui.dart';

typedef Security = ScreenerSecurityEntity;

/// As colunas de Explorar, na ordem da tabela. O nome curto vem de [CntTerm].
enum MarketColumn {
  ticker(ScreenerSort.column(ScreenerColumn.symbol)),
  price(ScreenerSort.column(ScreenerColumn.price)),
  change(ScreenerSort.column(ScreenerColumn.changePct)),
  marketCap(ScreenerSort.metric(ScreenerKey.marketCapBn), CntTerm.valorMercado),
  pl(ScreenerSort.metric(ScreenerKey.pl), CntTerm.precoLucro),
  pvp(ScreenerSort.metric(ScreenerKey.pvp), CntTerm.precoPatrimonio),
  dy(ScreenerSort.metric(ScreenerKey.dividendYieldPct), CntTerm.rendimento12m),
  roe(ScreenerSort.metric(ScreenerKey.roePct), CntTerm.retornoPatrimonio),
  netMargin(
    ScreenerSort.metric(ScreenerKey.netMarginPct),
    CntTerm.margemLiquida,
  ),
  netDebt(
    ScreenerSort.metric(ScreenerKey.netDebtToEbitda),
    CntTerm.dividaSobreEbitda,
  ),
  evEbitda(ScreenerSort.metric(ScreenerKey.evEbitda), CntTerm.valorSobreEbitda),
  revenueGrowth(
    ScreenerSort.metric(ScreenerKey.revenueGrowthPct),
    CntTerm.crescimentoReceita,
  ),
  lastDividend(
    ScreenerSort.metric(ScreenerKey.lastDividend),
    CntTerm.ultimoRendimento,
  ),
  liquidity(
    ScreenerSort.metric(ScreenerKey.dailyTradedValueMn),
    CntTerm.liquidezDiaria,
  ),
  equity(ScreenerSort.metric(ScreenerKey.equityBn), CntTerm.patrimonioFundo),
  investors(ScreenerSort.metric(ScreenerKey.totalInvestors), CntTerm.cotistas);

  const MarketColumn(this._sort, [this.term]);

  final ScreenerSort _sort;

  /// Explica o nome curto da tabela.
  final CntTerm? term;

  ScreenerKey? get key => _sort.metric;

  String get label => switch (this) {
    ticker => 'Ativo',
    price => 'Preço',
    change => 'Variação',
    _ => term!.shortLabel,
  };

  /// O nome no meio de uma frase.
  String get inSentence => switch (this) {
    ticker => 'código',
    price => 'preço',
    change => 'variação do dia',
    pl || pvp || dy || roe || evEbitda => label,
    _ => '${term!.label[0].toLowerCase()}${term!.label.substring(1)}',
  };

  /// O sentido de quando a coluna passa a ordenar.
  bool get startsAscending => this == ticker || this == pvp;

  ScreenerSort sortBy({required bool ascending}) => key == null
      ? ScreenerSort.column(_sort.column!, descending: !ascending)
      : ScreenerSort.metric(key!, descending: !ascending);

  static MarketColumn of(ScreenerSort sort) => values.firstWhere(
    (c) => c._sort.metric == sort.metric && c._sort.column == sort.column,
    orElse: () => ticker,
  );

  /// As do mercado, da mais à menos usada. Nas classes só do catálogo não há
  /// indicador.
  static List<MarketColumn> forMarket(ScreenerMarket? market) =>
      switch (market) {
        null => const [price, change],
        ScreenerMarket.acoes => const [
          price,
          dy,
          pl,
          pvp,
          roe,
          marketCap,
          change,
          netMargin,
          netDebt,
          evEbitda,
          revenueGrowth,
        ],
        ScreenerMarket.fiis || ScreenerMarket.fundosListados => const [
          price,
          pvp,
          dy,
          liquidity,
          lastDividend,
          equity,
          investors,
          change,
        ],
      };

  /// A parte da linha que a coluna ocupa: o nome cabe em uma linha, com a ajuda
  /// e, na coluna da ordem ([sort]), a seta.
  int share(MarketColumn sort) =>
      switch (this) {
        pl || pvp || dy || roe || change => 3,
        netDebt || revenueGrowth => 5,
        _ => 4,
      } +
      switch (this) {
        pvp || marketCap || netDebt || evEbitda when this == sort => 1,
        _ => 0,
      };

  /// As que cabem em [room], na ordem da tabela, cada uma com a sua [share]. A
  /// primeira e a da ordem ([sort]) ficam sempre; depois vêm as [filtered], que
  /// filtram, e as demais.
  static List<MarketColumn> fitting(
    List<MarketColumn> all, {
    required double room,
    required MarketColumn sort,
    required Set<MarketColumn> filtered,
  }) {
    final kept = {all.first, if (all.contains(sort)) sort};
    var left = kept.fold(room, (left, column) => left - column.share(sort));
    for (final column in [...all.where(filtered.contains), ...all]) {
      if (column.share(sort) > left || !kept.add(column)) continue;
      left -= column.share(sort);
    }
    return kept.toList()..sort((a, b) => a.index.compareTo(b.index));
  }

  /// No registro do celular, [most] dados, e todos os que filtram.
  static List<MarketColumn> forRecord(
    List<MarketColumn> all, {
    required int most,
    required MarketColumn sort,
    required Set<MarketColumn> filtered,
  }) {
    final kept = {
      all.first,
      for (final column in all)
        if (column == sort || filtered.contains(column)) column,
    };
    for (final column in all) {
      if (kept.length >= most) break;
      kept.add(column);
    }
    return kept.toList()..sort((a, b) => a.index.compareTo(b.index));
  }

  double? read(Security asset) => switch (this) {
    ticker => null,
    price => asset.metric(ScreenerMetric.price),
    change => asset.change,
    _ => asset.indicators[key],
  };

  /// Ordena o que o catálogo já trouxe. Sem valor, vai para o fim.
  int compare(Security a, Security b, bool ascending) {
    if (this == ticker) {
      return (ascending ? 1 : -1) * a.ticker.compareTo(b.ticker);
    }
    final x = read(a), y = read(b);
    if (x == null || y == null) {
      if (x == null && y == null) return a.ticker.compareTo(b.ticker);
      return x == null ? 1 : -1;
    }
    final order = x.compareTo(y);
    return order == 0
        ? a.ticker.compareTo(b.ticker)
        : (ascending ? order : -order);
  }

  String _text(double value, Security asset) => switch (key?.unit) {
    null => asset.inDollar ? CntFormat.usd(value) : CntFormat.brl(value),
    ReadingUnit.multiple => CntFormat.multiple(
      value,
      decimals: this == pvp ? 2 : 1,
    ),
    ReadingUnit.percent => CntFormat.percent(
      value,
      decimals: this == dy ? 2 : 1,
    ),
    ReadingUnit.brl => CntFormat.brl(value),
    ReadingUnit.brlMn => CntFormat.brlCompact(value * 1e6),
    ReadingUnit.brlBn => CntFormat.brlCompact(value * 1e9),
    ReadingUnit.count ||
    ReadingUnit.squareMeters => CntFormat.decimal(value, decimals: 0),
  };

  Widget cell(Security asset, {bool mobile = false}) {
    final value = read(asset);
    final known = value != null && value.isFinite;
    return ExploreValue(
      label: label,
      value: known && this != change ? _text(value, asset) : null,
      showLabel: mobile && this != price,
      child: known && this == change ? CntDelta(value) : null,
    );
  }
}

/// Um dado de mercado, sempre público. Sem valor, o travessão.
class ExploreValue extends StatelessWidget {
  const ExploreValue({
    super.key,
    required this.label,
    required this.value,
    this.showLabel = false,
    this.child,
  });

  final String label;
  final String? value;
  final bool showLabel;

  /// No lugar do texto, como a variação com seta.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final missing = value == null && child == null;
    final column = Column(
      crossAxisAlignment: showLabel
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      spacing: CntSpace.x0_5,
      children: [
        if (showLabel) Text(label, style: t.caption),
        child ??
            (missing
                ? CntTooltip(
                    message: 'Indicador indisponível',
                    excludeFromSemantics: true,
                    child: Text(
                      CntFormat.missing,
                      style: t.body.copyWith(color: context.cnt.textSecondary),
                    ),
                  )
                : Text(
                    value!,
                    textAlign: showLabel ? TextAlign.start : TextAlign.end,
                    style: t.bodyStrong,
                  )),
      ],
    );
    if (child != null) return MergeSemantics(child: column);
    return Semantics(
      label: '$label, ${value ?? 'indisponível'}',
      excludeSemantics: true,
      child: column,
    );
  }
}
