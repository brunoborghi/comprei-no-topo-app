import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_mini_bars.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_month_dots.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_timeline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _income = <double?>[
  150, 170, 190, 210, 413, 205, 215, 230, 228, 240, 236, 243, //
];

const _entries = [
  CntJourneyEntry(
    group: CntJourneyGroup.habits,
    title: '24 meses seguidos com aporte',
    date: '30 nov',
    detail: 'Desde dezembro de 2024',
  ),
  CntJourneyEntry(
    group: CntJourneyGroup.tops,
    title: '3 meses seguidos de novo topo',
    date: '31 out',
    detail: 'Agosto a outubro',
  ),
  CntJourneyEntry(
    group: CntJourneyGroup.marks,
    title: 'Mês recorde de proventos',
    date: '31 mai',
    amount: 412.8,
    detail: 'recebidos em maio',
  ),
];

const _single = [
  CntJourneyEntry(
    group: CntJourneyGroup.tops,
    title: 'Novo topo do patrimônio',
    date: '31 dez',
    detail: 'O ano terminou no ponto mais alto',
  ),
];

const _first = [
  CntJourneyEntry(
    group: CntJourneyGroup.marks,
    title: 'Primeira compra',
    date: '15 mar',
    detail: 'ITSA4',
  ),
];

/// A linha do tempo é um sliver.
Widget _timeline(List<CntJourneyYearGroup> years, {String? empty}) =>
    CustomScrollView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      slivers: [CntJourneyTimeline(years, empty: empty)],
    );

Widget _stage(List<CntStorySlide> slides) => StoryValue<int>(
  0,
  (index, set) => CntStoryStage(
    slides: slides,
    index: index,
    onChanged: set,
    watermark: '2026',
  ),
);

const _dots = CntStorySlide(
  label: 'Aportes',
  value: '11 de 12',
  note: 'Um mês sem aporte, em agosto.',
  spoken: 'Em 2026 você aportou em 11 de 12 meses.',
  graphic: CntMonthDots(
    months: {1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12},
    label: 'Aporte em todos os meses, menos agosto',
  ),
);
const _money = CntStorySlide.money(
  label: 'Proventos do ano',
  amount: 2730,
  note: 'Maio foi o melhor mês.',
  spoken: 'Maio foi o melhor mês de proventos.',
  graphic: CntMiniBars(values: _income, label: 'Proventos por mês'),
);
const _plain = CntStorySlide(
  label: 'Crescimento dos proventos',
  value: '+38%',
  note: 'Sobre o que você recebeu em 2025.',
  spoken: 'Seus proventos cresceram 38% sobre 2025.',
);

final journeyStories = <CatalogStory>[
  CatalogStory(
    'CntJourneyPin',
    StoryFamily.charts,
    'Um mês com marco sobre a linha. O glifo diz o grupo, e não só a cor.\n'
        'Alterne as duas alturas de haste em meses vizinhos.',
    (_) => [
      (
        'Topos, marcos e hábitos',
        storyRow([
          for (final group in CntJourneyGroup.values) CntJourneyPin(group),
        ]),
      ),
      (
        'Mais de um marco, haste longa',
        storyRow(const [
          CntJourneyPin(CntJourneyGroup.marks, count: 2),
          CntJourneyPin(
            CntJourneyGroup.tops,
            count: 12,
            stem: CntJourneyPin.stemLong,
          ),
        ]),
      ),
      (
        'Selecionado',
        storyRow([
          for (final group in CntJourneyGroup.values)
            CntJourneyPin(group, selected: true),
          const CntJourneyPin(CntJourneyGroup.marks, selected: true, count: 2),
        ]),
      ),
      (
        'Pequeno',
        storyRow([
          for (final group in CntJourneyGroup.values)
            CntJourneyPin(group, small: true, stem: CntSpace.x4),
        ]),
      ),
      (
        'Só a cabeça',
        storyRow([
          for (final group in CntJourneyGroup.values) CntJourneyHead(group),
        ]),
      ),
    ],
    covers: const ['CntJourneyHead'],
  ),
  CatalogStory(
    'CntJourneyTimeline',
    StoryFamily.data,
    'A história por ano, do mais recente ao mais antigo. É um sliver.\n'
        'O dinheiro some com os valores ocultos. Data, contagem e ticker ficam.',
    (_) => [
      (
        'Com o ano em cartaz',
        _timeline(const [
          (year: 2026, title: null, entries: _entries),
          (year: 2025, title: null, entries: _single),
          (year: 2023, title: null, entries: _first),
        ]),
      ),
      (
        'Com título de seção',
        _timeline(const [
          (year: 2026, title: 'Marcos de 2026', entries: _entries),
        ]),
      ),
      (
        'Ano sem marcos',
        _timeline(const [
          (year: 2024, title: 'Marcos de 2024', entries: []),
        ], empty: 'Nenhum marco neste ano'),
      ),
      (
        'No celular',
        StoryPhone(
          _timeline(const [(year: 2026, title: null, entries: _entries)]),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntStoryStage',
    StoryFamily.surface,
    'Um número por vez, em cartaz. Não avança sozinho.\n'
        'O número longo encolhe até caber. A altura é a da maior tela.',
    (_) => [
      ('Com pontos', _stage(const [_dots, _money, _plain])),
      ('Dinheiro, com barras', _stage(const [_money, _dots, _plain])),
      ('Só o número', _stage(const [_plain])),
      ('No celular', StoryPhone(_stage(const [_dots, _money, _plain]))),
    ],
  ),
  CatalogStory(
    'CntMonthDots',
    StoryFamily.charts,
    'Em quantos meses do ano algo aconteceu. Só contagem.\n'
        'Para ler mês a mês, com ajuda e tabela, use CntMonthStrip.',
    (_) => [
      (
        'Seis meses',
        const CntMonthDots(months: {2, 3, 4, 8, 9, 10}, label: 'Seis meses'),
      ),
      (
        'Ano em curso, até setembro',
        const CntMonthDots(
          months: {1, 2, 3, 5, 6, 8, 9},
          through: 9,
          label: 'Sete de nove meses',
        ),
      ),
      (
        'Últimos doze meses, até novembro',
        const CntMonthDots(
          months: {1, 2, 3, 4, 5, 6, 7, 9, 10, 11},
          unknown: {12},
          endsAt: 11,
          label: 'Dez de onze meses',
        ),
      ),
      ('Nenhum', const CntMonthDots(months: {}, label: 'Nenhum mês')),
    ],
  ),
  CatalogStory(
    'CntMiniBars',
    StoryFamily.charts,
    'A forma do ano em doze barras, com a maior no acento. Sem eixo nem valor.\n'
        'Os valores vão no rótulo do leitor de tela, que some quando ocultos.',
    (_) => [
      ('Ano completo', const CntMiniBars(values: _income, label: 'Proventos')),
      (
        'Últimos doze meses, até novembro',
        const CntMiniBars(
          values: _income,
          endsAt: 11,
          label: 'Proventos dos últimos doze meses',
        ),
      ),
      (
        'Meses sem dado e mês zerado',
        const CntMiniBars(
          values: [
            null, null, 40, 0, 65, 80, 72, 90, null, null, null, null, //
          ],
          label: 'Proventos de março a agosto',
        ),
      ),
      (
        'Sem valores',
        CntMiniBars(values: List.filled(12, null), label: 'Sem proventos'),
      ),
    ],
  ),
];
