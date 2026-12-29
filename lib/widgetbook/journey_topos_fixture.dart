/// FIXTURE DE PROTÓTIPO da etapa 0 de `travessia-2-topos`.
///
/// Números fictícios das abas Linha e Topos de `prototipo/Main.dc.html` e de
/// `Lembranca.dc.html`, em `travessia-1-motor-e-retrospectiva`. Só o catálogo e
/// os testes usam este arquivo: nenhuma tela do app pode importá-lo.
///
/// Os marcos de renda e de hábitos do protótipo são das próximas mudanças. Em
/// junho de 2026 entrou "Compra durante queda", que o protótipo não tem: é um
/// tipo desta mudança e mostra o alfinete com contagem.
library;

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart'
    show CntCrossingStatus;
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';

/// Em milhares, de março de 2023 a dezembro de 2026.
const _wealth = <double>[
  8, 11, 14, 18, 21, 26, 25, 29, 34, 38, 43, 47, 52, 50, 46, 44, //
  49, 55, 61, 66, 64, 70, 76, 82, 88, 85, 91, 97, 103, 101, 108, 114, //
  119, 126, 124, 129, 134, 131, 122, 118, 127, 136, 142, 150.4, 149, 148.32,
];

final journeyLinePrototype = JourneyLineView(
  points: [
    for (final (i, value) in _wealth.indexed)
      if (DateTime.utc(2023, 4 + i, 0) case final end)
        WealthPoint(
          label: CntFormat.month(end),
          wealth: value * 1000,
          date: end,
        ),
  ],
  marks: [
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2026, 10, 31),
      title: (voice) => voice.wealthSummit(3),
      detail: 'Agosto a outubro',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2026, 9, 12),
      title: (voice) => voice.topOvercome('14 meses'),
      detail: 'WEGE3 · 6,2% acima do preço pago',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2026, 6, 4),
      title: (voice) => voice.heldThroughDrop('23%'),
      detail: 'ITSA4 · 118 dias do pico à recuperação',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2026, 6, 4),
      title: (voice) => voice.boughtTheDrop('23%'),
      detail: 'ITSA4 · 2 compras',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.marks,
      date: DateTime.utc(2026, 5, 31),
      title: (voice) => voice.incomeRecord,
      amountBrl: 412.8,
      detail: 'recebidos em maio',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.marks,
      date: DateTime.utc(2026, 3, 15),
      title: (voice) => voice.investingYears(3),
      detail: 'Desde a primeira compra',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2025, 12, 31),
      title: (voice) => voice.wealthSummit(1),
      detail: 'O ano terminou no ponto mais alto',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.marks,
      date: DateTime.utc(2023, 8, 10),
      title: (voice) => voice.firstIncome,
      detail: 'MXRF11',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.marks,
      date: DateTime.utc(2023, 3, 15),
      title: (voice) => voice.journeyStart,
      detail: 'ITSA4',
    ),
  ],
);

/// [index] é o preço com 100 no valor pago.
JourneyCrossingView _crossing(
  String ticker,
  List<double> index, {
  required DateTime boughtOn,
  required int days,
  required double paid,
}) => JourneyCrossingView(
  ticker: ticker,
  status: index.last >= 100
      ? CntCrossingStatus.overcome
      : CntCrossingStatus.crossing,
  days: days,
  changePct: index.last - 100,
  boughtOn: boughtOn,
  paid: paid,
  paidLabel: CntFormat.brl(paid),
  prices: [for (final price in index) price * paid / 100],
);

final journeyTopsPrototype = JourneyTopsView(
  notEvaluated: 3,
  crossing: [
    _crossing(
      'PETR4',
      const [100, 96, 91, 84, 80, 83, 86, 88.6],
      boughtOn: DateTime.utc(2026, 5, 8),
      days: 234,
      paid: 41.2,
    ),
    _crossing(
      'BBAS3',
      const [100, 97, 93, 94, 95, 96.2],
      boughtOn: DateTime.utc(2026, 10, 20),
      days: 69,
      paid: 29.85,
    ),
  ],
  overcome: [
    _crossing(
      'WEGE3',
      const [100, 94, 88, 82, 79, 83, 88, 93, 97, 101, 104, 106.2],
      boughtOn: DateTime.utc(2025, 7, 10),
      days: 429,
      paid: 52.1,
    ),
    _crossing(
      'ITSA4',
      const [100, 95, 89, 86, 90, 96, 101, 107, 110, 112.5],
      boughtOn: DateTime.utc(2025, 2, 3),
      days: 280,
      paid: 10.94,
    ),
    _crossing(
      'IVVB11',
      const [100, 96, 92, 97, 103, 108, 113, 118.9],
      boughtOn: DateTime.utc(2024, 8, 19),
      days: 130,
      paid: 318.4,
    ),
    _crossing(
      'TAEE11',
      const [100, 97, 95, 98, 101, 102, 103, 104.1],
      boughtOn: DateTime.utc(2024, 4, 2),
      days: 47,
      paid: 36.7,
    ),
  ],
);

final journeyRecallPrototype = JourneyRecallView(
  id: 'prototipo',
  group: CntJourneyGroup.tops,
  text: (voice) => voice.purchaseAnniversary(2, 'IVVB11', '18,9%'),
);
