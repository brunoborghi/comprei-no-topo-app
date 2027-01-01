import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/what_if_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/what_if_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/what_if_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A fonte da aba E se.
const InsightSource<WhatIfView> whatIfSource = _source;

/// O dono do que a aba lê, acima da página.
Widget whatIfHost(Widget child) => WhatIfHost(child: child);

/// Cria o cubit dos cenários na primeira vez que a aba é aberta e o alimenta com
/// a carteira. Cada titular tem o seu.
class WhatIfHost extends StatefulWidget {
  const WhatIfHost({
    super.key,
    required this.child,
    this.create = _create,
    this.now = DateTime.now,
  });

  final Widget child;
  final WhatIfCubit Function() create;
  final DateTime Function() now;

  static WhatIfCubit _create() =>
      WhatIfCubit(ScreenFactory.loadBenchmarkHistory());

  @override
  State<WhatIfHost> createState() => _WhatIfHostState();
}

class _WhatIfHostState extends State<WhatIfHost> {
  /// A sessão cuja aba já foi aberta. Sem ela, a carteira muda sem criar o cubit
  /// nem pedir o índice.
  (String, bool)? _opened;

  @override
  Widget build(BuildContext context) {
    final session = context.select<PortfolioFeed, (String, bool)>(
      (feed) => (feed.state.ownerId, feed.state.isAuthenticated),
    );
    WhatIfReading reading(PortfolioView view) =>
        WhatIfReading.of(view, now: widget.now());
    return BlocProvider<WhatIfCubit>(
      key: ValueKey(session),
      create: (context) {
        _opened = session;
        return widget.create()
          ..portfolioChanged(reading(context.read<PortfolioFeed>().state));
      },
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            whatIfFields(before) != whatIfFields(after),
        listener: (context, view) {
          if (_opened == session &&
              (view.ownerId, view.isAuthenticated) == session) {
            context.read<WhatIfCubit>().portfolioChanged(reading(view));
          }
        },
        child: widget.child,
      ),
    );
  }
}

InsightTabState<WhatIfView> _source(BuildContext context) {
  final pending = context.select((PortfolioFeed feed) => feed.state.pending);
  void retry() {
    final feed = context.read<PortfolioFeed>().state;
    final cubit = context.read<WhatIfCubit>();
    // Sem cenário nenhum, pode ter faltado o CDI, que vem com a carteira.
    if (feed.unavailable || cubit.state is! WhatIfReady) {
      context.read<PortfolioRefresh>().retry(feed);
    }
    cubit.retryIndex();
  }

  return switch (context.watch<WhatIfCubit>().state) {
    WhatIfLoading() => const InsightTabLoading(),
    WhatIfPartial() => InsightTabPartial(onRetry: retry, retrying: pending),
    WhatIfFailure(:final retrying) => InsightTabFailure(
      onRetry: retry,
      retrying: retrying || pending,
    ),
    WhatIfReady(
      :final view,
      :final stale,
      :final retrying,
      :final ibovFailed,
    ) =>
      InsightTabReady(
        view,
        onRetry: stale ? retry : null,
        retrying: retrying || stale && pending,
        missing: ibovFailed ? WhatIfCopy.ibovMissing : null,
      ),
  };
}
