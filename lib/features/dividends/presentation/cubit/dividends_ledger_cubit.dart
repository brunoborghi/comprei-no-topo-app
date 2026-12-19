import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

final class DividendsLedgerState extends Equatable {
  const DividendsLedgerState({
    this.selectedGroup,
    this.searchQuery = '',
    this.filteredTransactions = const [],
    this.summary,
  });

  final TransactionGroup? selectedGroup;
  final String searchQuery;
  final List<PortfolioTransactionEntity> filteredTransactions;
  final DividendsSummaryEntity? summary;

  @override
  List<Object?> get props => [
        selectedGroup,
        searchQuery,
        filteredTransactions,
        summary,
      ];
}

@injectable
class DividendsLedgerCubit extends Cubit<DividendsLedgerState> {
  DividendsLedgerCubit(this._analyticsService)
      : super(const DividendsLedgerState());

  final DividendsAnalyticsService _analyticsService;

  List<PortfolioAssetEntity> _assets = const [];
  List<PortfolioTransactionEntity> _transactions = const [];

  void syncPortfolioData({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    DateTime? now,
  }) {
    _assets = assets;
    _transactions = transactions;
    _recompute(now: now);
  }

  void setGroupFilter(TransactionGroup? group) {
    emit(
      DividendsLedgerState(
        selectedGroup: group,
        searchQuery: state.searchQuery,
        filteredTransactions: _analyticsService.filterLedger(
          transactions: _transactions,
          group: group,
          query: state.searchQuery,
        ),
        summary: state.summary,
      ),
    );
  }

  void setSearchQuery(String query) {
    emit(
      DividendsLedgerState(
        selectedGroup: state.selectedGroup,
        searchQuery: query,
        filteredTransactions: _analyticsService.filterLedger(
          transactions: _transactions,
          group: state.selectedGroup,
          query: query,
        ),
        summary: state.summary,
      ),
    );
  }

  void _recompute({DateTime? now}) {
    final summary = _analyticsService.computeSummary(
      assets: _assets,
      transactions: _transactions,
      now: now,
    );
    final filtered = _analyticsService.filterLedger(
      transactions: _transactions,
      group: state.selectedGroup,
      query: state.searchQuery,
    );
    emit(
      DividendsLedgerState(
        selectedGroup: state.selectedGroup,
        searchQuery: state.searchQuery,
        filteredTransactions: filtered,
        summary: summary,
      ),
    );
  }
}
