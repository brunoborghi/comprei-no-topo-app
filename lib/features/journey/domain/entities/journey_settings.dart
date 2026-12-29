import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:equatable/equatable.dart';

/// O que a pessoa escolheu na Travessia, gravado na conta.
final class JourneySettings extends Equatable {
  const JourneySettings({required this.ownerId, this.incomeSteps = const []});

  /// De quem é a leitura. A gravação recusa outra conta.
  final String ownerId;

  /// Só os degraus próprios.
  final List<IncomeStep> incomeSteps;

  @override
  List<Object?> get props => [ownerId, incomeSteps];
}
