import 'package:equatable/equatable.dart';

/// Em que pé está um texto pedido à IA. Em todos eles, o que é cálculo continua
/// na tela.
enum InsightAiStatus {
  /// Nada pendente: o texto já veio, ou ainda não foi pedido.
  ready,
  loading,

  /// Desligada pelo administrador.
  off,

  /// O teto do dia foi atingido. Não é falha.
  dailyLimit,
  failed,
}

/// O estado da IA em uma região da tela.
final class InsightAi extends Equatable {
  const InsightAi({this.status = InsightAiStatus.ready, this.remaining});

  final InsightAiStatus status;

  /// Chamadas que restam hoje. Nulo quando não se sabe.
  final int? remaining;

  /// A partir de quantas chamadas restantes a tela avisa.
  static const warnFrom = 3;

  /// Quantas restam, só quando são poucas e ainda há alguma.
  int? get fewRemaining => switch (remaining) {
    final left?
        when left > 0 &&
            left <= warnFrom &&
            status != InsightAiStatus.off &&
            status != InsightAiStatus.dailyLimit =>
      left,
    _ => null,
  };

  /// Há como pedir agora.
  bool get canAsk =>
      status == InsightAiStatus.ready || status == InsightAiStatus.failed;

  @override
  List<Object?> get props => [status, remaining];
}
