import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';

/// Same consolidated receipts for the ledger and the open positions.
List<PortfolioTransactionEntity> consolidatedTransactions(
  DividendsConsolidatedSummaryEntity bffDivs,
  List<PortfolioTransactionEntity> transactions,
  String ownerId,
) {
  final nowUtc = DateTime.now().toUtc();
  final nonIncomeTxs = transactions.where((tx) => !tx.type.isIncome).toList();
  final bffEntries = bffDivs.entries.map((e) {
    final txType = switch (e.type.toUpperCase()) {
      'JCP' => TransactionType.jcp,
      'RENDIMENTO' => TransactionType.rendimento,
      _ => TransactionType.dividendo,
    };
    return PortfolioTransactionEntity(
      id: e.id.isNotEmpty ? e.id : 'bff_div_${e.ticker}_${e.date}',
      ownerId: ownerId,
      date: e.date,
      group: TransactionGroup.renda,
      type: txType,
      ticker: e.ticker,
      assetClass: e.assetClass,
      quantity: e.quantity,
      unitPrice: e.unitAmountNative,
      currency: CurrencyCode.fromContract(e.currency),
      totalBrl: e.netTotalBrl,
      feesBrl: 0.0,
      status: e.status.trim().isEmpty ? 'Pago' : e.status,
      notes: e.label.isNotEmpty ? e.label : 'Provento consolidado',
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );
  });
  final seen = bffDivs.entries.map((e) => e.id).toSet();
  return [
    ...nonIncomeTxs,
    ...bffEntries,
    if (bffDivs.incomeBook?['complete'] == false)
      ...transactions.where(
        (tx) =>
            tx.type.isIncome &&
            !seen.contains(tx.id) &&
            !['Cancelado', 'Cancelada'].contains(tx.status),
      ),
  ];
}
