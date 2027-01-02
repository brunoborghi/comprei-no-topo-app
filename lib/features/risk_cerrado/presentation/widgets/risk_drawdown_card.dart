import 'package:comprei_no_topo_app/core/copy/cnt_readings.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/risk_drawdown_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A maior queda: a frase e, quando o patrimônio mensal acompanha a queda, a
/// linha dele com o topo, o nível tracejado e o vão.
class RiskDrawdownCard extends StatelessWidget {
  const RiskDrawdownCard(this.view, {super.key, this.plotHeight});

  static const _peakLabel = 'Maior patrimônio do período';

  final RiskDrawdownView view;

  /// Com ela, sobram a frase e o desenho, nessa altura: sem leitura, botões nem
  /// a nota de baixo.
  final double? plotHeight;

  @override
  Widget build(BuildContext context) {
    final RiskDrawdownView(:points, :peak) = view;
    return CntSectionCard(
      title: CntTerm.quedaMaxima.label,
      subtitle: view.dates,
      // O selo e a ajuda cabem ao lado do título no celular.
      minInlineWidth: 240,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: CntSpace.x2,
        children: [
          if (view.estimated) CntBadge.status(CntStatus.estimated),
          const CntTermHelpButton(CntTerm.quedaMaxima, beside: false),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [
          CntReadoutText(view.sentence),
          if (peak != null) ...[
            // A frase já está acima: o gráfico não a repete nem traz outro
            // percentual, que o saldo mensal mediria diferente.
            CntReadings(
              shown: false,
              child: SizedBox(
                height: plotHeight,
                child: CntSummitChart(
                  data: points,
                  isMasked: context.select<PrivacyCubit, bool>(
                    (cubit) => cubit.state,
                  ),
                  readout: CntReadout.none,
                  gap: CntSummitGap.never,
                  pins: [
                    CntSummitPin(
                      peak,
                      nearTop: true,
                      spoken: _peakLabel,
                      label: (context) =>
                          Text(_peakLabel, style: context.cntText.caption),
                    ),
                  ],
                ),
              ),
            ),
            if (plotHeight == null)
              Text(
                'Linha pelo saldo de fim de mês, com aportes e retiradas',
                style: CntMetric.captionStyle(context),
              ),
          ],
        ],
      ),
    );
  }
}
