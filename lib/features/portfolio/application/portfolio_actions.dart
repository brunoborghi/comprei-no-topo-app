import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_amendment.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';

abstract interface class PortfolioMaintenance {
  void reconcile(PortfolioView origin);
}

abstract interface class PortfolioRecovery {
  void reset(
    PortfolioView origin, {
    required String confirmPhrase,
    required String preview,
  });
  String? backupFor(PortfolioView origin);
}

abstract interface class PortfolioProducts {
  void saveCustomProduct(CustomProductEntity product);
  void updateValuation(
    PortfolioView origin, {
    required String ticker,
    double? manualBalanceBrl,
    bool clearManualBalance = false,
    YieldCurveConfig? yieldCurve,
  });
}

abstract interface class PortfolioEntries {
  String newAttemptId();
  TransactionDraft? get recoverableDraft;
  void discardDraft(String ownerId);
  void record(TransactionDraft draft);
  void amend(TransactionAmendment amendment);
}
