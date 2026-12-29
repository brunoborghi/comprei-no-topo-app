import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/build_journey.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_bloc.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/journey_fixture.dart';

void main() {
  final full = journeyInput(
    transactions: [journeyTx('2024-03-15'), journeyTx('2026-03-15')],
    balances: journeyBalances('2025-06', [1, 2]),
  );
  JourneyPortfolioChanged reading(
    JourneyInput? input, {
    String owner = 'uid',
    bool pending = false,
    bool unavailable = false,
  }) => JourneyPortfolioChanged(
    ownerId: owner,
    authenticated: true,
    input: input,
    pending: pending,
    unavailable: unavailable,
  );
  JourneyBloc build() => JourneyBloc(const BuildJourney());
  Matcher ready(int year, {bool stale = false}) => isA<JourneyReady>()
      .having((s) => s.year, 'year', year)
      .having((s) => s.stale, 'stale', stale);

  test('começa carregando', () async {
    final bloc = build();
    expect(bloc.state, const JourneyLoading());
    await bloc.close();
  });

  blocTest<JourneyBloc, JourneyState>(
    'carregando, pronto no ano corrente',
    build: build,
    act: (bloc) => bloc
      ..add(reading(null, pending: true))
      ..add(reading(full)),
    expect: () => [const JourneyLoading(), ready(2026)],
  );

  blocTest<JourneyBloc, JourneyState>(
    'falha sem leitura, e a nova tentativa volta a carregar',
    build: build,
    act: (bloc) => bloc
      ..add(reading(null, unavailable: true))
      ..add(reading(null, pending: true))
      ..add(reading(full)),
    expect: () => [const JourneyFailure(), const JourneyLoading(), ready(2026)],
  );

  blocTest<JourneyBloc, JourneyState>(
    'carteira vazia',
    build: build,
    act: (bloc) => bloc.add(reading(journeyInput())),
    expect: () => [const JourneyEmpty()],
  );

  blocTest<JourneyBloc, JourneyState>(
    'leitura incompleta é parcial, até vir inteira',
    build: build,
    act: (bloc) {
      final partial = journeyInput(
        transactions: [journeyTx('2024-03-15')],
        complete: false,
      );
      bloc
        ..add(reading(partial))
        ..add(reading(partial, pending: true))
        ..add(reading(full));
    },
    expect: () => [
      const JourneyPartial(),
      const JourneyPartial(retrying: true),
      ready(2026),
    ],
  );

  blocTest<JourneyBloc, JourneyState>(
    'troca de ano; ano sem história é ignorado; a nova leitura mantém o ano',
    build: build,
    act: (bloc) => bloc
      ..add(const JourneyYearChanged(2024))
      ..add(reading(full))
      ..add(const JourneyYearChanged(2024))
      ..add(const JourneyYearChanged(1999))
      ..add(reading(full, unavailable: true)),
    expect: () => [ready(2026), ready(2024), ready(2024, stale: true)],
  );

  blocTest<JourneyBloc, JourneyState>(
    'outro titular recomeça, sem o ano nem os marcos do anterior',
    build: build,
    act: (bloc) => bloc
      ..add(reading(full))
      ..add(const JourneyYearChanged(2024))
      ..add(reading(null, owner: 'outra', pending: true))
      ..add(reading(full, owner: 'outra')),
    expect: () => [
      ready(2026),
      ready(2024),
      const JourneyLoading(),
      ready(2026),
    ],
  );

  group('leitura da carteira', () {
    test('a mesma carteira dá a mesma jornada, com os mesmos ids', () {
      JourneyInput read() => journeyReading(
        journeyPortfolio(journeySnapshot()),
        now: journeyNow,
      ).input!;
      final first = const BuildJourney()(read());
      expect(const BuildJourney()(read()), first);
      expect(first.years.map((y) => y.year), [2023, 2024, 2025, 2026]);
      expect(first.years.last.contributionMonths, hasLength(12));
      expect(first.years.last.bestIncomeMonth, 5);
      expect(first.years.last.topPayer, 'MXRF11');
      expect(first.years.last.mostBought?.ticker, 'ITSA4');
    });

    test('sem confirmação de cobertura, a história é parcial', () {
      final input = journeyReading(
        journeyPortfolio(journeySnapshot(revision: null)),
        now: journeyNow,
      ).input!;
      expect(input.complete, isFalse);
      expect(const BuildJourney()(input).pins, isEmpty);
    });

    test('sem leitura, não há entrada', () {
      const loading = PortfolioState(
        ownerId: 'uid',
        isAuthenticated: true,
        status: PortfolioLoadStatus.loading,
      );
      final event = journeyReading(loading);
      expect(event.input, isNull);
      expect(event.pending, isTrue);
    });

    test('o dia é o de Brasília', () {
      final input = journeyReading(
        journeyPortfolio(const PortfolioSnapshot(revision: 1)),
        now: DateTime.utc(2027, 1, 1, 2),
      ).input!;
      expect(input.now, DateTime.utc(2026, 12, 31));
    });

    test('com 500 proventos, a lista pode estar cortada', () {
      final base = journeySnapshot();
      final entries = base.dividendsSummary!.entries;
      final summary = base.dividendsSummary!;
      final input = journeyReading(
        journeyPortfolio(
          PortfolioSnapshot(
            revision: 1,
            dividendsSummary: DividendsConsolidatedSummaryEntity(
              totalAllTimeBrl: 0,
              total12mBrl: 0,
              monthlyAverage12mBrl: 0,
              yoyGrowthPct: 0,
              projectedAnnualBrl: 0,
              upcomingTotalBrl: 0,
              byTicker: const [],
              incomeBook: summary.incomeBook,
              monthlySeries: summary.monthlySeries,
              entries: List.filled(500, entries.last),
            ),
          ),
        ),
        now: journeyNow,
      ).input!;
      expect(input.incomeEntriesSince, DateTime.utc(2023, 8, 10));
    });
  });
}
