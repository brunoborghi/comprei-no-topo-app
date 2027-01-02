import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_portfolio.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Como uma tela começa: o valor principal fora de card, os indicadores na mesma
/// linha quando cabem e o gráfico, de margem a margem.
class PrimeiraDobra extends StatelessWidget {
  const PrimeiraDobra({super.key});

  @override
  Widget build(BuildContext context) => CatalogShellPreview(
    body: CntPageScaffold(
      lead: const [_Lead()],
      body: [
        CntSectionCard(
          title: 'Evolução do patrimônio',
          child: CntSummitChart(
            data: showcaseMonthlyWealth,
            isMasked: context.watch<PrivacyCubit>().state,
          ),
        ),
      ],
    ),
  );
}

class _Lead extends StatelessWidget {
  const _Lead();

  @override
  Widget build(BuildContext context) {
    const value = CntMetric.hero(
      label: 'Patrimônio',
      value: CntAmount(428750),
      change: CntDelta(18.7),
      caption: Text('sobre R\$ 361.200 investidos'),
    );
    const strip = CntStatStrip(
      maxItemWidth: CntStatStrip.itemMax,
      children: [
        CntMetric(label: 'Investido', value: CntAmount(361200)),
        CntMetric(label: 'Resultado', value: CntAmount(67550)),
        CntMetric(label: 'Proventos em 12 meses', value: CntAmount(24180)),
      ],
    );
    final least = MediaQuery.textScalerOf(context).scale(_inlineWidth);
    return LayoutBuilder(
      builder: (_, box) => box.maxWidth < least
          ? const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x6,
              children: [value, strip],
            )
          : const Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: CntSpace.x12,
              children: [
                Expanded(child: value),
                Expanded(flex: 3, child: strip),
              ],
            ),
    );
  }

  /// Largura em que o valor e a faixa cabem lado a lado.
  static const _inlineWidth = 960.0;
}
