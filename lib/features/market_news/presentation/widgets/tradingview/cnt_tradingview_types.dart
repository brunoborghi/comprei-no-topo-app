import 'dart:convert';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/live_refresh_status.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum CntTvChartStyle {
  candlestick('candlestick', 'Velas'),
  line('line', 'Linha'),
  area('area', 'Área');

  const CntTvChartStyle(this.wireValue, this.label);
  final String wireValue;
  final String label;
}

enum CntTvDrawTool {
  cursor('Cursor'),
  horizontal('Linha horizontal'),
  trendline('Linha de tendência');

  const CntTvDrawTool(this.label);
  final String label;
}

final class CntTvIndicatorFlags extends Equatable {
  const CntTvIndicatorFlags({
    this.volume = true,
    this.ema9 = true,
    this.ema21 = true,
    this.sma50 = false,
    this.sma200 = false,
    this.bollinger = false,
    this.rsi = true,
    this.macd = false,
  });

  final bool volume;
  final bool ema9;
  final bool ema21;
  final bool sma50;
  final bool sma200;
  final bool bollinger;
  final bool rsi;
  final bool macd;

  int get activeCount =>
      (volume ? 1 : 0) +
      (ema9 ? 1 : 0) +
      (ema21 ? 1 : 0) +
      (sma50 ? 1 : 0) +
      (sma200 ? 1 : 0) +
      (bollinger ? 1 : 0) +
      (rsi ? 1 : 0) +
      (macd ? 1 : 0);

  CntTvIndicatorFlags toggle(String key) => switch (key) {
    'volume' => copyWith(volume: !volume),
    'ema9' => copyWith(ema9: !ema9),
    'ema21' => copyWith(ema21: !ema21),
    'sma50' => copyWith(sma50: !sma50),
    'sma200' => copyWith(sma200: !sma200),
    'bollinger' => copyWith(bollinger: !bollinger),
    'rsi' => copyWith(rsi: !rsi),
    'macd' => copyWith(macd: !macd),
    _ => this,
  };

  CntTvIndicatorFlags copyWith({
    bool? volume,
    bool? ema9,
    bool? ema21,
    bool? sma50,
    bool? sma200,
    bool? bollinger,
    bool? rsi,
    bool? macd,
  }) {
    return CntTvIndicatorFlags(
      volume: volume ?? this.volume,
      ema9: ema9 ?? this.ema9,
      ema21: ema21 ?? this.ema21,
      sma50: sma50 ?? this.sma50,
      sma200: sma200 ?? this.sma200,
      bollinger: bollinger ?? this.bollinger,
      rsi: rsi ?? this.rsi,
      macd: macd ?? this.macd,
    );
  }

  Map<String, dynamic> toJson() => {
    'volume': volume,
    'ema9': ema9,
    'ema21': ema21,
    'sma50': sma50,
    'sma200': sma200,
    'bollinger': bollinger,
    'rsi': rsi,
    'macd': macd,
  };

  @override
  List<Object?> get props => [
    volume,
    ema9,
    ema21,
    sma50,
    sma200,
    bollinger,
    rsi,
    macd,
  ];
}

final class CntTvClickPoint extends Equatable {
  const CntTvClickPoint({required this.time, required this.price});

  final int time;
  final double price;

  Map<String, dynamic> toJson() => {'time': time, 'price': price};

  @override
  List<Object?> get props => [time, price];
}

final class CntTvDrawing extends Equatable {
  const CntTvDrawing.horizontal({
    required this.id,
    required this.price,
    required this.label,
    this.color = '#F59E0B',
  }) : kind = 'horizontal',
       p1 = null,
       p2 = null;

  const CntTvDrawing.trendline({
    required this.id,
    required this.p1,
    required this.p2,
    this.color = '#38BDF8',
  }) : kind = 'trendline',
       price = null,
       label = '';

  final String id;
  final String kind;
  final double? price;
  final String label;
  final CntTvClickPoint? p1;
  final CntTvClickPoint? p2;
  final String color;

  Map<String, dynamic> toJson() {
    if (kind == 'horizontal') {
      return {
        'id': id,
        'kind': 'horizontal',
        'price': price,
        'label': label,
        'color': color,
      };
    }
    return {
      'id': id,
      'kind': 'trendline',
      'p1': p1?.toJson(),
      'p2': p2?.toJson(),
      'color': color,
    };
  }

  @override
  List<Object?> get props => [id, kind, price, label, p1, p2, color];
}

/// Builds the exact payload expected by `window.renderCntChart(payload)` in
/// `assets/charts/tv_chart.html`.
Map<String, dynamic> buildCntTradingViewPayloadMap({
  required List<CandleBarEntity> bars,
  required bool isDark,
  required CntTvChartStyle chartStyle,
  required CntTvIndicatorFlags indicators,
  required bool isIntraday,
  int intervalSeconds = 300,
  String intervalLabel = '5 min',
  List<CntTvDrawing> drawings = const [],
}) {
  return {
    'bars': bars
        .map(
          (b) => {
            'time': b.time,
            'open': b.open,
            'high': b.high,
            'low': b.low,
            'close': b.close,
            'volume': b.volume,
          },
        )
        .toList(growable: false),
    'theme': isDark ? 'dark' : 'light',
    'chartStyle': chartStyle.wireValue,
    'indicators': indicators.toJson(),
    'isIntraday': isIntraday,
    'intervalSeconds': intervalSeconds,
    'intervalLabel': intervalLabel,
    'drawings': drawings.map((d) => d.toJson()).toList(growable: false),
  };
}

