import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/bloc/journey_habits_cubit.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_habits_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cria o cubit da aba Hábitos e o alimenta com a carteira aberta. Cada
/// titular tem o seu.
class JourneyHabitsScope extends StatelessWidget {
  const JourneyHabitsScope({
    super.key,
    required this.child,
    this.create = ScreenFactory.journeyHabitsCubit,
    this.now = DateTime.now,
  });

  final Widget child;
  final JourneyHabitsCubit Function() create;
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final session = context.select<PortfolioFeed, (String, bool)>(
      (feed) => (feed.state.ownerId, feed.state.isAuthenticated),
    );
    JourneyHabitsReading reading(PortfolioView view) =>
        JourneyHabitsReading.of(view, now: now());
    return BlocProvider<JourneyHabitsCubit>(
      key: ValueKey(session),
      create: (context) =>
          create()
            ..portfolioChanged(reading(context.read<PortfolioFeed>().state)),
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            journeyHabitsFields(before) != journeyHabitsFields(after),
        listener: (context, view) {
          if ((view.ownerId, view.isAuthenticated) == session) {
            context.read<JourneyHabitsCubit>().portfolioChanged(reading(view));
          }
        },
        child: child,
      ),
    );
  }
}
