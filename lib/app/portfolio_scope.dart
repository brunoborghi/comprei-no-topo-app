import 'package:comprei_no_topo_app/app/insights/asset.dart';
import 'package:comprei_no_topo_app/app/position_chart.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/contracts/screen_reload.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_asset_analysis_card.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/plan_statement_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_candles.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/transaction_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_amendment.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

/// One portfolio per app. The feed is a view of the same BLoC, without a
/// second state, subscription to the repository or network timer.
class AppPortfolioScope extends MultiProvider {
  AppPortfolioScope.value({
    required PortfolioBloc value,
    super.key,
    super.child,
  }) : super(
         providers: [
           BlocProvider<PortfolioBloc>.value(value: value),
           Provider<AssetDestinations>.value(
             value: const AssetDestinations(
               compose: QuickComposerSheet.show,
               details: SecurityRaioXPane.new,
               amend: TransactionActions.new,
               planStatement: PlanStatementSheet.show,
             ),
           ),
           Provider<AssetAnalysisBuilder>.value(value: AiAssetAnalysisCard.new),
           Provider<PositionChartBuilder>.value(value: positionChart),
           Provider<AssetInsightBuilders>.value(value: assetInsights),
           InheritedProvider<PortfolioFeed>.value(
             value: PortfolioFeed(value),
             startListening: (element, feed) {
               final subscription = feed.stream.listen(
                 (_) => element.markNeedsNotifyDependents(),
               );
               return subscription.cancel;
             },
           ),
           RepositoryProvider<PortfolioProducts>.value(value: _Products(value)),
           RepositoryProvider<PortfolioEntries>.value(value: _Entries(value)),
           RepositoryProvider<PortfolioRefresh>.value(value: _Refresh(value)),
           RepositoryProvider<ScreenReload>.value(value: _Reload(value)),
           RepositoryProvider<PortfolioMaintenance>.value(
             value: _Maintenance(value),
           ),
           RepositoryProvider<PortfolioRecovery>.value(value: _Recovery(value)),
         ],
       );
}

bool _sameSession(PortfolioBloc bloc, PortfolioView origin) =>
    bloc.state.ownerId == origin.ownerId &&
    bloc.state.isAuthenticated == origin.isAuthenticated;

final class _Refresh implements PortfolioRefresh {
  const _Refresh(this._bloc);
  final PortfolioBloc _bloc;

  @override
  void retry(PortfolioView origin) {
    if (!_bloc.state.readInProgress) _reload(origin);
  }

  // A read started before the import may return the old ledger. The BLoC's
  // restartable subscription replaces that read with a post-write snapshot.
  @override
  void reloadAfterImport(PortfolioView origin) => _reload(origin);

  void _reload(PortfolioView origin) {
    if (!_sameSession(_bloc, origin)) return;
    final current = _bloc.state;
    _bloc.add(
      PortfolioSubscriptionRequested(
        ownerId: current.ownerId,
        isAuthenticated: current.isAuthenticated,
      ),
    );
  }

  @override
  void requestQuotes({
    Set<MarketKind>? markets,
    List<String> symbols = const [],
  }) => _bloc.add(
    PortfolioLiveQuotesRequested(markets: markets, symbols: symbols),
  );
}

final class _Reload implements ScreenReload {
  const _Reload(this._bloc);
  final PortfolioBloc _bloc;

  /// Uma leitura sem resposta não prende o indicador na tela.
  static const _patience = Duration(seconds: 30);

  @override
  Future<void> reload() async {
    final origin = _bloc.state;
    if (!origin.isAuthenticated || _bloc.isClosed) return;
    final settled = _bloc.stream
        .firstWhere(
          (next) =>
              !_sameSession(_bloc, origin) ||
              !next.readInProgress &&
                  (next.status == PortfolioLoadStatus.ready ||
                      next.status == PortfolioLoadStatus.failure),
          orElse: () => _bloc.state,
        )
        .timeout(_patience, onTimeout: () => _bloc.state);
    _Refresh(_bloc).retry(origin);
    await settled;
    // As cotações só são aceitas depois da leitura da carteira.
    if (!_bloc.isClosed && _sameSession(_bloc, origin)) {
      _bloc.add(const PortfolioLiveQuotesRequested());
    }
  }
}

final class _Maintenance implements PortfolioMaintenance {
  const _Maintenance(this._bloc);
  final PortfolioBloc _bloc;

  @override
  void reconcile(PortfolioView origin) {
    if (_sameSession(_bloc, origin)) {
      _bloc.add(const PortfolioReconcileRequested());
    }
  }
}

final class _Recovery implements PortfolioRecovery {
  const _Recovery(this._bloc);
  final PortfolioBloc _bloc;

  @override
  String? backupFor(PortfolioView origin) =>
      _sameSession(_bloc, origin) && identical(_bloc.state, origin)
      ? _bloc.state.lastResetBackupJson
      : null;

  @override
  void reset(
    PortfolioView origin, {
    required String confirmPhrase,
    required String preview,
  }) {
    final current = _bloc.state;
    final snapshot = current.snapshot;
    if (!_sameSession(_bloc, origin) ||
        !current.isAuthenticated ||
        snapshot.revision == null ||
        snapshot.revision != origin.snapshot.revision ||
        (snapshot.restoreId ?? snapshot.resetPreview) != preview) {
      return;
    }
    _bloc.add(
      PortfolioResetRequested(confirmPhrase: confirmPhrase, preview: preview),
    );
  }
}

final class _Products implements PortfolioProducts {
  const _Products(this._bloc);
  final PortfolioBloc _bloc;

  @override
  void saveCustomProduct(CustomProductEntity product) {
    if (product.ownerId == _bloc.state.ownerId) {
      _bloc.add(PortfolioCustomProductSaved(product));
    }
  }

  @override
  void updateValuation(
    PortfolioView origin, {
    required String ticker,
    double? manualBalanceBrl,
    bool clearManualBalance = false,
    YieldCurveConfig? yieldCurve,
  }) {
    if (!_sameSession(_bloc, origin)) return;
    _bloc.add(
      PortfolioAssetValuationUpdated(
        ticker: ticker,
        manualBalanceBrl: manualBalanceBrl,
        clearManualBalance: clearManualBalance,
        yieldCurve: yieldCurve,
      ),
    );
  }
}

final class _Entries implements PortfolioEntries {
  const _Entries(this._bloc);
  final PortfolioBloc _bloc;

  @override
  String newAttemptId() => _bloc.newAttemptId();

  @override
  TransactionDraft? get recoverableDraft => _bloc.recoverableDraft;

  @override
  void discardDraft(String ownerId) {
    if (_bloc.state.ownerId == ownerId &&
        _bloc.state.transactionStatus != PortfolioTransactionStatus.uncertain) {
      _bloc.discardDraft(ownerId);
    }
  }

  @override
  void record(TransactionDraft draft) {
    final current = _bloc.state;
    if (draft.originOwnerId != current.ownerId ||
        draft.originAuthenticated != current.isAuthenticated ||
        (draft.newCustomProduct != null &&
            draft.newCustomProduct!.ownerId != current.ownerId)) {
      return;
    }
    _bloc.add(PortfolioTransactionRecorded(draft));
  }

  @override
  void amend(TransactionAmendment amendment) {
    if (amendment.originOwnerId == _bloc.state.ownerId) {
      _bloc.add(PortfolioTransactionAmended(amendment));
    }
  }
}
