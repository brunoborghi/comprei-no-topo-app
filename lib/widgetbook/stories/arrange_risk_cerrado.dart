import 'dart:async';

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/risk_cerrado_surfaces.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Risco e metas com um arranjo próprio e, com [arranging], no modo Organizar.
class CntRiskLayout extends StatefulWidget {
  const CntRiskLayout({
    super.key,
    this.spans = const {},
    this.hidden = const {},
    this.kpis,
    this.openTargets = false,
    this.arranging = false,
  });

  final Map<String, CntSpan> spans;
  final Set<String> hidden;
  final List<String>? kpis;
  final bool openTargets, arranging;

  @override
  State<CntRiskLayout> createState() => _CntRiskLayoutState();
}

class _CntRiskLayoutState extends State<CntRiskLayout> {
  final _hub = ArrangeHub();
  late final _layouts = LayoutCubit(
    CatalogLayouts(
      LayoutDocument(
        forms: {
          for (final form in CntLayoutForm.values)
            form: {
              _surface.id: ScreenLayout(
                order: [for (final spec in _surface.specs) spec.id],
                spans: widget.spans,
                hidden: widget.hidden,
              ),
              if (widget.kpis case final order?)
                riskKpis.id: ScreenLayout(order: order),
            },
        },
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    if (!widget.arranging) return;
    unawaited(
      _hub.stream
          .firstWhere((state) => state.host != null)
          .then((state) => state.host!.start(), onError: (_) {}),
    );
  }

  @override
  void dispose() {
    _hub.close();
    _layouts.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<ArrangeHub>.value(value: _hub),
      BlocProvider<LayoutCubit>.value(value: _layouts),
    ],
    child: CatalogRiskPage(
      exposure: CatalogExposure.funds,
      openTargets: widget.openTargets,
    ),
  );
}

final _surface = riskSurface(RiskGrid.standard);

/// Os blocos no desktop, um depois do outro, com [first] e [second] alternadas.
Map<String, CntSpan> _alternate(CntSpan first, CntSpan second) {
  final spans = <String, CntSpan>{};
  for (final (i, spec) in _surface.specs.indexed) {
    final wanted = i.isEven ? first : second;
    spans[spec.id] = spec.allows(wanted)
        ? wanted
        : wanted == CntSpan.third
        ? CntSpan.half
        : CntSpan.full;
  }
  return spans;
}

Widget _desktop(double height, Widget child) =>
    StoryStage(size: Size(1600, height), child: child);

/// Histórias do modo Organizar desta área.
final riskCerradoArrangeStories = <CatalogStory>[
  CatalogStory(
    'CntRiskLayout',
    StoryFamily.surface,
    'Blocos de Risco e metas em cada largura permitida, a 1600 px.\n'
        'Um bloco sem espaço para a menor largura útil desce de linha.',
    (_) => [
      (
        'Terço, e meia onde terço não é permitido',
        _desktop(
          3400,
          CntRiskLayout(spans: _alternate(CntSpan.third, CntSpan.third)),
        ),
      ),
      (
        'Meia',
        _desktop(
          3400,
          CntRiskLayout(spans: _alternate(CntSpan.half, CntSpan.half)),
        ),
      ),
      (
        'Dois terços e terço',
        _desktop(
          4200,
          CntRiskLayout(spans: _alternate(CntSpan.twoThirds, CntSpan.third)),
        ),
      ),
      (
        'Terço e dois terços',
        _desktop(
          4200,
          CntRiskLayout(spans: _alternate(CntSpan.third, CntSpan.twoThirds)),
        ),
      ),
      (
        'Inteira, com os indicadores intercalados',
        _desktop(
          4400,
          CntRiskLayout(
            spans: _alternate(CntSpan.full, CntSpan.full),
            kpis: const [RiskKpi.beta, RiskKpi.sharpe, RiskKpi.volatility],
          ),
        ),
      ),
      (
        'Modo Organizar, com um bloco oculto',
        _desktop(
          2000,
          const CntRiskLayout(arranging: true, hidden: {RiskBlock.drift}),
        ),
      ),
      (
        'Modo Organizar na aba Metas',
        _desktop(600, const CntRiskLayout(arranging: true, openTargets: true)),
      ),
      (
        'Modo Organizar no celular',
        const StoryStage(
          size: Size(390, 844),
          child: CntRiskLayout(arranging: true),
        ),
      ),
    ],
  ),
];
