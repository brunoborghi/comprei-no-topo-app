import 'dart:async';

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A Travessia de verdade, aberta em [tab], com o arranjo dado.
class CntArrangedJourney extends StatelessWidget {
  const CntArrangedJourney(
    this.tab, {
    super.key,
    required this.size,
    this.order,
    this.spans = const {},
    this.hidden = const {},
    this.side,
    this.tabs,
    this.arranging = false,
  });

  final JourneyTab tab;
  final Size size;
  final List<String>? order;
  final Map<String, CntSpan> spans;
  final Set<String> hidden;
  final Set<String>? side;
  final List<JourneyTab>? tabs;
  final bool arranging;

  @override
  Widget build(BuildContext context) => StoryStage(
    size: size,
    child: ArrangedPage(
      arranging: arranging,
      layouts: {
        journeySurface(tab).id: ScreenLayout(
          order:
              order ?? [for (final spec in journeySurface(tab).specs) spec.id],
          spans: spans,
          hidden: hidden,
          side: side,
        ),
        if (tabs case final tabs?)
          journeyTabOrder.id: ScreenLayout(
            order: [for (final tab in tabs) tab.id],
          ),
      },
      child: CatalogJourneyPage(tab: tab),
    ),
  );
}

const _income = JourneyTab.income, _habits = JourneyTab.habits;

/// Histórias do modo Organizar da Travessia.
final journeyArrangeStories = <CatalogStory>[
  CatalogStory(
    'CntArrangedJourney',
    StoryFamily.surface,
    'Travessia organizada: os blocos de cada aba nas larguras permitidas.\n'
        'O alto da página, as aberturas e as listas não se movem.',
    (_) => const [
      (
        'Renda: dois terços e um terço · 1920 px',
        CntArrangedJourney(
          _income,
          size: Size(1920, 1000),
          spans: {
            JourneyBlock.stairs: CntSpan.twoThirds,
            JourneyBlock.snowball: CntSpan.third,
          },
        ),
      ),
      (
        'Renda: meia, na ordem inversa · 2560 px',
        CntArrangedJourney(
          _income,
          size: Size(2560, 1000),
          order: [JourneyBlock.snowball, JourneyBlock.stairs],
          spans: {
            JourneyBlock.stairs: CntSpan.half,
            JourneyBlock.snowball: CntSpan.half,
          },
        ),
      ),
      (
        'Renda: inteira, na ordem inversa · 390 px',
        CntArrangedJourney(
          _income,
          size: Size(390, 1900),
          order: [JourneyBlock.snowball, JourneyBlock.stairs],
        ),
      ),
      (
        'Hábitos: dois terços e um terço, sem a coluna lateral · 1920 px',
        CntArrangedJourney(
          _habits,
          size: Size(1920, 1100),
          side: {},
          spans: {
            JourneyBlock.constancy: CntSpan.twoThirds,
            JourneyBlock.closing: CntSpan.third,
          },
        ),
      ),
      (
        'Hábitos: meia, com a coluna lateral · 1920 px',
        CntArrangedJourney(
          _habits,
          size: Size(1920, 1150),
          spans: {
            JourneyBlock.constancy: CntSpan.half,
            JourneyBlock.closing: CntSpan.half,
          },
        ),
      ),
      (
        'Hábitos: um terço e dois terços, com a constância inteira · 1920 px',
        CntArrangedJourney(
          _habits,
          size: Size(1920, 1150),
          order: [
            JourneyBlock.streaks,
            JourneyBlock.closing,
            JourneyBlock.constancy,
          ],
          side: {},
          spans: {
            JourneyBlock.streaks: CntSpan.third,
            JourneyBlock.closing: CntSpan.twoThirds,
          },
        ),
      ),
      (
        'Linha sem o gráfico, com Retrospectiva em primeiro · 1440 px',
        CntArrangedJourney(
          JourneyTab.line,
          size: Size(1440, 1000),
          hidden: {JourneyBlock.chart},
          tabs: [
            JourneyTab.retrospective,
            JourneyTab.line,
            JourneyTab.tops,
            JourneyTab.income,
            JourneyTab.habits,
          ],
        ),
      ),
      (
        'Modo Organizar em Hábitos · 1440 px',
        CntArrangedJourney(_habits, size: Size(1440, 1050), arranging: true),
      ),
      (
        'Modo Organizar em Retrospectiva · 390 px',
        CntArrangedJourney(
          JourneyTab.retrospective,
          size: Size(390, 1300),
          arranging: true,
        ),
      ),
    ],
  ),
];

/// Uma página de verdade com o arranjo dado, nas duas formas. Com [arranging],
/// abre no modo Organizar.
class ArrangedPage extends StatefulWidget {
  const ArrangedPage({
    super.key,
    required this.layouts,
    this.arranging = false,
    required this.child,
  });

  final Map<String, ScreenLayout> layouts;
  final bool arranging;
  final Widget child;

  @override
  State<ArrangedPage> createState() => _ArrangedPageState();
}

class _ArrangedPageState extends State<ArrangedPage> {
  final _hub = ArrangeHub();
  late final _layouts = LayoutCubit(
    CatalogLayouts(
      LayoutDocument(
        forms: {for (final form in CntLayoutForm.values) form: widget.layouts},
      ),
    ),
  );
  StreamSubscription<Object?>? _opening;

  @override
  void initState() {
    super.initState();
    if (!widget.arranging) return;
    // A tela se apresenta no primeiro quadro.
    _opening = _hub.stream.listen((state) {
      if (state.host case final host?) {
        _opening?.cancel();
        host.start();
      }
    });
  }

  @override
  void dispose() {
    _opening?.cancel();
    _hub.close();
    _layouts.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _hub),
      BlocProvider.value(value: _layouts),
    ],
    child: widget.child,
  );
}
