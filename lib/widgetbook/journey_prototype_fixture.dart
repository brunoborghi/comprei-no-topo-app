/// FIXTURE DE PROTÓTIPO da etapa 0 de `travessia-1-motor-e-retrospectiva`.
///
/// Números fictícios de `prototipo/Main.dc.html` e `Compartilhar.dc.html`. Só o
/// catálogo e os testes usam este arquivo: nenhuma tela do app pode importá-lo.
/// Traz só os marcos e as telas que esta mudança entrega. Os de topos por
/// ativo, renda e hábitos são das próximas.
library;

import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';

final journeyPrototype = JourneyView(
  months: 45,
  pinCount: 6,
  years: [
    JourneyYearView(
      year: 2024,
      monthsElapsed: 12,
      contributionMonths: _months('111100111101'),
      incomeBrl: 1301,
      incomeByMonth: const [
        70, 78, 85, 90, 96, 100, 108, 112, 120, 128, 160, 154, //
      ],
      bestIncomeMonth: 11,
      incomeGrowthPct: 210,
      summitMonths: _months('000000001101'),
      topPayer: (ticker: 'MXRF11', sharePct: 44),
      mostBought: (ticker: 'MXRF11', purchases: 6),
      fromSummitPct: 3.2,
      investingYears: 1,
      wealth: const [43, 47, 52, 50, 46, 44, 49, 55, 61, 66, 64, 70],
    ),
    JourneyYearView(
      year: 2025,
      monthsElapsed: 12,
      contributionMonths: _months('111111101111'),
      incomeBrl: 1978,
      incomeByMonth: const [
        120, 128, 140, 150, 155, 160, 168, 170, 182, 190, 200, 215, //
      ],
      bestIncomeMonth: 12,
      incomeGrowthPct: 52,
      summitMonths: _months('000000101011'),
      topPayer: (ticker: 'MXRF11', sharePct: 31),
      mostBought: (ticker: 'WEGE3', purchases: 5),
      fromSummitPct: 0,
      investingYears: 2,
      wealth: const [76, 82, 88, 85, 91, 97, 103, 101, 108, 114, 119, 126],
      marks: [
        JourneyMarkView(
          group: CntJourneyGroup.tops,
          date: DateTime.utc(2025, 12, 31),
          title: (voice) => voice.wealthSummit(1),
          detail: 'O ano terminou no ponto mais alto',
        ),
      ],
    ),
    JourneyYearView(
      year: 2026,
      monthsElapsed: 12,
      contributionMonths: _months('111111111111'),
      incomeBrl: 2730,
      incomeByMonth: const [
        150, 170, 190, 210, 413, 205, 215, 230, 228, 240, 236, 243, //
      ],
      bestIncomeMonth: 5,
      incomeGrowthPct: 38,
      summitMonths: _months('011100011100'),
      topPayer: (ticker: 'MXRF11', sharePct: 24),
      mostBought: (ticker: 'ITSA4', purchases: 7),
      fromSummitPct: 1.4,
      summitMonth: 10,
      investingYears: 3,
      wealth: const [
        124, 129, 134, 131, 122, 118, 127, 136, 142, 150.4, 149, 148.3, //
      ],
      marks: [
        JourneyMarkView(
          group: CntJourneyGroup.tops,
          date: DateTime.utc(2026, 10, 31),
          title: (voice) => voice.wealthSummit(3),
          detail: 'Agosto a outubro',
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
      ],
    ),
  ],
);

Set<int> _months(String row) => {
  for (var i = 0; i < row.length; i++)
    if (row[i] == '1') i + 1,
};
