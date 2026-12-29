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
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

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

final _received = [
  for (final (day, ticker, total) in const [
    (28, 'ITSA4', 41.0),
    (14, 'KNCR11', 62.0),
    (14, 'MXRF11', 38.0),
    (10, 'HGLG11', 55.0),
    (3, 'BBAS3', 40.0),
  ])
    (day: DateTime.utc(2026, 11, day), ticker: ticker, totalBrl: total),
];

/// De dezembro de 2025 a novembro de 2026.
const _incomeYear = <double?>[
  148, 150, 170, 190, 210, 413, 205, 215, 230, 228, 240, 236, //
];

final _november = JourneyClosingView(
  id: '2026-11',
  month: 'novembro',
  incomeBrl: 236,
  received: _received,
  incomeYear: _incomeYear,
  contributed: true,
  contributionYear: List.filled(12, true),
  streak: 25,
  allocation: (balanced: true, maxGapPp: 3.2),
  classes: const [
    ClassAllocationEntry(
      assetClass: AssetClass.acoesBr,
      balanceBrl: 33464,
      actualPct: 71.2,
      targetPct: 68,
      deviationPp: 3.2,
    ),
    ClassAllocationEntry(
      assetClass: AssetClass.fiis,
      balanceBrl: 13536,
      actualPct: 28.8,
      targetPct: 32,
      deviationPp: -3.2,
    ),
  ],
  magic: const ['MXRF11'],
);

/// O que o relatório fiscal de novembro responderia.
const journeyClosingTaxPrototype = ClosingTax.none;

/// O mesmo mês, sem aporte, sem metas e sem a leitura do imposto.
final journeyClosingWithGaps = JourneyClosingView(
  id: '2026-11',
  month: 'novembro',
  incomeBrl: 236,
  received: null,
  contributed: false,
  hasTargets: false,
);

/// Fechar novembro soma um às duas sequências que ele completa.
JourneyHabitsView journeyHabitsPrototype({
  bool closed = false,
  JourneyClosingView? closing,
}) => JourneyHabitsView(
  years: _years,
  streak: 25,
  longest: 25,
  contributedMonths: 39,
  totalMonths: 46,
  graceMonth: 'agosto de 2025',
  closings: JourneyClosingsView(
    month: (closing ?? _november).month,
    latest: closed ? null : closing ?? _november,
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
