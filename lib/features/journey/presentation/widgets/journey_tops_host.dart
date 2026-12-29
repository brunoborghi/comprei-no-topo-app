import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_tops_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cria, alimenta e encerra o [JourneyTopsCubit] das abas Linha e Topos. A aba
/// do app continua montada fora da tela: só com ela visível há requisição.
class JourneyTopsHost extends StatefulWidget {
  const JourneyTopsHost({
    super.key,
    required this.child,
    this.ownSteps = const [],
    this.closings = const [],
    this.create = ScreenFactory.journeyTopsCubit,
    this.now = DateTime.now,
  });

  final Widget child;

  /// Os degraus da renda gravados na conta, que também viram marcos.
  final List<IncomeStep> ownSteps;

  /// Os meses fechados na conta, de onde saem os marcos de hábito.
  final List<MonthClosing> closings;
  final JourneyTopsCubit Function() create;
  final DateTime Function() now;

  @override
  State<JourneyTopsHost> createState() => _JourneyTopsHostState();
}

class _JourneyTopsHostState extends VisibleScreenState<JourneyTopsHost> {
  late final _cubit = widget.create();

  void _show(PortfolioView view) => _cubit.show((
    ownerId: view.ownerId,
    authenticated: view.isAuthenticated,
    revision: view.snapshot.revision,
    input: journeyReading(
      view,
      now: widget.now(),
      ownSteps: widget.ownSteps,
      closings: widget.closings,
    ).input,
    assets: view.snapshot.assets,
  ));

  @override
  void initState() {
    super.initState();
    _show(context.read<PortfolioFeed>().state);
  }

  @override
  void didUpdateWidget(JourneyTopsHost old) {
    super.didUpdateWidget(old);
    if (widget.ownSteps != old.ownSteps || widget.closings != old.closings) {
      _show(context.read<PortfolioFeed>().state);
    }
  }

  @override
  void visibilityChanged() => _cubit.setVisible(screenVisible);

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            journeyFields(before) != journeyFields(after),
        listener: (_, view) => _show(view),
        child: BlocProvider.value(value: _cubit, child: widget.child),
      );
}
