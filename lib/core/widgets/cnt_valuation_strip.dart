import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:material_ui/material_ui.dart';

/// Quanto custa a empresa ou o fundo. Sem cor: o produto não diz se um múltiplo
/// é bom ou ruim. São dados públicos, que não somem com os valores ocultos.
class CntValuationStrip extends StatelessWidget {
  const CntValuationStrip({
    super.key,
    required this.priceEarnings,
    required this.priceBook,
    required this.evEbitda,
    required this.dividendYieldPct,
    required this.marketCap,
    this.loss = false,
    this.currency = CntCurrency.brl,
    required this.origin,
    this.origins = const {},
    this.freshness,
    this.loading = false,
  }) : vacancyPct = null,
       ffoYieldPct = null,
       _fund = false;

  /// Fundo imobiliário.
  const CntValuationStrip.fund({
    super.key,
    required this.priceBook,
    required this.vacancyPct,
    required this.ffoYieldPct,
    required this.dividendYieldPct,
    required this.origin,
    this.origins = const {},
    this.freshness,
    this.loading = false,
  }) : priceEarnings = null,
       evEbitda = null,
       marketCap = null,
       loss = false,
       currency = CntCurrency.brl,
       _fund = true;

  final double? priceEarnings, priceBook, evEbitda;

  /// Em porcento.
  final double? dividendYieldPct, vacancyPct, ffoYieldPct;

  /// Em reais, ou em [currency].
  final double? marketCap;

  /// Prejuízo em 12 meses, quando a fonte manda o P/L vazio. P/L negativo já
  /// conta como prejuízo.
  final bool loss;
  final CntCurrency currency;

  /// De onde vêm os números que não estão em [origins].
  final CntOrigin origin;
  final Map<CntTerm, CntOrigin> origins;

  /// Um `CntFreshness` com a data da coleta.
  final Widget? freshness;

  /// Os rótulos já aparecem.
  final bool loading;
  final bool _fund;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x3,
    children: [
      CntStatStrip(
        minItemWidth: 140,
        children: _fund
            ? [
                _multiple(CntTerm.precoPatrimonio, priceBook, _noEquity),
                _rate(CntTerm.vacancia, vacancyPct),
                _rate(CntTerm.rendimentoFfo, ffoYieldPct),
                _rate(CntTerm.rendimento12m, dividendYieldPct),
              ]
            : [
                _multiple(
                  CntTerm.precoLucro,
                  loss ? -1 : priceEarnings,
                  'Prejuízo nos últimos 12 meses',
                ),
                _multiple(CntTerm.precoPatrimonio, priceBook, _noEquity),
                _multiple(
                  CntTerm.valorSobreEbitda,
                  evEbitda,
                  'EBITDA ou valor da empresa negativo',
                ),
                _rate(CntTerm.rendimento12m, dividendYieldPct),
                _metric(
                  CntTerm.valorMercado,
                  _finite(marketCap),
                  (value) => CntAmount(
                    value,
                    currency: currency,
                    compact: true,
                    masked: false,
                  ),
                ),
              ],
      ),
      ?freshness,
    ],
  );

  static const _noEquity = 'Patrimônio líquido negativo';

  static double? _finite(double? value) =>
      value?.isFinite == true ? value : null;

  /// Múltiplo negativo não se compara com nada: vira travessão com o motivo.
  Widget _multiple(CntTerm term, double? value, String negative) {
    // Zero é como algumas fontes escrevem "sem dado".
    final known = value == 0 ? null : _finite(value);
    return known != null && known < 0
        ? _metric(term, null, null, reason: negative)
        : _metric(
            term,
            known,
            (value) => Text(CntFormat.multiple(value, decimals: 1)),
          );
  }

  Widget _rate(CntTerm term, double? value) => _metric(
    term,
    _finite(value),
    (value) => Text(CntFormat.percent(value, decimals: 1)),
  );

  Widget _metric(
    CntTerm term,
    double? value,
    Widget Function(double value)? show, {
    String? reason,
  }) {
    if (loading) return CntMetric(term: term, value: null);
    final from = origins[term] ?? origin;
    return CntMetric.withProvenance(
      term: term,
      value: value == null ? const Text(CntFormat.missing) : show!(value),
      origin: value != null
          ? from
          : from.missing(reason ?? 'A fonte não informou este número.'),
      caption: reason == null ? null : Text(reason),
    );
  }
}
