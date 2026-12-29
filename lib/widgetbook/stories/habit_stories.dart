import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_rail.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

/// Um ano por texto: "a" aporte, "f" folga, "s" sem aporte e "n" fora do
/// histórico.
List<CntRingYear> _years(int first, List<String> rows) => [
  for (final (i, row) in rows.indexed)
    CntRingYear(first + i, [
      for (final month in row.split(''))
        switch (month) {
          'a' => CntRingMonth.contribution,
          'f' => CntRingMonth.grace,
          's' => CntRingMonth.missed,
          _ => CntRingMonth.outside,
        },
    ]),
];

const _four = ['nnaasaaassaa', 'aaaassaaaasa', 'aaaaaaafaaaa', 'aaaaaaaaaaaa'];
const _eight = [
  'nnnnnnaassaa',
  'assaaassasaa',
  'aassaaaaaass',
  'aaasaaaassaa',
  ..._four,
];

Widget _rings(
  int first,
  List<String> rows,
  int streak, {
  CntYearRingsView? view,
}) => CntCardSurface(
  child: CntYearRings(
    years: _years(first, rows),
    streak: streak,
    streakLabel: 'meses',
    view: view,
  ),
);

Widget _rail(List<CntStepState> states) => CntCardSurface(
  child: CntStepRail(
    steps: [
      for (final (i, label) in const [
        'Proventos',
        'Aporte',
        'Alocação',
        'Imposto',
      ].indexed)
        CntRailStep(label, states[i]),
    ],
  ),
);

const _none = [
  CntStepState.pending,
  CntStepState.pending,
  CntStepState.pending,
  CntStepState.pending,
];
const _some = [
  CntStepState.done,
  CntStepState.done,
  CntStepState.current,
  CntStepState.pending,
];
const _all = [
  CntStepState.done,
  CntStepState.done,
  CntStepState.done,
  CntStepState.done,
];

final habitStories = <CatalogStory>[
  CatalogStory(
    'CntYearRings',
    StoryFamily.charts,
    'Em que meses houve aporte: um anel por ano, o mais antigo no centro.\n'
        'Não mostra valor. Em tela estreita ou texto ampliado, abre em lista.',
    (_) => [
      ('Quatro anos', _rings(2023, _four, 25)),
      ('Um ano', _rings(2026, const ['nnasaaaaaaaa'], 8)),
      (
        'Seis anos, só os quatro mais recentes',
        _rings(2021, _eight.sublist(2), 25),
      ),
      ('Oito anos, só os quatro mais recentes', _rings(2019, _eight, 25)),
      (
        'Ano corrente incompleto',
        _rings(2024, const [
          'aaaassaaaasa',
          'aaaaaaafaaaa',
          'aaaaannnnnnn',
        ], 17),
      ),
      ('Lista', _rings(2023, _four, 25, view: CntYearRingsView.list)),
      ('Lista com oito anos, no celular', StoryPhone(_rings(2019, _eight, 25))),
      (
        'Anéis, no celular',
        StoryPhone(_rings(2023, _four, 25, view: CntYearRingsView.rings)),
      ),
    ],
  ),
  CatalogStory(
    'CntStepRail',
    StoryFamily.navigation,
    'O roteiro inteiro de relance, com o estado de cada passo.\n'
        'Para passos com conteúdo dentro, use CntStepHeading.',
    (_) => [
      ('Nenhum concluído', _rail(_none)),
      ('Alguns concluídos', _rail(_some)),
      ('Todos concluídos', _rail(_all)),
      ('Celular', StoryPhone(_rail(_some))),
      (
        'Rótulos longos, no celular',
        StoryPhone(
          const CntCardSurface(
            child: CntStepRail(
              steps: [
                CntRailStep('Proventos do mês', CntStepState.done),
                CntRailStep('Aporte feito', CntStepState.current),
                CntRailStep('Metas por classe', CntStepState.pending),
                CntRailStep('Imposto a pagar', CntStepState.pending),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
];
