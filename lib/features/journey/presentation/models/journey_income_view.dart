import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_income_stairs.dart';
import 'package:equatable/equatable.dart';

/// O menor degrau que a renda mensal ainda não cobre.
class JourneyNextStep extends Equatable {
  const JourneyNextStep({
    required this.label,
    required this.percent,
    this.fromGoal = false,
  });

  final String label;

  /// Derivado da meta, como "25% da meta" e "Independência". O texto é o seco
  /// nas duas vozes.
  final bool fromGoal;

  /// Quanto a renda média cobre do degrau, arredondado para baixo: 100 só
  /// depois de cobrir.
  final int percent;

  int get missing => 100 - percent;

  String text(CntVoiceCopy voice) =>
      voice.nextIncomeStep(missing, label, fromGoal: fromGoal);

  @override
  List<Object?> get props => [label, percent, fromGoal];
}

/// Um ativo da bola de neve.
class JourneySnowball extends Equatable {
  const JourneySnowball({
    required this.ticker,
    required this.magicPct,
    required this.incomePct,
  });

  final String ticker;

  /// Cotas atuais sobre o Magic Number. Pode passar de 100. Revela a quantidade
  /// de cotas: some com os valores ocultos.
  final int magicPct;

  /// Proventos recebidos sobre a posição. Continua visível.
  final int incomePct;

  @override
  List<Object?> get props => [ticker, magicPct, incomePct];
}

/// A aba Renda, com tudo calculado.
class JourneyIncomeView {
  const JourneyIncomeView({
    required this.averageBrl,
    required this.steps,
    required this.lastCovered,
    required this.climb,
    required this.next,
    required this.snowball,
  });

  /// Média mensal dos proventos recebidos em 12 meses.
  final double averageBrl;

  /// Do menor ao maior.
  final List<CntIncomeStair> steps;

  /// Último degrau coberto. -1 quando nenhum está.
  final int lastCovered;

  /// Quanto da subida para o próximo degrau já foi feito, de 0 a 1.
  final double climb;

  /// Nulo quando todos estão cobertos.
  final JourneyNextStep? next;

  /// Do maior percentual do Magic Number ao menor.
  final List<JourneySnowball> snowball;
}
