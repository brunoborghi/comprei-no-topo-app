/// FIXTURE DE PROTÓTIPO da etapa 0 de `travessia-3-trilha-da-renda`.
///
/// Números fictícios da aba Renda de `prototipo/Main.dc.html`. Só o catálogo e
/// os testes usam este arquivo: nenhuma tela do app pode importá-lo.
library;

import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_view.dart';

const journeyNextStep = JourneyNextStep(label: 'Conta de luz', percent: 91);

final journeyIncome = JourneyIncomeView(
  averageBrl: 227.5,
  lastCovered: 1,
  climb: .55,
  next: journeyNextStep,
  steps: [
    for (final (label, amount, value, status, state) in const [
      ('Streaming', 55, r'R$ 55,00', 'Coberto · mar 2024', _covered),
      ('Internet', 200, r'R$ 200,00', 'Coberto · ago 2026', _covered),
      ('Conta de luz', 250, r'R$ 250,00', '91%', CntIncomeStairState.next),
      ('10% da meta', 800, r'R$ 800,00', '28%', _distant),
      ('Mercado', 1200, r'R$ 1.200,00', '19%', _distant),
      ('25% da meta', 2000, r'R$ 2.000,00', '11%', _distant),
      ('Independência', 8000, r'R$ 8.000,00', '3%', _distant),
    ])
      CntIncomeStair(
        label: label,
        value: value,
        status: status,
        state: state,
        height: math.log(amount / 55) / math.log(8000 / 55),
      ),
  ],
  snowball: const [
    JourneySnowball(ticker: 'MXRF11', magicPct: 100, incomePct: 31),
    JourneySnowball(ticker: 'KNCR11', magicPct: 64, incomePct: 18),
    JourneySnowball(ticker: 'ITSA4', magicPct: 22, incomePct: 14),
    JourneySnowball(ticker: 'TAEE11', magicPct: 9, incomePct: 11),
  ],
);

const _covered = CntIncomeStairState.covered;
const _distant = CntIncomeStairState.distant;
