import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart'
    show CntCrossingStatus;
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';

/// O que a aba Linha mostra, já apurado.
class JourneyLineView {
  const JourneyLineView({required this.points, required this.marks});

  /// Um por mês, em ordem, com a data.
  final List<WealthPoint> points;

  /// De toda a história, do mais recente ao mais antigo.
  final List<JourneyMarkView> marks;
}

/// O que a aba Topos mostra, já apurado.
class JourneyTopsView {
  const JourneyTopsView({
    required this.crossing,
    required this.overcome,
    required this.notEvaluated,
  });

  /// Da mais funda para a mais rasa.
  final List<JourneyCrossingView> crossing;

  /// Do mais recente para o mais antigo.
  final List<JourneyCrossingView> overcome;

  /// Compras sem preço para comparar.
  final int notEvaluated;

  /// Dias da maior travessia já concluída.
  int? get longestDays =>
      overcome.isEmpty ? null : overcome.map((c) => c.days).reduce(math.max);
}

/// Uma compra perto da máxima.
class JourneyCrossingView {
  const JourneyCrossingView({
    required this.ticker,
    required this.status,
    required this.days,
    required this.changePct,
    required this.boughtOn,
    required this.paid,
    required this.paidLabel,
    required this.prices,
  });

  final String ticker;
  final CntCrossingStatus status;

  /// Em travessia, da compra até hoje. Superada, até a volta ao preço pago.
  final int days;
  final double changePct;
  final DateTime boughtOn;
  final double paid;

  /// O preço pago com a moeda.
  final String paidLabel;

  /// Da compra até hoje, no máximo `CntCrossingFrame.maxPoints`.
  final List<double> prices;
}

/// Uma lembrança da Travessia na Visão geral.
class JourneyRecallView {
  const JourneyRecallView({
    required this.id,
    required this.group,
    required this.text,
  });

  /// Guardado ao dispensar.
  final String id;
  final CntJourneyGroup group;
  final String Function(CntVoiceCopy voice) text;
}

/// Duração de uma travessia: em dias até 59, em meses inteiros depois.
String crossingSpan(int days) => days < 60
    ? CntFormat.plural(days, 'dia', 'dias')
    : '${math.max(2, (days * 12 / 365).floor())} meses';
