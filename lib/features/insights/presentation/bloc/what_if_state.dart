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

final class WhatIfFailure extends WhatIfState {
  const WhatIfFailure();
}

/// Vazio quando a carteira não tem aporte para comparar.
final class WhatIfReady extends WhatIfState {
  const WhatIfReady(this.scenarios);

  final List<WhatIf> scenarios;

  @override
  List<Object?> get props => [scenarios];
}
