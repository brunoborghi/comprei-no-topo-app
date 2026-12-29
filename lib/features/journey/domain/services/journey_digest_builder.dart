import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/income_trail_reading.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/month_closing.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_tops_reading.dart';

/// Monta o resumo que acompanha o pedido do boletim. Função pura: não espera nem
/// pede nada. Nulo quando a Travessia não está pronta ou não tem o que contar.
///
/// [sentTickers] são os códigos que o mesmo pedido já leva. Um marco de outro
/// ativo segue sem o código, para o resumo não revelar nada novo da carteira.
/// As contagens e [trail] são nulos quando ainda não se sabe.
JourneyDigest? buildJourneyDigest(
  Journey? journey, {
  required DateTime today,
  required Iterable<String> sentTickers,
  required bool playful,
  int? crossing,
  int? overcome,
  int? streakMonths,
  IncomeTrailReading? trail,
}) {
  if (journey == null) return null;
  final day = DateTime.utc(today.year, today.month, today.day);
  final sent = {for (final ticker in sentTickers) journeyTicker(ticker)};
  final recent = [
    for (final pin in journey.pins)
      if (day.difference(pin.date).inDays case final age
          when age <= JourneyDigest.maxAgeDays && !pin.date.isAfter(day))
        pin,
  ];
  // Os marcos vêm em ordem de data.
  final pins = [
    for (final pin in recent.reversed.take(JourneyDigest.maxPins))
      _pin(pin, sent),
  ];
  final nextStepPct = trail?.next?.percent;
  if (pins.isEmpty &&
      crossing == null &&
      overcome == null &&
      streakMonths == null &&
      nextStepPct == null) {
    return null;
  }
  return JourneyDigest(
    pins: List.unmodifiable(pins),
    crossing: crossing,
    overcome: overcome,
    streakMonths: streakMonths,
    nextStepPct: nextStepPct,
    playful: playful,
  );
}

/// Só os campos que a API usa em cada tipo (`api.md` 4). Um tipo novo obriga a
/// decidir aqui o que dele pode sair do aparelho.
JourneyDigestPin _pin(JourneyPin pin, Set<String> sent) {
  final (ticker, pct, count) = switch (pin.kind) {
    JourneyKind.start ||
    JourneyKind.incomeRecord ||
    JourneyKind.incomeStep => (null, null, null),
    JourneyKind.firstIncome ||
    JourneyKind.magicNumber => (pin.ticker, null, null),
    JourneyKind.wealthSummit ||
    JourneyKind.anniversary ||
    JourneyKind.contributionStreak ||
    JourneyKind.closingStreak ||
    JourneyKind.balancedStreak ||
    JourneyKind.taxClear => (null, null, pin.count),
    JourneyKind.topOvercome => (pin.ticker, pin.pct, _months(pin.count)),
    JourneyKind.heldThroughDrop ||
    JourneyKind.boughtTheDrop => (pin.ticker, pin.pct, null),
  };
  final code = journeyTicker(ticker);
  return JourneyDigestPin(
    kind: pin.kind.name,
    date: pin.date,
    // O código de um produto próprio pode ser texto livre.
    ticker: ClosingRecord.isTicker(code) && sent.contains(code) ? code : null,
    pct: pct != null && pct.isFinite ? pct : null,
    count: count,
  );
}

/// O marco conta dias, e a API espera meses inteiros.
int? _months(int? days) =>
    days == null ? null : math.max(1, (days * 12 / 365).floor());
