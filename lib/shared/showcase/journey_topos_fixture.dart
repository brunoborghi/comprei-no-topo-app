/// Dados de exemplo das abas Linha e Topos da Travessia.
///
/// A Linha é a da carteira de exemplo: o patrimônio, as compras e os proventos
/// são os de `showcase_portfolio.dart` e `showcase_snapshot.dart`. Os Topos e a
/// lembrança vêm de `prototipo/Main.dc.html` e `Lembranca.dc.html`, em
/// `travessia-1-motor-e-retrospectiva`, e só o catálogo e os testes os usam.
library;

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart'
    show CntCrossingStatus;
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tops_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_portfolio.dart';
import 'package:comprei_no_topo_app/shared/showcase/showcase_snapshot.dart';

/// Em milhares, de março de 2023 a dezembro de 2024: o que veio antes de
/// [showcaseMonthlyWealth].
const _before = <double>[
  18, 24, 31, 38, 46, 57, 55, 64, 75, 84, //
  95, 104, 116, 112, 103, 99, 112, 130, 152, 171, 196, 222,
];

final _wealth = [
  for (final value in _before) value * 1000,
  for (final point in showcaseMonthlyWealth) point.wealth!,
];

/// O recorde de proventos, somado dos de junho de 2026.
final _record = showcaseIncome
    .where((tx) => tx.date.startsWith('2026-06'))
    .fold<double>(0, (sum, tx) => sum + tx.totalBrl);

final journeyLinePrototype = JourneyLineView(
  points: [
    for (final (i, value) in _wealth.indexed)
      if (DateTime.utc(2023, 4 + i, 0) case final end)
        WealthPoint(label: CntFormat.month(end), wealth: value, date: end),
  ],
  marks: [
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2026, 8, 31),
      title: (voice) => voice.wealthSummit(6),
      detail: 'Março a agosto',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.marks,
      date: DateTime.utc(2026, 6, 30),
      title: (voice) => voice.incomeRecord,
      amountBrl: _record,
      detail: 'recebidos em junho',
    ),
    // Dois no mesmo mês, para o alfinete com contagem.
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2026, 5, 21),
      title: (voice) => voice.heldThroughDrop('18%'),
      detail: 'TRVS34 · 172 dias do pico à recuperação',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2026, 5, 21),
      title: (voice) => voice.boughtTheDrop('18%'),
      detail: 'TRVS34 · 1 compra',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.marks,
      date: DateTime.utc(2026, 3, 15),
      title: (voice) => voice.investingYears(3),
      detail: 'Desde a primeira compra',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2026, 1, 31),
      title: (voice) => voice.wealthSummit(4),
      detail: 'Outubro de 2025 a janeiro',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.tops,
      date: DateTime.utc(2025, 10, 15),
      title: (voice) => voice.topOvercome('48 dias'),
      detail: 'TOPO3 · 33,8% acima do preço pago',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.marks,
      date: DateTime.utc(2025, 6, 14),
      title: (voice) => voice.firstIncome,
      detail: 'CUME11',
    ),
    JourneyMarkView(
      group: CntJourneyGroup.marks,
      date: DateTime.utc(2023, 3, 15),
      title: (voice) => voice.journeyStart,
      detail: showcaseTreasury,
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
      'NEVE3',
      const [100, 96, 91, 84, 80, 83, 86, 88.6],
      boughtOn: DateTime.utc(2026, 5, 8),
      days: 234,
      paid: 41.2,
    ),
    _crossing(
      'TRLH3',
      const [100, 97, 93, 94, 95, 96.2],
      boughtOn: DateTime.utc(2026, 10, 20),
      days: 69,
      paid: 29.85,
    ),
  ],
  overcome: [
    _crossing(
      'TOPO3',
      const [100, 94, 88, 82, 79, 83, 88, 93, 97, 101, 104, 106.2],
      boughtOn: DateTime.utc(2025, 7, 10),
      days: 429,
      paid: 52.1,
    ),
    _crossing(
      'PICO4',
      const [100, 95, 89, 86, 90, 96, 101, 107, 110, 112.5],
      boughtOn: DateTime.utc(2025, 2, 3),
      days: 280,
      paid: 10.94,
    ),
    _crossing(
      'TRVS34',
      const [100, 96, 92, 97, 103, 108, 113, 118.9],
      boughtOn: DateTime.utc(2024, 8, 19),
      days: 130,
      paid: 318.4,
    ),
    _crossing(
      'ABRG11',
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
  text: (voice) => voice.purchaseAnniversary(2, 'TRVS34', '18,9%'),
);
