import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:material_ui/material_ui.dart';

/// O nome da página em cartaz e o resumo ao lado, ou abaixo no celular.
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
  Widget build(BuildContext context) {
    final t = context.cntText, scaler = CntTextStyles.displayScaler(context);
    Widget stat(String value, String label) => MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x1,
        children: [
          Text(value, textScaler: scaler, style: t.figure),
          Text(label, style: t.label),
        ],
      ),
    );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: CntSpace.x10,
      runSpacing: CntSpace.x5,
      children: [
        Semantics(
          header: true,
          child: Text('Travessia', textScaler: scaler, style: t.poster),
        ),
        if (months != null || pinCount != null)
          Wrap(
            spacing: CntSpace.x8,
            runSpacing: CntSpace.x3,
            children: [
              if (months case final months?)
                stat(_span(months), 'de travessia'),
              if (pinCount case final count?)
                stat('$count', count == 1 ? 'marco' : 'marcos'),
              if (overcome case final count? when count > 0)
                stat(
                  '$count',
                  count == 1 ? 'topo superado' : 'topos superados',
                ),
              if (streak case final months? when months > 0)
                stat(CntFormat.plural(months, 'mês', 'meses'), 'de constância'),
            ],
          ),
      ],
    );
  }
}
