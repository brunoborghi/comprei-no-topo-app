import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';

final class PortfolioSession {
  PortfolioSession(this._current, this.add, this.isClosed);
  final PortfolioState Function() _current;
  final void Function(PortfolioEvent) add;
  final bool Function() isClosed;
  PortfolioState get state => _current();
  int epoch = 0;
  int writeVersion = 0;
  final activeOwners = <String>{};
  final unresolvedOwners = <String>{};
  final drafts = <String, TransactionDraft>{};
}
