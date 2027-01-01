import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/behavior_mirror.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/bloc/mirror_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/mirror_copy.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/mirror_view.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_tops_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/usecases/load_journey_candles.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_reading.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// A fonte da aba Espelho.
InsightTabState<MirrorView> mirrorSource(BuildContext context) {
  void retryWallet() => context.read<PortfolioRefresh>().retry(
    context.read<PortfolioFeed>().state,
  );
  bool pending() => context.select((PortfolioFeed feed) => feed.state.pending);
  return switch (context.select((MirrorCubit cubit) => cubit.state)) {
    MirrorLoading() => const InsightTabLoading(),
    MirrorEmpty() => const InsightTabEmpty(),
    MirrorPartial() => InsightTabPartial(
      onRetry: retryWallet,
      retrying: pending(),
    ),
    MirrorFailure() => InsightTabFailure(
      onRetry: retryWallet,
      retrying: pending(),
    ),
    final MirrorReady ready => InsightTabReady(
      MirrorView(
        purchases: ready.purchases,
        readings: ready.readings,
        skipped: ready.skipped,
      ),
      onRetry: ready.stale
          ? retryWallet
          : ready.failedPrices > 0
          ? context.read<MirrorCubit>().retryPrices
          : null,
      retrying: ready.retrying,
      missing: ready.stale || ready.failedPrices == 0
          ? null
          : MirrorCopy.pricesMissing(ready.failedPrices),
    ),
  };
}

/// O dono do que a aba lê, acima da página.
Widget mirrorHost(Widget child) => MirrorHost(child: child);

/// Cria, alimenta e encerra o [MirrorCubit]. Os preços são os da Travessia, com a
/// memória de sessão dela, e só são lidos com a aba Espelho à vista.
class MirrorHost extends StatefulWidget {
  const MirrorHost({
    super.key,
    required this.child,
    this.create = ScreenFactory.mirrorCubit,
    this.candles = ScreenFactory.loadJourneyCandles,
    this.now = DateTime.now,
  });

  final Widget child;
  final MirrorCubit Function() create;
  final LoadJourneyCandles? Function() candles;
  final DateTime Function() now;

  @override
  State<MirrorHost> createState() => _MirrorHostState();
}

class _MirrorHostState extends VisibleScreenState<MirrorHost> {
  late final _cubit = widget.create();
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _show(context.read<PortfolioFeed>().state);
  }

  @override
  void didChangeDependencies() {
    final tab = GoRouterState.of(context).uri.queryParameters['tab'];
    _open = InsightTab.parse(tab) == InsightTab.espelho;
    super.didChangeDependencies();
    _cubit.setVisible(screenVisible && _open);
  }

  @override
  void visibilityChanged() => _cubit.setVisible(screenVisible && _open);

  void _show(PortfolioView view) {
    final input = journeyReading(view, now: widget.now()).input;
    _cubit.show((
      ownerId: view.ownerId,
      authenticated: view.isAuthenticated,
      revision: view.snapshot.revision,
      unavailable: view.unavailable,
      input: input == null ? null : _input(view, input),
      prices: ({retryFailed = false}) => input == null
          ? const Stream.empty()
          : _prices(view, input, retryFailed: retryFailed),
    ));
  }

  static MirrorInput _input(PortfolioView view, JourneyInput input) {
    // O retorno de cada mês é o dos Achados e das Perguntas.
    final returns = {
      for (final month
          in view.snapshot.managementReturns.primary?.months ??
              const <ManagementMonth>[])
        if (month.available && !month.provisional) month.month: month.returnPct,
    };
    return MirrorInput(
      transactions: [for (final (_, tx) in input.settled) tx],
      months: [
        for (final balance in input.balances)
          (
            month: balance.month,
            contribution: balance.contribution,
            returnPct: returns[balance.month],
          ),
      ],
      positions: [
        for (final asset in view.snapshot.assets)
          if (asset.quantity > 0 || asset.balanceBrl > 0)
            (
              ticker: asset.ticker,
              weightPct: asset.lacksValuation ? null : asset.weightPct,
            ),
      ],
      now: input.now,
    );
  }

  /// Cada compra avaliada perto da máxima tem uma travessia, em qualquer
  /// situação. É a conta de `readPurchases`, já feita por [LoadJourneyCandles].
  Stream<MirrorPrices> _prices(
    PortfolioView view,
    JourneyInput input, {
    required bool retryFailed,
  }) {
    final candles = widget.candles(), revision = view.snapshot.revision;
    if (candles == null || revision == null) {
      return Stream.value(const MirrorPrices(assessed: 0, nearHigh: 0));
    }
    final assets = view.snapshot.assets;
    final purchases = tickersWithPurchases([
      for (final (_, tx) in input.settled) tx,
    ], assets).fold(0, (sum, asset) => sum + asset.purchases);
    return candles(
          input,
          ownerId: view.ownerId,
          revision: revision,
          assets: assets,
          reload: retryFailed ? JourneyReload.failed : JourneyReload.missing,
        )
        .where((evaluation) => evaluation.finished)
        .map(
          (evaluation) => MirrorPrices(
            assessed: purchases - evaluation.notEvaluated,
            nearHigh: evaluation.tops.fold(
              0,
              (sum, asset) => sum + asset.crossings.length,
            ),
            failed: evaluation.failed.length,
          ),
        );
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PortfolioFeed, PortfolioView>(
        // O peso das posições acompanha a cotação.
        listenWhen: (before, after) =>
            journeyFields(before) != journeyFields(after) ||
            !identical(before.snapshot.assets, after.snapshot.assets),
        listener: (_, view) => _show(view),
        child: BlocProvider.value(value: _cubit, child: widget.child),
      );
}
