import 'package:equatable/equatable.dart';

/// O resumo da Travessia que pode acompanhar o pedido do boletim. Só tipos de
/// marco, datas, tickers, percentuais e contagens. Não há campo para valor em
/// reais, saldo, quantidade nem nome de degrau, e nenhum pode ser criado: ver
/// `travessia-5-narracao`.
final class JourneyDigest extends Equatable {
  const JourneyDigest({
    required this.pins,
    required this.playful,
    this.crossing,
    this.overcome,
    this.streakMonths,
    this.nextStepPct,
  });

  static const maxPins = 8, maxAgeDays = 90;

  /// Do mais recente ao mais antigo.
  final List<JourneyDigestPin> pins;

  /// Compras em travessia e topos superados. Nulos até os preços chegarem.
  final int? crossing, overcome;

  /// Meses seguidos com aporte.
  final int? streakMonths;

  /// Quanto do próximo degrau da renda já foi coberto, de 0 a 100.
  final int? nextStepPct;

  /// O tom descontraído está ligado.
  final bool playful;

  @override
  List<Object?> get props => [
    pins,
    crossing,
    overcome,
    streakMonths,
    nextStepPct,
    playful,
  ];
}

final class JourneyDigestPin extends Equatable {
  const JourneyDigestPin({
    required this.kind,
    required this.date,
    this.ticker,
    this.pct,
    this.count,
  });

  /// O nome do tipo de marco, que não muda.
  final String kind;

  /// Dia em UTC.
  final DateTime date;
  final String? ticker;
  final double? pct;

  /// Meses ou anos, conforme [kind]. Nunca quantidade de cotas.
  final int? count;

  @override
  List<Object?> get props => [kind, date, ticker, pct, count];
}
