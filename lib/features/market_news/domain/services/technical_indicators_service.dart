import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';

/// Pure Dart technical indicators (SMA, EMA, RSI) & price alert evaluator.
final class TechnicalIndicatorsService {
  const TechnicalIndicatorsService();

  /// Simple Moving Average over [period] closing prices.
  List<double?> computeSma(List<CandleBarEntity> bars, {int period = 20}) {
    if (bars.isEmpty || period <= 0) return const [];
    final result = List<double?>.filled(bars.length, null);
    var runningSum = 0.0;

    for (var i = 0; i < bars.length; i++) {
      runningSum += bars[i].close;
      if (i >= period) {
        runningSum -= bars[i - period].close;
      }
      if (i >= period - 1) {
        result[i] = runningSum / period;
      }
    }
    return result;
  }

  /// Exponential Moving Average over [period] closing prices.
  List<double?> computeEma(List<CandleBarEntity> bars, {int period = 9}) {
    if (bars.isEmpty || period <= 0) return const [];
    final result = List<double?>.filled(bars.length, null);
    final k = 2.0 / (period + 1);
    var prevEma = bars.first.close;
    result[0] = prevEma;

    for (var i = 1; i < bars.length; i++) {
      final ema = (bars[i].close * k) + (prevEma * (1.0 - k));
      result[i] = ema;
      prevEma = ema;
    }
    return result;
  }

  /// Relative Strength Index (Wilder's RSI) over [period] bars (default 14).
  List<double?> computeRsi(List<CandleBarEntity> bars, {int period = 14}) {
    if (bars.length <= period || period <= 0) {
      return List<double?>.filled(bars.length, null);
    }
    final result = List<double?>.filled(bars.length, null);
    var gains = 0.0;
    var losses = 0.0;

    for (var i = 1; i <= period; i++) {
      final diff = bars[i].close - bars[i - 1].close;
      if (diff >= 0) {
        gains += diff;
      } else {
        losses += -diff;
      }
    }

    var avgGain = gains / period;
    var avgLoss = losses / period;
    result[period] =
        avgLoss == 0 ? 100.0 : 100.0 - (100.0 / (1.0 + (avgGain / avgLoss)));

    for (var i = period + 1; i < bars.length; i++) {
      final diff = bars[i].close - bars[i - 1].close;
      final gain = diff > 0 ? diff : 0.0;
      final loss = diff < 0 ? -diff : 0.0;

      avgGain = ((avgGain * (period - 1)) + gain) / period;
      avgLoss = ((avgLoss * (period - 1)) + loss) / period;

      result[i] =
          avgLoss == 0 ? 100.0 : 100.0 - (100.0 / (1.0 + (avgGain / avgLoss)));
    }
    return result;
  }
}

final class EvaluatedPriceAlert {
  const EvaluatedPriceAlert({
    required this.alert,
    required this.isTriggered,
    this.currentMetricValue,
  });

  final PriceAlertEntity alert;
  final bool isTriggered;
  final double? currentMetricValue;
}

/// Evaluates persisted price alerts against live quotes and valuation metrics.
final class PriceAlertEvaluatorService {
  const PriceAlertEvaluatorService();

  List<EvaluatedPriceAlert> evaluate({
    required List<PriceAlertEntity> alerts,
    required Map<String, double> livePrices,
    Map<String, double> pvpByTicker = const {},
  }) {
    return alerts.map((alert) {
      if (!alert.active) {
        return EvaluatedPriceAlert(alert: alert, isTriggered: false);
      }

      final key = alert.ticker.toUpperCase();
      final price = livePrices[key];
      final pvp = pvpByTicker[key];

      final (triggered, metric) = switch (alert.ruleType) {
        AlertRuleType.belowPrice ||
        AlertRuleType.belowBazin ||
        AlertRuleType.belowGraham =>
          (price != null && price <= alert.targetValue, price),
        AlertRuleType.abovePrice =>
          (price != null && price >= alert.targetValue, price),
        AlertRuleType.pvpBelow =>
          (pvp != null && pvp <= alert.targetValue, pvp),
        // Só o servidor avalia estas.
        AlertRuleType.dayUpPct ||
        AlertRuleType.dayDownPct ||
        AlertRuleType.dividendAnnounced =>
          (false, null),
      };

      return EvaluatedPriceAlert(
        alert: alert,
        isTriggered: triggered,
        currentMetricValue: metric,
      );
    }).toList(growable: false);
  }
}
