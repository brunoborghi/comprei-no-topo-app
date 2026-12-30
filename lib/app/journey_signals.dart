import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_journey_signals.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_mapper.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_income_scope.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Fornece as compras em travessia que a Travessia já avaliou nesta sessão. Não
/// pede preço nenhum: antes de a pessoa abrir a Travessia, a contagem é nula.
/// Confere de novo quando a tela volta a aparecer.
class AppCrossingsSignal extends StatefulWidget {
  const AppCrossingsSignal({
    super.key,
    required this.child,
    this.candles = ScreenFactory.loadJourneyCandles,
    this.now = DateTime.now,
  });

  final Widget child;
  final LoadJourneyCandles? Function() candles;
  final DateTime Function() now;

  @override
  State<AppCrossingsSignal> createState() => _AppCrossingsSignalState();
}

class _AppCrossingsSignalState extends VisibleScreenState<AppCrossingsSignal> {
  int? _crossings;

  int? _count(PortfolioView view) {
    final revision = view.snapshot.revision;
    if (!view.isAuthenticated || revision == null) return null;
    return widget.candles()?.crossings(
      ownerId: view.ownerId,
      revision: revision,
      input: () => journeyReading(view, now: widget.now()).input,
      assets: view.snapshot.assets,
    );
  }

  void _update(PortfolioView view) {
    final crossings = _count(view);
    if (crossings != _crossings) setState(() => _crossings = crossings);
  }

  @override
  void visibilityChanged() {
    if (screenVisible) _update(context.read<PortfolioFeed>().state);
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            journeyFields(before) != journeyFields(after),
        listener: (_, view) => _update(view),
        child: CntJourneySignals(crossings: _crossings, child: widget.child),
      );
}

/// Fornece quanto falta para o próximo degrau da renda, o mesmo número do cartão
/// de Proventos.
class AppIncomeStepSignal extends StatelessWidget {
  const AppIncomeStepSignal({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => JourneyIncomeScope(
    child: Builder(
      builder: (context) => CntJourneySignals(
        missingToNextStepPct: context.select<JourneyIncomeCubit, int?>(
          (cubit) => switch (cubit.state) {
            final JourneyIncomeReady ready when ready.nextStepKnown =>
              journeyNextStep(ready.income.trail)?.missing,
            _ => null,
          },
        ),
        child: child,
      ),
    ),
  );
}
