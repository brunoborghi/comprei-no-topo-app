import 'dart:async';

import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_intelligence_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements MarketIntelligenceRepository {}

void main() {
  test('Tesouro não espera macro e a resposta antiga do fluxo não sobrescreve o novo período', () async {
    final repo = _Repo();
    final macro = Completer<MacroSnapshotEntity>();
    final old = Completer<InvestorFlowEntity>();
    const treasury = TreasurySnapshotEntity(
      source: 'reference',
      updatedAt: '',
      bonds: [],
    );
    InvestorFlowEntity flow(String range) => InvestorFlowEntity(
      source: 'reference',
      range: range,
      updatedAt: '',
      totalsMn: const InvestorFlowTotalsEntity(
        foreignMn: 0,
        institutionalMn: 0,
        individualMn: 0,
        othersMn: 0,
      ),
      series: const [],
    );
    final latest = flow('12m'), stale = flow('30d');
    when(() => repo.getMacroSnapshot()).thenAnswer((_) => macro.future);
    when(() => repo.getTreasurySnapshot()).thenAnswer((_) async => treasury);
    when(() => repo.getDumpStatus()).thenThrow(Exception());
    when(() => repo.getInvestorFlow('30d')).thenAnswer((_) => old.future);
    when(() => repo.getInvestorFlow('12m')).thenAnswer((_) async => latest);
    final cubit = MarketIntelligenceCubit(repo);
    final load = cubit.loadAll();
    await cubit.stream.firstWhere((s) => s.treasury != null);
    expect(cubit.state.waitingFor(MarketSection.treasury), isFalse);
    expect(cubit.state.waitingFor(MarketSection.macro), isTrue);
    await cubit.changeFlowRange('12m');
    expect(cubit.state.waitingFor(MarketSection.flow), isFalse);
    expect(cubit.state.waitingFor(MarketSection.macro), isTrue);
    macro.completeError(Exception());
    old.complete(stale);
    await load;
    expect(cubit.state.macroFailed, isTrue);
    expect(cubit.state.investorFlow, same(latest));
    expect(cubit.state.treasury, same(treasury));
    expect(cubit.state.loading, isFalse);
    await cubit.close();
  });
}
