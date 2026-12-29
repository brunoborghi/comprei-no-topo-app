import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

extension PortfolioReadStatus on PortfolioView {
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
  const PortfolioReadFailure({super.key, this.stale = false, this.staleSince});
  final bool stale;

  /// Hora do último dado, já escrita: "14:02".
  final String? staleSince;
  @override
  Widget build(BuildContext context) => CntLoadFailure(
    subject: 'a carteira',
    stale: stale,
    staleSince: staleSince,
    onRetry: () {
      final current = context.read<PortfolioFeed>().state;
      context.read<PortfolioRefresh>().retry(current);
    },
  );
}
