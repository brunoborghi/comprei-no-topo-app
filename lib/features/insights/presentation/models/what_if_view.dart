import 'package:comprei_no_topo_app/features/insights/domain/entities/what_if.dart';
import 'package:equatable/equatable.dart';

/// A aba E se. Um cenário sem índice nenhum fica de fora.
final class WhatIfView extends Equatable {
  const WhatIfView(this.scenarios);

  final List<WhatIf> scenarios;

  @override
  List<Object?> get props => [scenarios];
}
