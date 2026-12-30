import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_purchase_label.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_history.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _below = <double?>[
  98.2, 104.6, 111.3, 108.7, 119.4, 131.8, //
  139.2, 151.6, 168.9, 189.4, 172.5, 184.3,
];
const _above = <double?>[
  98.2, 104.6, 111.3, 108.7, 119.4, 131.8, //
  139.2, 151.6, 168.9, 172.4, 170.1, 189.4,
];

/// Milhares por mês de 2025. As datas passam pelo relógio de quem monta: a
/// frase conta os dias até hoje, e uma imagem não pode mudar de um dia para o
/// outro. Por isso os exemplos abaixo do topo não têm data.
List<WealthPoint> _wealth(
  List<double?> values, {
  bool dated = false,
  bool contributions = false,
}) => [
  for (final (i, value) in values.indexed)
    WealthPoint(
      label: '${'${i + 1}'.padLeft(2, '0')}/2025',
      date: dated ? DateTime(2025, i + 2, 0) : null,
      wealth: value == null ? null : value * 1000,
      invested: 95000 + (i ~/ 3) * 14000,
      contribution: contributions && i % 3 == 0 && i > 0 ? 14000 : null,
    ),
];

/// Noventa dias com o topo no meio de um mês, um dia ajustado e o fim estimado,
/// montados como a Visão geral os mostra.
Widget _daily({required bool masked}) {
  final daily = OverviewDaily.of(
    WealthDailySeries(
      days: [
        for (var i = 0; i < 90; i++)
          WealthDay(
            date: DateTime(2025, 8, 1 + i),
            balanceBrl: i <= 45 ? 150000 + i * 900 : 190500 - (i - 45) * 420,
            netFlowBrl: i == 30 ? 8000 : 0,
            adjusted: i == 20,
            estimated: i >= 75,
          ),
      ],
    ),
    masked: masked,
  );
  return CntSummitChart(
    isMasked: masked,
    showContributions: true,
    data: daily.points,
    pins: daily.pins,
    readout: daily.readout,
    investedLabel: OverviewDaily.investedLabel,
    gainOver: OverviewDaily.gainOver,
  );
}

CntSummitPin _pin(int index, CntPurchaseLabel label) => CntSummitPin(
  index,
  nearTop: label.nearTop,
  spoken: label.spoken(masked: false),
  label: (_) => label,
);

final _near = CntPurchaseLabel(
  date: DateTime(2025, 10, 14),
  quantity: 100,
  price: 9.38,
  changePct: -4.2,
  nearTop: true,
);
final _plain = CntPurchaseLabel(
  date: DateTime(2025, 4, 8),
  quantity: 250,
  price: 6.12,
  changePct: 46.8,
);
final _group = CntPurchaseLabel(
  date: DateTime(2025, 6, 2),
  until: DateTime(2025, 6, 28),
  quantity: 340,
  price: 7.05,
  changePct: 27.4,
  count: 3,
  nearTopCount: 1,
);

final signatureAStories = <CatalogStory>[
  CatalogStory(
    'CntSummitChart',
    StoryFamily.charts,
    'Quanto tenho e quão longe estou do topo. A frase vem antes do desenho.\n'
        'O percentual fica à vista com os valores ocultos. Alfinete na posição e por dia.',
    (context) => [
      ('Abaixo', CntSummitChart(isMasked: false, data: _wealth(_below))),
      (
        'No topo, com aportes',
        CntSummitChart(
          isMasked: false,
          showContributions: true,
          data: _wealth(_above, dated: true, contributions: true),
        ),
      ),
      (
        'Posição, com as compras',
        CntSummitChart(
          isMasked: false,
          title: 'Valor da posição',
          seriesLabel: 'Posição',
          data: _wealth(_below),
          pins: [_pin(3, _plain), _pin(5, _group), _pin(9, _near)],
        ),
      ),
      (
        'Um ponto',
        CntSummitChart(isMasked: false, data: _wealth(const [98.2])),
      ),
      (
        'Lacuna',
        CntSummitChart(
          isMasked: false,
          data: _wealth([..._below]..setRange(3, 6, const [null, null, null])),
        ),
      ),
      (
        'Valores ocultos',
        CntSummitChart(isMasked: true, data: _wealth(_below)),
      ),
      (
        'Compacta, abaixo',
        CntSummitChart.compact(isMasked: false, data: _wealth(_below)),
      ),
      (
        'Compacta, no topo',
        CntSummitChart.compact(
          isMasked: false,
          data: _wealth(_above, dated: true),
        ),
      ),
      (
        'Carregando',
        const CntSummitChart(isMasked: false, loading: true, data: []),
      ),
      ('Por dia, com ajuste e fim estimado', _daily(masked: false)),
      ('Por dia, valores ocultos', _daily(masked: true)),
    ],
    covers: const ['CntSummitMetric'],
  ),
  CatalogStory(
    'CntPurchaseLabel',
    StoryFamily.data,
    'A etiqueta de um alfinete, no gráfico da posição e nas velas.\n'
        'Quantidade e preço somem com os valores ocultos. Data e variação ficam.',
    (context) => [
      for (final (name, label) in <(String, Widget)>[
        ('Perto da máxima', _near),
        ('Compra comum', _plain),
        ('Grupo', _group),
        ('Tom sóbrio', CntVoice(playful: false, child: _near)),
        (
          'Venda',
          CntPurchaseLabel(
            name: 'Venda',
            plural: 'vendas',
            date: DateTime(2025, 11, 3),
            quantity: 40,
            price: 10.02,
          ),
        ),
        (
          'Provento',
          CntPurchaseLabel(
            name: 'Provento',
            plural: 'proventos',
            date: DateTime(2025, 11, 14),
          ),
        ),
      ])
        (
          name,
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: CntSpace.x3,
                vertical: CntSpace.x2,
              ),
              decoration: CntElevation.raised.decoration(
                context.cnt,
                CntRadius.controls,
              ),
              child: label,
            ),
          ),
        ),
    ],
  ),
];
