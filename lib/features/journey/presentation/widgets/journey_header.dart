import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:material_ui/material_ui.dart';

/// O nome da página em cartaz e o resumo dela.
class JourneyHeader extends StatelessWidget {
  const JourneyHeader({
    super.key,
    this.months,
    this.pinCount,
    this.overcome,
    this.streak,
  });

  /// Nulos, ficam fora: a história ainda não foi apurada.
  final int? months, pinCount;

  /// Topos superados e meses seguidos com aporte. Zero também fica fora.
  final int? overcome, streak;

  static String _span(int months) => [
    if (months >= 12) CntFormat.plural(months ~/ 12, 'ano', 'anos'),
    if (months % 12 > 0 || months < 12)
      CntFormat.plural(months % 12, 'mês', 'meses'),
  ].join(' e ');

  @override
  Widget build(BuildContext context) => JourneyLead(
    titleMax: CntPageScaffold.asideMax,
    title: Semantics(
      header: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomLeft,
        child: Text(
          'Travessia',
          textScaler: CntTextStyles.displayScaler(context),
          style: context.cntText.poster,
        ),
      ),
    ),
    stats: [
      if (months case final months?) ('Tempo de travessia', _span(months)),
      if (pinCount case final count?) ('Marcos', '$count'),
      if (overcome case final count? when count > 0)
        ('Topos superados', '$count'),
      if (streak case final months? when months > 0)
        ('Constância', CntFormat.plural(months, 'mês', 'meses')),
    ],
  );
}

/// Um título em cartaz e os números dele. Lado a lado quando os dois cabem, com
/// os números logo depois do título. Senão, abaixo.
class JourneyLead extends StatelessWidget {
  const JourneyLead({
    super.key,
    required this.title,
    required this.titleMax,
    required this.stats,
  });

  final Widget title;

  /// Limite do título ao lado dos números. Sozinho na linha, usa a área toda.
  final double titleMax;

  /// Rótulo e valor. Vazio, só o título.
  final List<(String label, String value)> stats;

  static const _statMin = 160.0;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final most = scaler.scale(titleMax);
    if (stats.isEmpty) {
      return Align(alignment: Alignment.topLeft, heightFactor: 1, child: title);
    }
    final strip = CntStatStrip(
      minItemWidth: _statMin,
      maxItemWidth: CntStatStrip.itemMax,
      children: [
        for (final (label, value) in stats)
          MergeSemantics(
            child: CntMetric(label: label, value: Text(value)),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (_, box) =>
          box.maxWidth >=
              most + CntSpace.x12 + scaler.scale(_statMin) * stats.length
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: CntSpace.x12,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: most),
                  child: title,
                ),
                Expanded(child: strip),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x5,
              children: [title, strip],
            ),
    );
  }
}
