import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockMarketIntelligenceRepository extends Mock
    implements MarketIntelligenceRepository {}

void main() {
  group('MarketIntelligenceCubit', () {
    late _MockMarketIntelligenceRepository repo;

    setUp(() {
      repo = _MockMarketIntelligenceRepository();
    });

    const macro = MacroSnapshotEntity(
      source: 'BCB',
      updatedAt: '2026-12-25',
      referenceDate: '2026-12-25',
      currentRates: MacroCurrentRatesEntity(
        selicPct: 12.25,
        cdiPct: 12.15,
        ipca12mPct: 4.5,
        usdBrl: 5.8,
      ),
      focus: [],
      yieldCurves: [],
      history8w: [],
    );

    const treasury = TreasurySnapshotEntity(
      source: 'Tesouro',
      updatedAt: '2026-12-25',
      bonds: [],
    );

    const flow = InvestorFlowEntity(
      source: 'B3',
      range: '30d',
      updatedAt: '2026-12-25',
      totalsMn: InvestorFlowTotalsEntity(
        foreignMn: 120,
        institutionalMn: -50,
        individualMn: 30,
        othersMn: 0,
      ),
      series: [],
    );

    const dumpStatus = DumpStatusSummaryEntity(
      dadosDeMercadoConfigured: true,
      loadedCount: 2,
      totalSupported: 5,
      totalRecordsIndexed: 1000,
      updatedAt: '2026-12-25',
      datasets: [],
    );

    blocTest<MarketIntelligenceCubit, MarketIntelligenceState>(
      'loadAll populates macro, treasury, and flow and clears pending flags',
      build: () {
        when(() => repo.getMacroSnapshot()).thenAnswer((_) async => macro);
        when(() => repo.getTreasurySnapshot())
            .thenAnswer((_) async => treasury);
        when(() => repo.getInvestorFlow('30d')).thenAnswer((_) async => flow);
        when(() => repo.getDumpStatus()).thenAnswer((_) async => dumpStatus);
        return MarketIntelligenceCubit(repo);
      },
      act: (cubit) => cubit.loadAll(),
      verify: (cubit) {
        expect(cubit.state.loading, isFalse);
        expect(cubit.state.macro, macro);
        expect(cubit.state.treasury, treasury);
        expect(cubit.state.investorFlow, flow);
        expect(cubit.state.macroFailed, isFalse);
        expect(cubit.state.treasuryFailed, isFalse);
        expect(cubit.state.flowFailed, isFalse);
      },
    );

    blocTest<MarketIntelligenceCubit, MarketIntelligenceState>(
      'loadDumps sets dumpsFailed when repository throws',
      build: () {
        when(() => repo.getDumpStatus()).thenThrow(Exception('offline'));
        return MarketIntelligenceCubit(repo);
      },
      act: (cubit) => cubit.loadDumps(),
      verify: (cubit) {
        expect(cubit.state.dumpsFailed, isTrue);
        expect(cubit.state.waitingFor(MarketSection.dumps), isFalse);
      },
    );
  });
}
