import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Requests [PortfolioLiveQuotesRequested] every 15s while the host is visible.
///
/// Pauses when the app/tab is in background or when [TickerMode] is off
/// (Overview kept alive by the indexed shell). Resume fetches only if overdue.
class PortfolioQuotePulse extends StatefulWidget {
  const PortfolioQuotePulse({
    super.key,
    required this.child,
    this.interval = const Duration(seconds: 15),
  });

  final Widget child;
  final Duration interval;

  @override
  State<PortfolioQuotePulse> createState() => _PortfolioQuotePulseState();
}

class _PortfolioQuotePulseState
    extends VisibleRefreshState<PortfolioQuotePulse> {
  @override
  Duration get refreshInterval => widget.interval;

  @override
  void requestRefresh() {
    context.read<PortfolioBloc>().add(const PortfolioLiveQuotesRequested());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
