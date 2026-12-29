import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_income_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_income_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cria o cubit da trilha da renda e o alimenta com a carteira aberta. Cada
/// titular tem o seu.
class JourneyIncomeScope extends StatelessWidget {
  const JourneyIncomeScope({
    super.key,
    required this.child,
    this.create = ScreenFactory.journeyIncomeCubit,
    this.now = DateTime.now,
  });

  final Widget child;
  final JourneyIncomeCubit Function() create;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final session = context.select<PortfolioFeed, (String, bool)>(
      (feed) => (feed.state.ownerId, feed.state.isAuthenticated),
    );
    JourneyIncomeReading reading(PortfolioView view) =>
        JourneyIncomeReading.of(view, now: now());
    return BlocProvider<JourneyIncomeCubit>(
      key: ValueKey(session),
      create: (context) =>
          create()
            ..portfolioChanged(reading(context.read<PortfolioFeed>().state)),
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            journeyIncomeFields(before) != journeyIncomeFields(after),
        listener: (context, view) {
          if ((view.ownerId, view.isAuthenticated) == session) {
            context.read<JourneyIncomeCubit>().portfolioChanged(reading(view));
          }
        },
        child: child,
      ),
    );
  }
}
