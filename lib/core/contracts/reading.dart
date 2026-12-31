import 'package:equatable/equatable.dart';

/// Por que uma leitura de fundamentos veio sem conteúdo. Nenhum dos dois é erro.
enum ReadingGap {
  /// A fonte não tem o dado agora.
  notAvailable,

  /// A classe do ativo não tem esse dado.
  notApplicable,
}

/// A resposta de uma leitura que pode, por contrato, não ter o que mostrar. A
/// falha de rede ou de servidor fica em `Err`, fora daqui.
sealed class Reading<T> extends Equatable {
  const Reading();

  T? get dataOrNull => switch (this) {
    ReadingReady<T>(:final data) => data,
    ReadingMissing<T>() => null,
  };

  ReadingGap? get gapOrNull => switch (this) {
    ReadingReady<T>() => null,
    ReadingMissing<T>(:final gap) => gap,
  };
}

final class ReadingReady<T> extends Reading<T> {
  const ReadingReady(this.data);
  final T data;

  @override
  List<Object?> get props => [data];
}

final class ReadingMissing<T> extends Reading<T> {
  const ReadingMissing(this.gap);
  final ReadingGap gap;

  @override
  List<Object?> get props => [gap];
}

/// O que um número mede. A máscara dos valores ocultos cobre dinheiro e
/// quantidade da pessoa: [isAmount] separa esses dos percentuais e múltiplos,
/// que ficam sempre visíveis. Preço de mercado e número de empresa ou de fundo
/// são públicos, mesmo sendo dinheiro.
enum ReadingUnit {
  percent,
  multiple,
  brl,
  brlMn,
  brlBn,
  count,
  squareMeters;

  bool get isMoney => this == brl || this == brlMn || this == brlBn;
  bool get isAmount => this != percent && this != multiple;
}
