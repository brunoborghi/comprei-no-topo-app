import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

extension PortfolioReadStatus on PortfolioState {
  bool get unavailable =>
      !readInProgress && (readFailed || status == PortfolioLoadStatus.failure);
  bool get pending =>
      !unavailable &&
      (readInProgress ||
          status == PortfolioLoadStatus.initial ||
          status == PortfolioLoadStatus.loading ||
          status == PortfolioLoadStatus.refreshing);
}

class PortfolioReadFailure extends StatelessWidget {
  const PortfolioReadFailure({super.key, this.stale = false});
  final bool stale;
  @override
  Widget build(BuildContext context) => CntLoadFailure(
    subject: 'a carteira',
    stale: stale,
    onRetry: () {
      final bloc = context.read<PortfolioBloc>();
      final current = bloc.state;
      if (current.readInProgress) return;
      bloc.add(
        PortfolioSubscriptionRequested(
          ownerId: current.ownerId,
          isAuthenticated: current.isAuthenticated,
        ),
      );
    },
  );
}
