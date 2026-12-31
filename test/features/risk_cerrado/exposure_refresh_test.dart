import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/portfolio_exposure_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/usecases/load_portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/portfolio_exposure_bloc.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/widgets/portfolio_exposure_section.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/risco.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final class _Repository implements PortfolioExposureRepository {
  Result<Reading<PortfolioExposure>> answer = Success(
    ReadingReady(catalogFunds),
  );
  int reads = 0;

  @override
  Future<Result<Reading<PortfolioExposure>>> getExposure(
    String ownerId, {
    CancellationSignal? read,
  }) async {
    reads++;
    return answer;
  }
}

final class _Portfolio extends Cubit<PortfolioView> {
  _Portfolio() : super(_at(1));

  static PortfolioView _at(int revision, {DateTime? quotes}) => PortfolioState(
    ownerId: 'dono',
    isAuthenticated: true,
    lastQuotesUpdatedAt: quotes,
    snapshot: PortfolioSnapshot(revision: revision),
  );

  void revise(int revision) => emit(_at(revision));
  void quote() => emit(_at(1, quotes: DateTime(2026, 12, 30)));
}

void main() {
  testWidgets('relê com a carteira nova e mantém o dado se falhar', (
    tester,
  ) async {
    final repository = _Repository(), portfolio = _Portfolio();
    addTearDown(portfolio.close);
    Widget app({required bool waiting}) => RepositoryProvider.value(
      value: PortfolioFeed(portfolio),
      child: BlocProvider(
        create: (_) => PortfolioExposureBloc(LoadPortfolioExposure(repository)),
        child: MaterialApp(
          theme: CntTheme.dark(),
          home: SingleChildScrollView(
            child: PortfolioExposureSection(ownerId: 'dono', waiting: waiting),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(waiting: true));
    await tester.pump(const Duration(seconds: 1));
    expect(repository.reads, 0, reason: 'Espera o resumo da carteira');

    await tester.pumpWidget(app(waiting: false));
    await tester.pumpAndSettle();
    expect(repository.reads, 1);
    expect(find.text('Cobre 82% da carteira'), findsOneWidget);

    portfolio.quote();
    await tester.pumpAndSettle();
    expect(repository.reads, 1, reason: 'Cotação não muda a revisão');

    repository.answer = const Err(NetworkFailure());
    portfolio.revise(2);
    await tester.pumpAndSettle();
    expect(repository.reads, 2);
    expect(find.text('Cobre 82% da carteira'), findsOneWidget);
    expect(
      find.textContaining('Falha ao atualizar a exposição'),
      findsOneWidget,
    );

    repository.answer = Success(ReadingReady(catalogDirect));
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();
    expect(find.text('Só posições diretas'), findsOneWidget);
    expect(find.textContaining('Falha ao atualizar'), findsNothing);
  });
}