String buildCntTradingViewPayloadJson({
  required List<CandleBarEntity> bars,
  required bool isDark,
  required CntTvChartStyle chartStyle,
  required CntTvIndicatorFlags indicators,
  required bool isIntraday,
  int intervalSeconds = 300,
  String intervalLabel = '5 min',
  List<CntTvDrawing> drawings = const [],
}) {
  return jsonEncode(
    buildCntTradingViewPayloadMap(
      bars: bars,
      isDark: isDark,
      chartStyle: chartStyle,
      indicators: indicators,
      isIntraday: isIntraday,
      intervalSeconds: intervalSeconds,
      intervalLabel: intervalLabel,
      drawings: drawings,
    ),
  );
}

CandleBarEntity? parseTvHoverBar(Object? raw) {
  if (raw is! Map) return null;
  final time = raw['time'];
  final open = raw['open'];
  final high = raw['high'];
  final low = raw['low'];
  final close = raw['close'];
  if (time is! num ||
      open is! num ||
      high is! num ||
      low is! num ||
      close is! num) {
    return null;
  }
  final vol = raw['volume'];
  return CandleBarEntity(
    time: time.toInt(),
    open: open.toDouble(),
    high: high.toDouble(),
    low: low.toDouble(),
    close: close.toDouble(),
    volume: vol is num ? vol.toDouble() : 0.0,
  );
}

CntTvClickPoint? parseTvClickPoint(Object? raw) {
  if (raw is! Map) return null;
  final time = raw['time'];
  final price = raw['price'];
  if (time is! num || price is! num) return null;
  return CntTvClickPoint(
    time: time.toInt(),
    price: double.parse(price.toDouble().toStringAsFixed(2)),
  );
}

final class CntTradingViewHeightHelper {
  const CntTradingViewHeightHelper._();

  static double computeHeight({
    required bool isMobile,
    required bool isFullscreen,
    required CntTvIndicatorFlags indicators,
  }) {
    if (isFullscreen) return double.infinity;
    final extraPanes = (indicators.rsi ? 1 : 0) + (indicators.macd ? 1 : 0);
    if (isMobile) {
      return extraPanes == 2 ? 390 : (extraPanes == 1 ? 330 : 280);
    }
    return extraPanes == 2 ? 580 : (extraPanes == 1 ? 490 : 410);
  }
}

/// Domain helpers to guarantee 1:1 parity in LiveMarketView (Onda 2).
final class CntLiveMarketHelpers {
  const CntLiveMarketHelpers._();

  static final NumberFormat _intBr = NumberFormat('#,##0', 'pt_BR');
  static final NumberFormat _dec2Br = NumberFormat('#,##0.00', 'pt_BR');

  /// Maps timeframe button IDs (`1D`, `5D`, `1M`, `3M`, `6M`, `1A`, `5A`)
  /// to candlestick duration in seconds for `#candle-timer` in `tv_chart.html`.
  static int timeframeIntervalSeconds(String timeframeId) =>
      switch (timeframeId.toUpperCase()) {
        '1D' => 300, // 5 min
        '5D' => 900, // 15 min
        '1M' => 3600, // 1 hora
        '5A' => 604800, // Semanal
        _ => 86400, // Diário
      };

  static String timeframeIntervalLabel(String timeframeId) =>
      switch (timeframeId.toUpperCase()) {
        '1D' => '5 min',
        '5D' => '15 min',
        '1M' => '1 hora',
        '5A' => 'Semanal',
        _ => 'Diário',
      };

  /// Filters out non-exchange-traded instruments (Tesouro Direto, CDB, LCI, LCA, Previdência)
  /// so `LFT-2029`, `TD-*`, `VGBL-IPCA` NEVER leak into the "Carteira:" exchange quick-bar.
  static bool isExchangeTradedAsset({
    required String ticker,
    required String assetClass,
  }) {
    final upper = ticker.trim().toUpperCase();
    final cls = assetClass.trim().toLowerCase();
    if (cls.contains('previd') ||
        cls.contains('renda fixa') ||
        cls.contains('tesouro') ||
        cls.contains('outros')) {
      return false;
    }
    const excludedPrefixes = [
      'TD-',
      'LFT-',
      'NTN-',
      'LTN-',
      'CDB-',
      'LCI-',
      'LCA-',
      'VGBL-',
      'PGBL-',
      'CRI-',
      'CRA-',
    ];
    for (final prefix in excludedPrefixes) {
      if (upper.startsWith(prefix)) return false;
    }
    return true;
  }

