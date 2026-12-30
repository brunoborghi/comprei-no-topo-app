import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:equatable/equatable.dart';

/// Por que uma movimentação não se corrige nem se exclui à mão. A API repete a
/// conferência e tem a última palavra.
enum TransactionLock {
  imported('imported'),
  pendingQuote('plan_pending'),
  conversion('conversion');

  const TransactionLock(this.contractValue);
  final String contractValue;

  static TransactionLock? of(PortfolioTransactionEntity tx) {
    final external = (tx.externalId ?? '').trim();
    if (external.isEmpty) {
      return tx.group == TransactionGroup.conversao ? conversion : null;
    }
    return external.endsWith(':pendente') ? pendingQuote : imported;
  }
}

enum CorrectionIssue { date, quantity, total, fees }

/// Os sete campos que a API troca. Vão sempre juntos: um campo nulo significa
/// que a movimentação não o tem.
final class TransactionCorrection extends Equatable {
  const TransactionCorrection({
    required this.date,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    required this.totalBrl,
    required this.feesBrl,
    required this.notes,
  });

  factory TransactionCorrection.of(PortfolioTransactionEntity tx) =>
      TransactionCorrection(
        date: tx.date,
        type: tx.type,
        quantity: tx.quantity,
        unitPrice: tx.unitPrice,
        totalBrl: tx.totalBrl,
        feesBrl: tx.feesBrl,
        notes: tx.notes.trim(),
      );

  final String date;
  final TransactionType type;
  final double? quantity, unitPrice;
  final double totalBrl, feesBrl;
  final String notes;

  /// Tipos que a movimentação pode passar a ter.
  static List<TransactionType> typesFor(PortfolioTransactionEntity tx) => [
    for (final type in TransactionType.values)
      if (type == tx.type ||
          ((tx.ticker ?? '').trim().isEmpty
              ? const [
                  TransactionType.aporte,
                  TransactionType.retirada,
                  TransactionType.taxaCorretagem,
                ].contains(type)
              : type != TransactionType.amortizacao ||
                    tx.assetClass == AssetClass.rendaFixa))
        type,
  ];

  /// O que a API recusaria. O que já era exceção na original pode ficar.
  static Set<CorrectionIssue> check(
    PortfolioTransactionEntity original, {
    required String? date,
    required TransactionType type,
    required double? quantity,
    required double? total,
    required double? fees,
  }) {
    final changed = type != original.type;
    final event =
        type == TransactionType.desdobramento ||
        type == TransactionType.grupamento ||
        type == TransactionType.bonificacao;
    final needsUnits =
        type == TransactionType.compra ||
        type == TransactionType.venda ||
        (event && (original.eventFactor ?? 0) <= 0);
    return {
      if (date == null) CorrectionIssue.date,
      if (needsUnits &&
          (quantity ?? 0) <= 0 &&
          (changed || (original.quantity ?? 0) > 0))
        CorrectionIssue.quantity,
      if (total == null ||
          total < 0 ||
          (total == 0 && !event && (changed || original.totalBrl != 0)))
        CorrectionIssue.total,
      if (fees == null || fees < 0) CorrectionIssue.fees,
    };
  }

  Map<String, Object?> toContract() => {
    'date': date,
    'type': type.label,
    'quantity': quantity,
    'unitPrice': unitPrice,
    'totalBrl': totalBrl,
    'feesBrl': feesBrl,
    'notes': notes,
  };

  @override
  List<Object?> get props => [
    date,
    type,
    quantity,
    unitPrice,
    totalBrl,
    feesBrl,
    notes,
  ];
}
