import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:equatable/equatable.dart';

/// Situação do imposto guardada no fechamento. O nome vai para o contrato do
/// Firestore e não muda.
enum ClosingTax {
  paid,
  due,
  below,
  none;

  /// Nada em aberto.
  bool get clear => this != due;

  static ClosingTax? parse(Object? raw) =>
      values.where((value) => value.name == raw).firstOrNull;
}

/// O que um fechamento guarda, além da data. Só situações, um percentual e
/// códigos de ativo: nenhum valor em reais nem quantidade.
final class ClosingRecord extends Equatable {
  const ClosingRecord({
    this.balanced,
    this.maxGapPp,
    this.tax,
    this.magic = const [],
  });

  static const maxMagic = 60;

  static final _ticker = RegExp(r'^[A-Z0-9.\-]{1,20}$');

  /// O código cabe no contrato do Firestore.
  static bool isTicker(String ticker) => _ticker.hasMatch(ticker);

  /// Todas as classes a até cinco pontos da meta. Nulo sem meta ou sem os pesos.
  final bool? balanced;

  /// O maior desvio de uma classe, de 0 a 100.
  final double? maxGapPp;

  /// Nulo quando não foi possível conferir.
  final ClosingTax? tax;

  /// Os ativos com o Magic Number atingido.
  final List<String> magic;

  /// Dentro dos limites do contrato do Firestore.
  bool get isValid =>
      (maxGapPp == null || maxGapPp! >= 0 && maxGapPp! <= 100) &&
      magic.length <= maxMagic &&
      magic.every(isTicker);

  @override
  List<Object?> get props => [balanced, maxGapPp, tax, magic];
}

/// Um mês fechado.
final class MonthClosing extends Equatable {
  const MonthClosing({
    required this.month,
    required this.closedAt,
    this.record = const ClosingRecord(),
  });

  /// `AAAA-MM`.
  final String month;

  /// O instante do fechamento. Nulo se o gravado não tem data: o mês continua
  /// fechado, mas não data um marco.
  final DateTime? closedAt;
  final ClosingRecord record;

  @override
  List<Object?> get props => [month, closedAt, record];
}

/// Os meses que podem ser fechados.
abstract final class ClosingMonths {
  /// A conta guarda os mais recentes.
  static const maxKept = 60;

  static String key(int index) =>
      '${index ~/ 12}-${'${index % 12 + 1}'.padLeft(2, '0')}';

  static int? index(String month) => ManagementReport.monthIndex(month);

  /// O mês que acabou por último, no dia [now].
  static int latest(DateTime now) => now.year * 12 + now.month - 2;

  /// Só o mês que acabou e o anterior a ele.
  static bool allows(String month, DateTime now) => switch (index(month)) {
    final i? => i == latest(now) || i == latest(now) - 1,
    null => false,
  };
}