  /// Proper Brazilian formatting for market benchmark cards (`IBOV 164.844`, `IFIX 3.412`, etc.).
  static String formatBenchmarkPrice(String symbol, double price) {
    final s = symbol.toUpperCase();
    if (s.contains('IBOV') ||
        s.contains('BVSP') ||
        s.contains('IFIX') ||
        s.contains('SP500') ||
        s.contains('GSPC')) {
      return _intBr.format(price.round());
    }
    if (s.contains('USD') && s.contains('BRL')) {
      return 'R\$ ${_dec2Br.format(price)}';
    }
    if (s.contains('BTC')) {
      return 'US\$ ${_intBr.format(price.round())}';
    }
    return _dec2Br.format(price);
  }

  /// Computes Wilder's RSI(14) at a given candle index (or last bar if null).
  static double? computeRsi14(List<CandleBarEntity> bars, {int? upToTime}) {
    if (bars.length < 15) return null;
    int endIdx = bars.length - 1;
    if (upToTime != null) {
      final found = bars.indexWhere((b) => b.time == upToTime);
      if (found >= 14) endIdx = found;
    }
    if (endIdx < 14) return null;

    double avgGain = 0;
    double avgLoss = 0;
    for (var i = 1; i <= 14; i++) {
      final delta = bars[i].close - bars[i - 1].close;
      if (delta > 0) {
        avgGain += delta;
      } else {
        avgLoss -= delta;
      }
    }
    avgGain /= 14;
    avgLoss /= 14;

    for (var i = 15; i <= endIdx; i++) {
      final delta = bars[i].close - bars[i - 1].close;
      final gain = delta > 0 ? delta : 0.0;
      final loss = delta < 0 ? -delta : 0.0;
      avgGain = (avgGain * 13 + gain) / 14;
      avgLoss = (avgLoss * 13 + loss) / 14;
    }

    if (avgLoss == 0) return 100.0;
    final rs = avgGain / avgLoss;
    return 100.0 - (100.0 / (1.0 + rs));
  }
}

/// Schedules the chart refresh and states what is known about the price.
/// The label changes with the condition, not on every tick.
class CntIsolatedLiveCountdown extends StatefulWidget {
  const CntIsolatedLiveCountdown({
    super.key,
    required this.intervalSeconds,
    required this.isPaused,
    required this.onTogglePause,
    required this.onRefreshTick,
    this.condition = LiveRefreshCondition.unconfirmed,
    this.reference,
    this.onRetry,
  });

  final LiveRefreshCondition condition;

  /// Last valid response when stale, last trade when closed.
  final DateTime? reference;
  final VoidCallback? onRetry;
  final int intervalSeconds; // 15 or 30
  final bool isPaused;
  final VoidCallback onTogglePause;
  final VoidCallback onRefreshTick;

  @override
  State<CntIsolatedLiveCountdown> createState() =>
      _CntIsolatedLiveCountdownState();
}

class _CntIsolatedLiveCountdownState
    extends VisibleRefreshState<CntIsolatedLiveCountdown> {
  @override
  Duration get refreshInterval => Duration(seconds: widget.intervalSeconds);

  @override
  bool get refreshPaused => widget.isPaused;

  @override
  void requestRefresh() => widget.onRefreshTick();

  String _day(DateTime d) =>
      '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}';

  String get _label {
    final at = widget.reference?.toLocal();
    switch (widget.condition) {
      case LiveRefreshCondition.stale:
        if (at == null) return 'Sem atualização · Tentar';
        final now = clock.now().toLocal();
        final time = '${at.hour}h${'${at.minute}'.padLeft(2, '0')}';
        final sameDay = _day(at) == _day(now) && at.year == now.year;
        return 'Sem atualização desde ${sameDay ? '' : '${_day(at)} às '}$time · Tentar';
      case LiveRefreshCondition.closed:
        return at == null ? 'Fechado' : 'Fechado · último preço de ${_day(at)}';
      case LiveRefreshCondition.loading:
        return 'Carregando preço';
      default:
        return 'Atualiza a cada ${widget.intervalSeconds} s';
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    if (!widget.isPaused && widget.condition == LiveRefreshCondition.absent) {
      return const SizedBox.shrink();
    }
    final stale =
        !widget.isPaused && widget.condition == LiveRefreshCondition.stale;
    final current =
        !widget.isPaused && widget.condition == LiveRefreshCondition.current;
    final color = stale
        ? c.warning
        : current
        ? c.positive
        : c.textSecondary;
    return Tooltip(
      message: widget.isPaused
          ? 'Retomar a atualização automática'
          : stale
          ? 'Tentar novamente'
          : 'Pausar a atualização automática',
      child: CntPressable(
        borderRadius: BorderRadius.circular(8),
        haptic: CntHapticLevel.selection,
        onTap: stale && widget.onRetry != null
            ? widget.onRetry
            : widget.onTogglePause,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: current ? c.positiveSoft : c.elevated,
            borderRadius: BorderRadius.circular(8),
            border: c.highContrast ? Border.all(color: c.borderStrong) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.isPaused
                    ? LucideIcons.play
                    : stale
                    ? LucideIcons.refreshCw
                    : LucideIcons.pause,
                size: 13,
                color: color,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.isPaused ? 'Pausado · Retomar' : _label,
                  style: t.micro.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
