import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_allocation_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_drift_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_meter.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_month_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_range_bar.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

/// Os gráficos usam a superfície do card no contorno das marcas.
Widget _card(Widget child) => CntCardSurface(child: child);

const _parts = [
  CntAllocationPart(label: 'FIIs', value: 51576, target: 25),
  CntAllocationPart(label: 'Ações BR', value: 77364, target: 45),
  CntAllocationPart(label: 'Stocks EUA', value: 34998, target: 15),
  CntAllocationPart(label: 'Renda Fixa', value: 19172, target: 15),
  CntAllocationPart(label: 'Cripto', value: 1103, target: 0),
];

const _drift = [
  CntDriftItem(label: 'Ações BR', current: 42, target: 45, suggestion: 1850),
  CntDriftItem(label: 'FIIs', current: 28, target: 25, suggestion: 0),
  CntDriftItem(label: 'Stocks EUA', current: 19, target: 15, suggestion: 0),
  CntDriftItem(
    label: 'Renda Fixa',
    current: 10.4,
    target: 15,
    suggestion: 3150,
  ),
  CntDriftItem(label: 'Cripto', current: .6, target: 0, suggestion: 0),
];

const _bands = <CntMeterBand>[
  (label: 'Concentrada', end: 40),
  (label: 'Equilibrada', end: 70),
  (label: 'Diversificada', end: 100),
];

final chartNewAStories = <CatalogStory>[
  CatalogStory(
    'CntAllocationBar',
    StoryFamily.charts,
    'A alocação por classe numa barra de 100%, com a lista embaixo.\n'
        'No celular fica no lugar da rosca. A ordem das classes é fixa.',
    (_) => [
      ('Normal', _card(const CntAllocationBar(parts: _parts))),
      (
        'Com a meta, embaixo',
        _card(const CntAllocationBar.withTarget(parts: _parts)),
      ),
      (
        'Em linha, só com o percentual',
        _card(const CntAllocationBar(parts: _parts, compact: true)),
      ),
      (
        'Em linha, no celular',
        StoryPhone(_card(const CntAllocationBar(parts: _parts, compact: true))),
      ),
      (
        'Classe escolhida',
        _card(
          StoryValue<String?>(
            'FIIs',
            (value, set) => CntAllocationBar(
              parts: _parts,
              selected: value,
              onSelected: set,
            ),
          ),
        ),
      ),
      ('Uma classe', _card(CntAllocationBar(parts: _parts.take(1).toList()))),
      ('Sem dados', _card(const CntAllocationBar(parts: []))),
      ('Carregando', _card(const CntAllocationBar(parts: [], loading: true))),
    ],
    covers: ['CntChartItems', 'CntChartData'],
  ),
  CatalogStory(
    'CntDriftChart',
    StoryFamily.charts,
    'Desvio da meta em cada classe, do maior para o menor.\n'
        'Acima e abaixo não são ganho nem perda. A faixa é a margem aceita.\n'
        'As barras crescem da meta uma vez, ao montar. Os textos não se movem.',
    (_) => [
      ('Normal', _card(const CntDriftChart(items: _drift))),
      (
        'Com aporte sugerido',
        _card(const CntDriftChart.withSuggestion(items: _drift)),
      ),
      (
        'As três mais distantes, no celular',
        StoryPhone(
          _card(const CntDriftChart.withSuggestion(items: _drift, limit: 3)),
        ),
      ),
      ('Tudo na meta', _card(CntDriftChart(items: _drift.skip(4).toList()))),
      ('Sem metas', _card(const CntDriftChart(items: []))),
      ('Carregando', _card(const CntDriftChart(items: [], loading: true))),
    ],
  ),
  CatalogStory(
    'CntMeter',
    StoryFamily.charts,
    'Um valor numa escala conhecida, com faixas que têm nome.\n'
        'Sem faixas com significado, use CntProgress.',
    (_) => [
      (
        'Arco',
        _card(const CntMeter(62, label: 'Diversificação', bands: _bands)),
      ),
      (
        'Linear',
        _card(
          const CntMeter.linear(62, label: 'Diversificação', bands: _bands),
        ),
      ),
      (
        'Linear estreito e sem dado',
        storyRow([
          for (final value in [88.0, null])
            SizedBox(
              width: CntSize.sidebar,
              child: _card(
                CntMeter.linear(value, label: 'Diversificação', bands: _bands),
              ),
            ),
        ]),
      ),
      (
        'Arco sem dado',
        _card(const CntMeter(null, label: 'Diversificação', bands: _bands)),
      ),
      (
        'Carregando',
        _card(
          const CntMeter(
            null,
            label: 'Diversificação',
            bands: _bands,
            loading: true,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntRangeBar',
    StoryFamily.charts,
    'Onde o preço está entre o mínimo e o máximo de uma faixa.\n'
        'Referências, como o preço médio, entram como marcas.',
    (_) => [
      (
        'Faixa de 52 semanas com o preço médio',
        _card(
          const CntRangeBar(
            value: 34.2,
            min: 24.1,
            max: 38.86,
            minName: 'mínimo de 52 semanas',
            maxName: 'máximo de 52 semanas',
            marks: [CntRangeMark('Preço médio', 31.05, private: true)],
          ),
        ),
      ),
      (
        'Duas referências, uma fora da faixa',
        _card(
          const CntRangeBar(
            value: 34.2,
            min: 24.1,
            max: 38.86,
            marks: [
              CntRangeMark('Teto de Bazin', 29.4),
              CntRangeMark('Valor justo de Graham', 41.7),
            ],
          ),
        ),
      ),
      (
        'Dentro de uma linha',
        _card(
          const CntRangeBar(
            value: 189400,
            min: 120000,
            max: 189400,
            valueName: 'Patrimônio',
            maxName: 'topo',
            private: true,
            inline: true,
          ),
        ),
      ),
      ('Sem dado', _card(const CntRangeBar(value: 34.2, min: null, max: null))),
      (
        'Carregando',
        _card(
          const CntRangeBar(value: null, min: null, max: null, loading: true),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntMonthStrip',
    StoryFamily.charts,
    'Em que meses algo acontece: cheio quando houve, hachura no que falta receber.\n'
        'Dentro de uma linha, só as células, com a frase no tooltip.',
    (context) => [
      (
        'Pagos e a receber',
        _card(const CntMonthStrip(paid: {3, 6, 9}, expected: {12})),
      ),
      (
        'Na cor da classe, dentro de linhas',
        storyRow([
          for (final (label, months) in [
            ('Ações BR', {3, 6, 9, 12}),
            ('FIIs', {for (var m = 1; m <= 12; m++) m}),
          ])
            SizedBox(
              width: CntSpace.x16 * 2,
              child: CntMonthStrip(
                paid: months,
                color: context.cnt.assetClassColor(label),
                inline: true,
              ),
            ),
        ]),
      ),
      ('Sem pagamento', _card(const CntMonthStrip(paid: {}))),
      ('Carregando', _card(const CntMonthStrip(paid: {}, loading: true))),
    ],
  ),
];
