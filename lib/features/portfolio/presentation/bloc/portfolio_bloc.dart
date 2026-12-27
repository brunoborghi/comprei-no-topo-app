import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_command_coordinator.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/record_transaction_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/usecases/save_class_targets_usecase.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'portfolio_commands.dart';
import 'portfolio_quotes.dart';
import 'portfolio_reader.dart';
import 'portfolio_session.dart';

export 'portfolio_commands.dart' show portfolioDayInBrasilia;

@lazySingleton
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  PortfolioBloc(
    PortfolioRepository repository,
    MarketQuotesRepository market,
    PortfolioValuationService valuation,
    RecordTransactionUseCase record,
    SaveClassTargetsUseCase targets,
    PortfolioCommandCoordinator queue,
  ) : super(const PortfolioState()) {
    _session = PortfolioSession(() => state, add, () => isClosed);
    final quotes = PortfolioQuotes(_session, market, valuation);
    final reader = PortfolioReader(
      _session,
      quotes,
      repository,
      valuation,
      queue,
    );
    _commands = PortfolioCommands(
      _session,
      quotes,
      queue,
      repository,
      valuation,
      record,
      targets,
    );

    on<PortfolioSubscriptionRequested>(
      reader.subscribe,
      transformer: restartable(),
    );
    on<PortfolioLiveQuotesRequested>(quotes.refresh);
    on<PortfolioListedAssetsHydrationRequested>(
      quotes.hydrate,
      transformer: sequential(),
    );
    on<PortfolioCommand>(_commands.dispatch);
    on<PortfolioFeedbackCleared>(_onFeedbackCleared);
  }

  late final PortfolioSession _session;
  late final PortfolioCommands _commands;

  String newAttemptId() => _commands.newAttemptId();
  TransactionDraft? get recoverableDraft =>
      _session.drafts[state.ownerId];
  void discardDraft(String ownerId) => _session.drafts.remove(ownerId);

  void _onFeedbackCleared(
    PortfolioFeedbackCleared event,
    Emitter<PortfolioState> emit,
  ) {
    emit(
      state.copyWith(
        clearFeedback: true,
        clearError: true,
        clearResetBackup: true,
      ),
    );
  }
}
