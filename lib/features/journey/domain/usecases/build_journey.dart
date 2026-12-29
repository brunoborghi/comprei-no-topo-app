import 'dart:math' as math;

import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_input.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_tops.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_year.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_engine.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_year_summary.dart';

/// Os marcos e a retrospectiva de cada ano com história.
final class BuildJourney {
  const BuildJourney();

  /// [tops] é o que as velas já disseram. Os números de topos de cada ano só
  /// existem com [topsKnown], quando a avaliação terminou.
  Journey call(
    JourneyInput input, {
    Iterable<TickerTops> tops = const [],
    bool topsKnown = false,
  }) {
    final now = input.now;
    final pins = JourneyEngine.pins(input, tops: tops);
    final start = pins
        .where((pin) => pin.kind == JourneyKind.start)
        .firstOrNull;
    final active = {
      for (final (day, _) in input.settled) day.year,
      for (final point in JourneyEngine.balances(input.balances))
        point.index ~/ 12,
    };
    final from =
        start?.date.year ??
        active.fold<int>(now.year, (first, year) => math.min(first, year));
    final years = [
      for (var year = from; year <= now.year; year++)
        if (active.contains(year))
          summarizeYear(input, pins, year, topsKnown: topsKnown),
    ];
    // Em janeiro, o ano que acabou de terminar.
    final wanted = now.month == 1 ? now.year - 1 : now.year;
    return Journey(
      pins: pins,
      years: List.unmodifiable(years),
      initialYear: years.any((y) => y.year == wanted)
          ? wanted
          : years.lastOrNull?.year ?? wanted,
      months: start == null
          ? null
          : JourneyEngine.monthsBetween(start.date, now),
    );
  }
}
