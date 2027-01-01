import 'package:equatable/equatable.dart';

enum WhatIfId {
  cdi('cdi'),
  ibov('ibov');

  const WhatIfId(this.id);
  final String id;
}

/// O patrimônio e o do cenário no fim de um mês, em reais.
typedef WhatIfMonth = ({
  DateTime month,
  double portfolioBrl,
  double scenarioBrl,
});

/// Os mesmos aportes em outro rendimento.
final class WhatIf extends Equatable {
  const WhatIf({
    required this.id,
    required this.months,
    required this.differencePct,
    this.partial = false,
  });

  final WhatIfId id;

  /// Em ordem. O primeiro mês é aquele desde quando a comparação vale.
  final List<WhatIfMonth> months;

  /// Quanto a carteira está acima do cenário, em porcento dele. Negativo abaixo.
  final double differencePct;

  /// Falta o índice de um mês, e a comparação começa depois dele.
  final bool partial;

  @override
  List<Object?> get props => [id, months, differencePct, partial];
}
