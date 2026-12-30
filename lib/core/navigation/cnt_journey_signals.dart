import 'package:flutter/widgets.dart';

/// O que a Travessia já apurou e outras telas citam em um caminho, sem conhecer
/// a funcionalidade. `lib/app` fornece. Nulo é "ainda não se sabe": o caminho
/// não aparece nem reserva espaço.
class CntJourneySignals extends InheritedWidget {
  const CntJourneySignals({
    super.key,
    this.crossings,
    this.missingToNextStepPct,
    required super.child,
  });

  /// Compras em travessia, com todos os preços avaliados.
  final int? crossings;

  /// Quanto falta, em porcento, para a renda cobrir o próximo degrau.
  final int? missingToNextStepPct;

  static CntJourneySignals? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CntJourneySignals>();

  static int? crossingsOf(BuildContext context) => _of(context)?.crossings;

  static int? missingToNextStepOf(BuildContext context) =>
      _of(context)?.missingToNextStepPct;

  @override
  bool updateShouldNotify(CntJourneySignals oldWidget) =>
      crossings != oldWidget.crossings ||
      missingToNextStepPct != oldWidget.missingToNextStepPct;
}
