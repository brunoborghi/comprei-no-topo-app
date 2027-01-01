import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_frame.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/insight_number.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/what_if_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/what_if_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/insight_skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Os mesmos aportes e retiradas em outro rendimento: duas linhas e a diferença.
class WhatIfTab extends StatelessWidget {
  const WhatIfTab(
    this.view, {
    super.key,
    required this.onSelect,
    this.selected,
  });

  final WhatIfView view;

  /// Nulo, ou fora da lista, vale o primeiro.
  final WhatIfId? selected;
  final ValueChanged<WhatIfId> onSelect;

  @override
  Widget build(BuildContext context) {
    final scenario =
        view.scenarios.where((item) => item.id == selected).firstOrNull ??
        view.scenarios.first;
    final c = context.cnt, months = scenario.months;
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final lead = WhatIfCopy.lead(
      scenario,
      playful: CntVoice.of(context).playful,
    );
    return insightStack(spacing: context.cntDensity.sectionGap, [
      CntLeadLine(lead),
      CntMetric.hero(
        label: WhatIfCopy.difference(scenario.id),
        value: Text(insightSignedPct(scenario.differencePct)),
        caption: Text(WhatIfCopy.since(scenario)),
      ),
      CntSectionCard(
        title: WhatIfCopy.chart,
        action: view.scenarios.length < 2
            ? null
            : CntSegmentedTabs<WhatIfId>(
                items: [
                  for (final item in view.scenarios)
                    (id: item.id, label: WhatIfCopy.tab(item.id)),
                ],
                selected: scenario.id,
                onChanged: onSelect,
              ),
        footer: CntReadingWidth(
          child: Text(
            WhatIfCopy.method,
            style: context.cntText.caption.copyWith(color: c.textSecondary),
          ),
        ),
        child: CntChartFrame(
          title: WhatIfCopy.chart,
          // A frase já abre a aba: aqui ela serve só ao leitor de tela.
          readout: lead,
          showReadout: false,
          labels: [for (final item in months) CntFormat.month(item.month)],
          series: [
            CntSeries(
              WhatIfCopy.portfolio,
              c.primary,
              (i) => months[i].portfolioBrl,
              legendLabel: 'Carteira',
            ),
            CntSeries(
              WhatIfCopy.series(scenario.id),
              c.textSecondary,
              (i) => months[i].scenarioBrl,
              dash: CntChartTheme.investedDash,
              legendLabel: WhatIfCopy.tab(scenario.id),
            ),
          ],
          axisPrefix: r'R$ ',
          masked: masked,
          format: CntFormat.brl,
        ),
      ),
    ]);
  }
}
