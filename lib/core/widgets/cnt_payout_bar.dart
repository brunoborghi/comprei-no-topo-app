import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:material_ui/material_ui.dart';

/// Quanto do lucro virou provento. Dado público: nada some com os valores
/// ocultos.
class CntPayoutBar extends StatelessWidget {
  const CntPayoutBar({
    super.key,
    required this.dividendsPerShare,
    required this.earningsPerShare,
    this.origin,
    this.loading = false,
  });

  /// Os dois do mesmo período, como os últimos 12 meses.
  final double? dividendsPerShare, earningsPerShare;

  /// Sem número, o motivo aparece aqui.
  final CntOrigin? origin;

  /// Primeira carga.
  final bool loading;

  static const _label = 'Parte do lucro distribuída';

  @override
  Widget build(BuildContext context) {
    final earnings = earningsPerShare;
    final loss = earnings != null && earnings.isFinite && earnings < 0;
    final pct = payoutPct(dividendsPerShare, earnings);
    final given = origin;
    if (loading) return _metric(null, given);
    if (loss || pct == null) {
      final reason = loss
          ? 'Prejuízo no período'
          : 'Falta o lucro ou o provento por ação do período.';
      return _metric(
        const Text(CntFormat.missing, semanticsLabel: 'sem dado'),
        given == null
            ? CntOrigin(status: CntOriginStatus.unavailable, reason: reason)
            : given.missing(reason),
        caption: loss ? Text(reason) : null,
      );
    }
    // A conta segue o número mostrado: as duas partes somam 100.
    final paid = pct.round();
    final over = paid > 100;
    final c = context.cnt, t = context.cntText;
    final phrase = over
        ? 'Distribuiu $paid% do lucro, com reservas de anos anteriores ou caixa'
        : 'Distribuiu $paid% do lucro e reteve ${100 - paid}%';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        _metric(Text(CntFormat.percent(pct, decimals: 0)), given),
        Semantics(
          container: true,
          label: phrase,
          excludeSemantics: true,
          child: over
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CntSpace.x2,
                  children: [
                    // A marca é onde o lucro acaba.
                    CntProgress(1, label: _label, target: 100 / pct),
                    Text(phrase, style: t.label),
                  ],
                )
              : CntSplitBar(
                  private: false,
                  parts: [
                    CntSplitPart(
                      label: 'Distribuído',
                      value: paid.toDouble(),
                      color: c.primary,
                      text: CntFormat.percent(paid.toDouble(), decimals: 0),
                    ),
                    CntSplitPart(
                      label: 'Retido',
                      value: 100.0 - paid,
                      color: c.borderStrong,
                      text: CntFormat.percent(100.0 - paid, decimals: 0),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _metric(Widget? value, CntOrigin? origin, {Widget? caption}) =>
      origin == null
      ? CntMetric(label: _label, value: value, tone: CntCardTone.inset)
      : CntMetric.withProvenance(
          label: _label,
          value: value,
          origin: origin,
          caption: caption,
          tone: CntCardTone.inset,
        );
}
