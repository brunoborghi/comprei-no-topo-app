import 'package:comprei_no_topo_app/features/insights/domain/services/what_if_service.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/what_if_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/what_if_view.dart';
import 'package:comprei_no_topo_app/widgetbook/insights_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Três anos de aportes, com uma retirada. Os cenários saem do mesmo cálculo do app. O Ibovespa não tem o mês em andamento.
WhatIfView _view({String? missing, bool ibov = true}) {
  const keys = 36;
  String key(int i) => '${2024 + i ~/ 12}-${'${i % 12 + 1}'.padLeft(2, '0')}';
  double added(int i) => i == 20
      ? -6000
      : i % 6 == 4
      ? 0
      : 1500.0 + i * 20;
  var wealth = 0.0;
  return WhatIfView(
    WhatIfService.scenarios(
      [
        for (var i = 0; i < keys; i++)
          (
            month: key(i),
            label: key(i),
            date: null,
            wealth: wealth = wealth * (1 + (i % 5 - 1.6) / 100) + added(i),
            invested: null,
            contribution: null,
          ),
      ],
      flows: {for (var i = 0; i < keys; i++) key(i): added(i)},
      cdi: {
        for (var i = 0; i < keys; i++)
          if (key(i) != missing) key(i): .85 + i * .01,
      },
      ibov: {
        if (ibov)
          for (var i = 0; i < keys - 1; i++)
            if (key(i) != missing) key(i): (i % 7 - 2.8) * 1.9,
      },
    ),
  );
}

final _full = _view();
final _gap = _view(missing: '2025-06');
final _noIndex = _view(ibov: false);

/// Bússola, aba E se.
const bussolaESeScreens = <ScreenStory>[
  ScreenStory('Bússola · E se', [
    ScreenState('Pronto', _ready),
    ScreenState('Índice incompleto', _partialIndex),
    ScreenState('Sem o Ibovespa', _cdiOnly),
    ScreenState('Carregando', _loading),
    ScreenState('Sem aportes', _empty),
    ScreenState('Histórico parcial', _partial),
    ScreenState('Falha', _failure),
    ScreenState('Dado antigo', _stale),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaESeScreens_ready'),
  InsightTab.eSe,
  whatIf: _full,
);
Widget _partialIndex(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaESeScreens_partialIndex'),
  InsightTab.eSe,
  whatIf: _gap,
);
Widget _cdiOnly(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaESeScreens_cdiOnly'),
  InsightTab.eSe,
  whatIf: _noIndex,
  missing: WhatIfCopy.ibovMissing,
  read: CatalogCompassRead.stale,
);
Widget _loading(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_loading'),
  InsightTab.eSe,
  read: CatalogCompassRead.loading,
);
Widget _empty(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_empty'),
  InsightTab.eSe,
  read: CatalogCompassRead.empty,
);
Widget _partial(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_partial'),
  InsightTab.eSe,
  read: CatalogCompassRead.partial,
);
Widget _failure(BuildContext _) => const CatalogCompassPage(
  key: ValueKey('bussolaESeScreens_failure'),
  InsightTab.eSe,
  read: CatalogCompassRead.failure,
);
Widget _stale(BuildContext _) => CatalogCompassPage(
  key: const ValueKey('bussolaESeScreens_stale'),
  InsightTab.eSe,
  whatIf: _full,
  read: CatalogCompassRead.stale,
);
