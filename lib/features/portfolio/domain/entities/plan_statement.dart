import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// Hoje a API lê um só emissor.
const planStatementSource = 'ifm';

/// Como o extrato entra no livro.
enum PlanStatementMode {
  /// Só acrescenta os meses que faltam.
  append,

  /// Troca os lançamentos em reais do plano pelos do extrato.
  migrate,
}

/// O PDF escolhido. Vive só na memória, enquanto o fluxo está aberto.
final class PlanStatementFile {
  const PlanStatementFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;

  /// O limite da API.
  static const maxBytes = 5 * 1024 * 1024;

  static bool hasPdfName(String name) => name.toLowerCase().endsWith('.pdf');

  /// O arquivo começa com `%PDF-`. O nome sozinho não prova o conteúdo.
  static bool isPdf(Uint8List bytes) =>
      bytes.length >= 5 && String.fromCharCodes(bytes.take(5)) == '%PDF-';

  /// Sem conteúdo nem nome: o arquivo é pessoal.
  @override
  String toString() => 'PlanStatementFile';
}

/// Um mês do extrato.
final class PlanStatementMonth extends Equatable {
  const PlanStatementMonth({
    required this.month,
    required this.profile,
    required this.quote,
    required this.balanceBrl,
    required this.units,
    required this.reconciled,
  });

  /// `aaaa-mm`.
  final String month;
  final String profile;
  final double quote, balanceBrl;

  /// Nulo no mês bloqueado: a API devolve zero, que não é uma quantidade.
  final double? units;

  /// O mês fecha com o anterior e pode ser gravado.
  final bool reconciled;

  @override
  List<Object?> get props => [
    month,
    profile,
    quote,
    balanceBrl,
    units,
    reconciled,
  ];
}

enum PlanRowStatus { fresh, recorded, conflict }

/// Um lançamento que o extrato produz.
final class PlanStatementRow extends Equatable {
  const PlanStatementRow({
    required this.date,
    required this.type,
    required this.ticker,
    required this.totalBrl,
    this.quantity,
    this.unitPrice,
    this.notes = '',
    this.status = PlanRowStatus.fresh,
  });

  final String date, type, ticker, notes;
  final double totalBrl;
  final double? quantity, unitPrice;
  final PlanRowStatus status;

  @override
  List<Object?> get props => [
    date,
    type,
    ticker,
    notes,
    totalBrl,
    quantity,
    unitPrice,
    status,
  ];
}

/// Um motivo que impede a gravação.
final class PlanStatementIssue extends Equatable {
  const PlanStatementIssue({
    required this.code,
    this.period = '',
    this.detail = '',
  });

  static const legacyRows = 'legacy_rows';

  final String code;

  /// `aaaa-mm`, `aaaa` na soma do ano, ou vazio quando vale para o arquivo.
  final String period;

  /// Texto da API. Só aparece quando o app não conhece [code].
  final String detail;

  @override
  List<Object?> get props => [code, period, detail];
}

/// O que sai do livro para o extrato entrar.
final class PlanStatementSwap extends Equatable {
  const PlanStatementSwap({
    required this.removedCount,
    required this.pending,
    required this.removedBrl,
    required this.contributedBrl,
  });

  final int removedCount;

  /// Aportes depois da última competência. Ficam em reais até a cota sair.
  final List<PlanStatementRow> pending;

  /// Aportes antes e depois, só dos meses trocados.
  final double removedBrl, contributedBrl;

  double get pendingBrl => pending.fold(0, (sum, row) => sum + row.totalBrl);

  @override
  List<Object?> get props => [
    removedCount,
    pending,
    removedBrl,
    contributedBrl,
  ];
}

/// O que a API leu no extrato e o que mudaria no livro. Nada foi gravado.
final class PlanStatementPreview extends Equatable {
  const PlanStatementPreview({
    required this.source,
    required this.writable,
    required this.months,
    required this.rows,
    required this.quoteCount,
    required this.issues,
    this.through,
    this.ticker,
    this.units,
    this.balanceBrl,
    this.swap,
  });

