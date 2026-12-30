import 'package:comprei_no_topo_app/features/portfolio/domain/entities/transaction_correction.dart';
import 'package:equatable/equatable.dart';

/// Uma correção ou exclusão conferida pela pessoa, presa à revisão que ela viu.
final class TransactionAmendment extends Equatable {
  const TransactionAmendment({
    required this.attemptId,
    required this.originOwnerId,
    required this.expectedRevision,
    required this.transactionId,
    this.correction,
  });

  final String attemptId, originOwnerId, transactionId;
  final int? expectedRevision;

  /// Nula exclui a movimentação.
  final TransactionCorrection? correction;

  @override
  List<Object?> get props => [
    attemptId,
    originOwnerId,
    expectedRevision,
    transactionId,
    correction,
  ];
}
