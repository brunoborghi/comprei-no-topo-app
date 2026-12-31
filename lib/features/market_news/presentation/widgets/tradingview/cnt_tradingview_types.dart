import 'package:comprei_no_topo_app/core/contracts/market/market_kind.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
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
    this.color,
  }) : kind = 'horizontal',
       p1 = null,
       p2 = null;

  const CntTvDrawing.trendline({
    required this.id,
    required this.p1,
    required this.p2,
    this.color,
  }) : kind = 'trendline',
       price = null,
       label = '';

  final String id;
  final String kind;
  final double? price;
  final String label;
  final CntTvClickPoint? p1;
  final CntTvClickPoint? p2;

  /// Sem ela, a página usa a cor de desenho do tema.
  final String? color;

  Map<String, dynamic> toJson() {
    if (kind == 'horizontal') {
      return {
        'id': id,
        'kind': 'horizontal',
        'price': price,
        'label': label,
        'color': ?color,
      };
    }
    return {
      'id': id,
      'kind': 'trendline',
      'p1': p1?.toJson(),
      'p2': p2?.toJson(),
      'color': ?color,
    };
  }

  @override
  List<Object?> get props => [id, kind, price, label, p1, p2, color];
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

/// Um painel de indicador abaixo do preço, em pixels do gráfico.
final class CntTvPane extends Equatable {
  const CntTvPane({
    required this.name,
    required this.top,
    required this.height,
  });

  final String name;
  final double top, height;

  /// O mesmo nome curto em todo lugar, com os períodos do cálculo.
  String get title => switch (name) {
    'rsi' => 'RSI 14',
    'macd' => 'MACD 12, 26, 9',
    _ => name.toUpperCase(),
  };

  @override
  List<Object?> get props => [name, top, height];
}

/// A lista vazia é um gráfico sem painel próprio. Um item incompleto é
/// ignorado.
List<CntTvPane> parseTvPanes(Object? raw) => [
  if (raw is List)
    for (final item in raw)
      if (item case {
        'name': final String name,
        'top': final num top,
        'height': final num height,
      })
        CntTvPane(name: name, top: top.toDouble(), height: height.toDouble()),
];

/// Onde está o marcador sob o ponteiro, em pixels do gráfico.
typedef CntTvMarkerSpot = ({String id, Offset at});

/// Nulo quando o ponteiro saiu do marcador ou a mensagem não serve.
CntTvMarkerSpot? parseTvMarker(Object? raw) => switch (raw) {
  {'id': final String id, 'x': final num x, 'y': final num y}
      when x.isFinite && y.isFinite =>
    (id: id, at: Offset(x.toDouble(), y.toDouble())),
  _ => null,
};

/// Quanto a roda andou na vertical, em pixels. Nulo quando não serve.
double? parseTvWheel(Object? raw) => switch (raw) {
  {'dy': final num dy} when dy.isFinite && dy != 0 => dy.toDouble(),
  _ => null,
};

/// O gráfico em uma frase, para o leitor de tela: ativo, período, último preço,
/// variação e extremos do período.
String tvChartSummary({
  required List<CandleBarEntity> bars,
  required CntTvChartStyle style,
  required bool isIntraday,
  String? name,
  String Function(double price) format = CntFormat.decimal,
}) {
  final kind = switch (style) {
    CntTvChartStyle.candlestick => 'velas',
    CntTvChartStyle.line => 'linha',
    CntTvChartStyle.area => 'área',
  };
  final title = 'Gráfico de $kind${name == null ? '' : ' de $name'}';
  if (bars.isEmpty) return '$title, sem dados.';
  // Vela diária é um dia, e não um instante: fica em UTC.
  String day(CandleBarEntity bar) {
    final at = DateTime.fromMillisecondsSinceEpoch(
      bar.time * 1000,
      isUtc: true,
    );
    return isIntraday ? CntFormat.dateTimeBr(at) : CntFormat.dateBr(at);
  }

  final first = bars.first.close, last = bars.last.close;
  var high = bars.first.high, low = bars.first.low;
  for (final bar in bars) {
    if (bar.high > high) high = bar.high;
    if (bar.low < low) low = bar.low;
  }
  final change = first == 0
      ? ''
      : ', variação de ${CntFormat.percent((last / first - 1) * 100, showPlusSign: true)} no período';
  return '$title, de ${day(bars.first)} a ${day(bars.last)}. '
      'Último preço ${format(last)}$change. '
      'Máxima ${format(high)} e mínima ${format(low)}.';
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

/// Domain helpers to guarantee 1:1 parity in LiveMarketView (Onda 2).
final class CntLiveMarketHelpers {
  const CntLiveMarketHelpers._();

  static final NumberFormat _intBr = NumberFormat('#,##0', 'pt_BR');
  static final NumberFormat _dec2Br = NumberFormat('#,##0.00', 'pt_BR');

  /// Maps timeframe button IDs (`1D`, `5D`, `1M`, `3M`, `6M`, `1A`, `5A`)
  /// to candlestick duration in seconds for `CntCandleCountdown`.
  static int timeframeIntervalSeconds(String timeframeId) =>
      switch (timeframeId.toUpperCase()) {
        '1D' => 300, // 5 min
        '5D' => 900, // 15 min
        '1M' => 3600, // 1 hora
        '5A' => 604800, // Semanal
        _ => 86400, // Diário
      };

  static String candleLabel(String timeframeId) =>
      switch (timeframeId.toUpperCase()) {
        '1D' => 'Vela de 5 min',
        '5D' => 'Vela de 15 min',
        '1M' => 'Vela de 1 hora',
        '5A' => 'Vela semanal',
        _ => 'Vela diária',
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
    this.market,
    this.condition = LiveRefreshCondition.unconfirmed,
    this.reference,
    this.onRetry,
  });

  final LiveRefreshCondition condition;

  /// Last valid response when stale, last trade when closed.
  final DateTime? reference;
  final VoidCallback? onRetry;
  final int intervalSeconds;

  /// Fechado, a atualização espera a abertura.
  final MarketKind? market;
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
  MarketKind? get market => widget.market;

  @override
  bool get refreshPaused => widget.isPaused;

  @override
  void requestRefresh() => widget.onRefreshTick();

  /// O ritmo em vigor. Com o pregão fechado, o rótulo não promete uma
  /// atualização que não vem.
  Duration get _pace {
    final market = widget.market;
    return market == null || sessions.of(market).open
        ? refreshInterval
        : platform.settings.closedRefresh;
  }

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
        final pace = _pace;
        return pace == Duration.zero
            ? 'Fechado'
            : 'Atualiza a cada ${pace.inSeconds} s';
    }
  }

  @override
  Widget build(BuildContext context) {
    final paused = widget.isPaused;
    if (!paused && widget.condition == LiveRefreshCondition.absent) {
      return const SizedBox.shrink();
    }
    final stale = !paused && widget.condition == LiveRefreshCondition.stale;
    return CntTooltip(
      message: paused
          ? 'Retomar a atualização automática'
          : stale
          ? 'Tentar de novo'
          : 'Pausar a atualização automática',
      child: CntButton(
        kind: stale ? CntButtonKind.secondary : CntButtonKind.quiet,
        size: CntControlSize.sm,
        icon: paused
            ? LucideIcons.play
            : stale
            ? CntIcons.refresh
            : LucideIcons.pause,
        label: paused ? 'Pausado · Retomar' : _label,
        onPressed: stale && widget.onRetry != null
            ? widget.onRetry
            : widget.onTogglePause,
      ),
    );
  }
}