  final String source;
  final bool writable;
  final List<PlanStatementMonth> months;
  final List<PlanStatementRow> rows;

  /// Cotas lidas no extrato, já guardadas ou não.
  final int quoteCount;
  final List<PlanStatementIssue> issues;

  /// Última competência conciliada, em `aaaa-mm`.
  final String? through;
  final String? ticker;

  /// Nulos sem nenhum mês conciliado.
  final double? units, balanceBrl;
  final PlanStatementSwap? swap;

  PlanStatementMonth? get last =>
      months.where((month) => month.reconciled).lastOrNull;

  Iterable<PlanStatementRow> get newRows =>
      rows.where((row) => row.status == PlanRowStatus.fresh);

  int count(PlanRowStatus status) =>
      rows.where((row) => row.status == status).length;

  double get newRowsBrl => newRows
      .where((row) => row.type == 'Aporte')
      .fold(0, (sum, row) => sum + row.totalBrl);

  /// O plano está lançado em reais. É o único caso que oferece a migração.
  bool get canMigrate =>
      issues.any((issue) => issue.code == PlanStatementIssue.legacyRows);

  /// A API pode dizer que grava e ainda trazer um aviso que o app não espera.
  bool get canImport => writable && issues.isEmpty;

  @override
  List<Object?> get props => [
    source,
    writable,
    months,
    rows,
    quoteCount,
    issues,
    through,
    ticker,
    units,
    balanceBrl,
    swap,
  ];
}

/// Uma gravação confirmada pela pessoa. A repetição usa o mesmo objeto, com a
/// mesma chave, o mesmo arquivo e a mesma revisão.
final class PlanImportAttempt {
  const PlanImportAttempt({
    required this.operationId,
    required this.ownerId,
    required this.revision,
    required this.file,
    required this.mode,
    this.migratedTicker,
  });

  final String operationId, ownerId;

  /// A do livro que a prévia comparou.
  final int revision;
  final PlanStatementFile file;
  final PlanStatementMode mode;

  /// Preenchido quando há lançamentos a devolver em uma reversão.
  final String? migratedTicker;
}

sealed class PlanImportOutcome extends Equatable {
  const PlanImportOutcome();
}

/// O extrato, comparado de novo na gravação, trouxe avisos. Nada foi gravado.
final class PlanImportBlocked extends PlanImportOutcome {
  const PlanImportBlocked(this.preview);
  final PlanStatementPreview preview;

  @override
  List<Object?> get props => [preview];
}

/// A resposta de uma gravação aceita.
final class PlanImportReceipt extends PlanImportOutcome {
  const PlanImportReceipt({
    this.imported,
    this.quotes,
    this.removed,
    this.changed = true,
  });

  /// Nulos quando só o recibo voltou: a gravação vale, as contagens não vieram.
  final int? imported, quotes, removed;

  /// Falso quando o livro já tinha tudo.
  final bool changed;

  @override
  List<Object?> get props => [imported, quotes, removed, changed];
}

/// Uma migração que este aparelho pode desfazer.
final class PlanMigration extends Equatable {
  const PlanMigration({required this.id, required this.ticker});
  final String id, ticker;

  @override
  List<Object?> get props => [id, ticker];
}

final class PlanRevertAttempt {
  const PlanRevertAttempt({
    required this.operationId,
    required this.ownerId,
    required this.revision,
    required this.migration,
  });

  final String operationId, ownerId;
  final int revision;
  final PlanMigration migration;
}

final class PlanRevertReceipt extends Equatable {
  const PlanRevertReceipt({this.restored, this.removed});

  /// Nulos quando só o recibo voltou.
  final int? restored, removed;

  @override
  List<Object?> get props => [restored, removed];
}
