part of 'what_if_cubit.dart';

sealed class WhatIfState extends Equatable {
  const WhatIfState();

  @override
  List<Object?> get props => const [];
}

/// Falta a carteira ou o índice.
final class WhatIfLoading extends WhatIfState {
  const WhatIfLoading();
}

/// A leitura não cobre a história inteira: a conta sairia errada.
final class WhatIfPartial extends WhatIfState {
  const WhatIfPartial();
}

final class WhatIfFailure extends WhatIfState {
  const WhatIfFailure({this.retrying = false});

  final bool retrying;

  @override
  List<Object?> get props => [retrying];
}

/// Vazio quando a carteira não tem aporte para comparar.
final class WhatIfReady extends WhatIfState {
  WhatIfReady(
    List<WhatIf> scenarios, {
    this.stale = false,
    this.retrying = false,
    this.ibovFailed = false,
  }) : view = WhatIfView(List.unmodifiable(scenarios));

  final WhatIfView view;

  /// O Ibovespa não veio ou a releitura da carteira falhou.
  final bool stale, retrying;

  /// Só o Ibovespa faltou: a carteira e o CDI estão em dia.
  final bool ibovFailed;

  @override
  List<Object?> get props => [view, stale, retrying, ibovFailed];
}
