import 'package:equatable/equatable.dart';

/// Um pedido do boletim visto pela Travessia. [digest] é nulo quando ela não
/// está pronta: o pedido segue sem ele. [deliver] recebe a nota já conferida, ou
/// nulo quando o boletim veio sem uma. Depois de trocar a sessão, não faz nada.
typedef JourneyNarrationRequest = ({
  JourneyDigest? digest,
  void Function(String? note, DateTime generatedAt) deliver,
});

/// Abre a narração de um pedido que leva [sentTickers].
typedef JourneyNarrator = JourneyNarrationRequest Function(
  List<String> sentTickers,
);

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

/// `journey` dos pedidos do boletim e da carta. O que não se sabe não vai.
Map<String, dynamic> journeyDigestJson(JourneyDigest digest) => {
  'pins': [
    for (final pin in digest.pins)
      {
        'kind': pin.kind,
        'date': pin.date.toIso8601String().substring(0, 10),
        'ticker': ?pin.ticker,
        'pct': ?pin.pct,
        'count': ?pin.count,
      },
  ],
  'crossing': ?digest.crossing,
  'overcome': ?digest.overcome,
  'streakMonths': ?digest.streakMonths,
  'nextStepPct': ?digest.nextStepPct,
  'playful': digest.playful,
};
