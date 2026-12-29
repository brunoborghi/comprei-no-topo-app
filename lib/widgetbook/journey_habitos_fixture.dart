/// FIXTURE DE PROTÓTIPO da etapa 0 de `travessia-4-habitos` e
/// `travessia-5-narracao`.
///
/// Números e textos fictícios de `prototipo/Main.dc.html`. O protótipo não traz
/// o conteúdo dos passos do fechamento: o total de novembro é o da
/// retrospectiva dele, e o resto foi inventado aqui. Só o catálogo e os testes
/// usam este arquivo: nenhuma tela do app pode importá-lo.
library;

import 'package:comprei_no_topo_app/core/widgets/charts/cnt_year_rings.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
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
  id: '2026-11',
  month: 'novembro',
  incomeBrl: 236,
  payments: 5,
  contributed: true,
  allocation: (balanced: true, maxGapPp: 3.2),
);

/// O que o relatório fiscal de novembro responderia.
const journeyClosingTaxPrototype = ClosingTax.none;

/// O mesmo mês, sem aporte, sem metas e sem a leitura do imposto.
const journeyClosingWithGaps = JourneyClosingView(
  id: '2026-11',
  month: 'novembro',
  incomeBrl: 236,
  payments: 5,
  contributed: false,
  hasTargets: false,
);

/// Fechar novembro soma um às duas sequências que ele completa.
JourneyHabitsView journeyHabitsPrototype({
  bool closed = false,
  JourneyClosingView closing = _november,
}) => JourneyHabitsView(
  years: _years,
  streak: 25,
  longest: 25,
  contributedMonths: 39,
  totalMonths: 46,
  graceMonth: 'agosto de 2025',
  closings: JourneyClosingsView(
    month: closing.month,
    latest: closed ? null : closing,
    closed: closed,
    closedStreak: closed ? 12 : 11,
    balancedStreak: 4,
    taxStreak: closed ? 12 : 11,
    closedSince: 'dezembro de 2025',
  ),
);

/// Uma sequência de nove meses que acabou, sem os fechamentos lidos.
final journeyHabitsEnded = JourneyHabitsView(
  years: _years.sublist(0, 2),
  streak: 0,
  longest: 9,
  contributedMonths: 16,
  totalMonths: 22,
  endedStreak: 9,
);

/// A nota viria da IA, já no tom pedido.
String journeyNotePrototype({required bool playful}) => playful
    ? 'Onze meses fechados em sequência e nenhum susto na queda do meio do '
          'ano. O próximo degrau da renda está a 9%: quase lá.'
    : 'Você fechou onze meses seguidos e manteve os aportes durante a queda '
          'do meio do ano. O próximo degrau da renda está a 9%.';

final journeyNoteDate = DateTime(2026, 12, 28);
