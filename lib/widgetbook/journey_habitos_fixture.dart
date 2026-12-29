/// FIXTURE DE PROTÓTIPO da etapa 0 de `travessia-4-habitos` e
/// `travessia-5-narracao`.
///
/// Números e textos fictícios de `prototipo/Main.dc.html`. O protótipo não traz
/// o conteúdo dos passos do fechamento: o total de novembro é o da
/// retrospectiva dele, e o resto foi inventado aqui. Só o catálogo e os testes
/// usam este arquivo: nenhuma tela do app pode importá-lo.
library;

import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_view.dart';

/// "a" aporte, "f" folga, "s" sem aporte e "n" fora do histórico.
final _years = [
  for (final (i, row) in const [
    'nnaasaaassaa',
    'aaaassaaaasa',
    'aaaaaaafaaaa',
    'aaaaaaaaaaaa',
  ].indexed)
    CntRingYear(2023 + i, [
      for (final month in row.split(''))
        switch (month) {
          'a' => CntRingMonth.contribution,
          'f' => CntRingMonth.grace,
          's' => CntRingMonth.missed,
          _ => CntRingMonth.outside,
        },
    ]),
];

const _november = JourneyClosingView(
  month: 'novembro',
  incomeBrl: 236,
  payments: 5,
  contributed: true,
  allocation: (balanced: true, maxGapPp: 3.2),
  tax: JourneyTaxStatus.none,
);

/// O mesmo mês, sem aporte, sem metas e sem a leitura do imposto.
const journeyClosingWithGaps = JourneyClosingView(
  month: 'novembro',
  incomeBrl: 236,
  payments: 5,
  contributed: false,
);

/// Fechar novembro soma um às duas sequências que ele completa.
JourneyHabitsView journeyHabitsPrototype({
  bool closed = false,
  JourneyClosingView closing = _november,
}) => JourneyHabitsView(
  years: _years,
  streak: 25,
  contributedMonths: 39,
  totalMonths: 46,
  graceMonth: 'agosto de 2025',
  closing: closing,
  closed: closed,
  closedStreak: closed ? 12 : 11,
  balancedStreak: 4,
  taxStreak: closed ? 12 : 11,
  closedSince: 'dezembro de 2025',
);

/// A nota viria da IA, já no tom pedido.
String journeyNotePrototype({required bool playful}) => playful
    ? 'Onze meses fechados em sequência e nenhum susto na queda do meio do '
          'ano. O próximo degrau da renda está a 9%: quase lá.'
    : 'Você fechou onze meses seguidos e manteve os aportes durante a queda '
          'do meio do ano. O próximo degrau da renda está a 9%.';

final journeyNoteDate = DateTime(2026, 12, 28);
