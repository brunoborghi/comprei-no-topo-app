import 'package:comprei_no_topo_app/features/journey/domain/entities/income_step.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:equatable/equatable.dart';

/// O que a pessoa escolheu na Travessia, gravado na conta.
final class JourneySettings extends Equatable {
  const JourneySettings({
    required this.ownerId,
    this.incomeSteps = const [],
    this.closings = const [],
  });

  /// De quem é a leitura. A gravação recusa outra conta.
  final String ownerId;

  /// Só os degraus próprios.
  final List<IncomeStep> incomeSteps;

  /// Do mês mais antigo ao mais recente, no máximo [ClosingMonths.maxKept].
  final List<MonthClosing> closings;

  @override
  List<Object?> get props => [ownerId, incomeSteps, closings];
}
