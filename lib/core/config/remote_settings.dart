import 'package:comprei_no_topo_app/core/config/remote_defaults/cache_defaults.dart';
import 'package:comprei_no_topo_app/core/config/remote_defaults/platform_defaults.dart';
import 'package:comprei_no_topo_app/core/config/remote_defaults/refresh_defaults.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:equatable/equatable.dart';

/// A configuração da plataforma que o app usa (`GET /api/v1/config`).
///
/// Os padrões e as chaves adotadas ficam em `remote_defaults/`, um arquivo por
/// onda dona. Uma chave ainda não adotada vale o padrão, seja qual for o valor
/// que a API mande.
final class RemoteSettings extends Equatable {
  const RemoteSettings({
    this.revision = 0,
    this.b3Refresh = RefreshDefaults.b3,
    this.usRefresh = RefreshDefaults.us,
    this.continuousRefresh = RefreshDefaults.continuous,
    this.cardsRefresh = RefreshDefaults.cards,
    this.closedRefresh = RefreshDefaults.closed,
    this.chartMinRefresh = RefreshDefaults.chartMin,
    this.b3Hours = RefreshDefaults.b3Hours,
    this.usHours = RefreshDefaults.usHours,
    this.keepNews = CacheDefaults.news,
    this.keepMacro = CacheDefaults.macro,
    this.keepProfile = CacheDefaults.profile,
    this.keepHistory = CacheDefaults.history,
    this.keepEvents = CacheDefaults.events,
    this.keepFinancials = CacheDefaults.financials,
    this.defaultStrip = PlatformDefaults.strip,
    this.highlights = PlatformDefaults.highlights,
    this.priceAlertsLimit = PlatformDefaults.priceAlertsLimit,
    this.cdiFallbackPct = PlatformDefaults.cdiFallbackPct,
    this.ipcaFallbackPct = PlatformDefaults.ipcaFallbackPct,
    this.fireMonthlyIncome = PlatformDefaults.fireMonthlyIncome,
    this.fireWithdrawalPct = PlatformDefaults.fireWithdrawalPct,
    this.fireContribution = PlatformDefaults.fireContribution,
    this.fireRealReturnPct = PlatformDefaults.fireRealReturnPct,
    this.grahamFactor = PlatformDefaults.grahamFactor,
    this.desiredDyPct = PlatformDefaults.desiredDyPct,
    this.maintenance = false,
    this.pauseImports = false,
    this.pauseTransactions = false,
    this.aiEnabled = true,
    this.newsEnabled = true,
    this.riskEnabled = true,
    this.fireEnabled = true,
    this.fundamentalsEnabled = true,
  });

  /// Lê [values] chave a chave. Valor ausente, de tipo errado ou fora do limite
  /// do catálogo vale o padrão; chave desconhecida é ignorada.
  factory RemoteSettings.read(
    Map<String, Object?> values, {
    int revision = 0,
    Set<String> adopted = adoptedKeys,
  }) {
    final read = _Values(values, adopted);
    const base = defaults;
    return RemoteSettings(
      revision: revision,
      b3Refresh: read.seconds('refresh.b3Seconds', base.b3Refresh, 30, 900),
      usRefresh: read.seconds('refresh.usSeconds', base.usRefresh, 15, 900),
      continuousRefresh: read.seconds(
        'refresh.continuousSeconds',
        base.continuousRefresh,
        15,
        900,
      ),
      cardsRefresh: read.seconds(
        'refresh.cardsSeconds',
        base.cardsRefresh,
        60,
        1800,
      ),
      closedRefresh: read.seconds(
        'refresh.closedSeconds',
        base.closedRefresh,
        300,
        3600,
        zero: true,
      ),
      chartMinRefresh: read.seconds(
        'refresh.chartMinSeconds',
        base.chartMinRefresh,
        15,
        300,
      ),
      b3Hours: read.hours(
        'session.b3',
        base.b3Hours,
        dates: 'extraClosedDates',
      ),
      usHours: read.hours('session.us', base.usHours, dates: 'closedDates'),
      keepNews: read.seconds(
        'clientCache.newsSeconds',
        base.keepNews,
        60,
        3600,
      ),
      keepMacro: read.seconds(
        'clientCache.macroSeconds',
        base.keepMacro,
        60,
        21600,
      ),
      keepProfile: read.seconds(
        'clientCache.profileSeconds',
        base.keepProfile,
        60,
        86400,
      ),
      keepHistory: read.seconds(
        'clientCache.historySeconds',
        base.keepHistory,
        300,
        86400,
      ),
      keepEvents: read.seconds(
        'clientCache.eventsSeconds',
        base.keepEvents,
        300,
        86400,
      ),
      keepFinancials: read.seconds(
        'clientCache.financialsSeconds',
        base.keepFinancials,
        300,
        86400,
      ),
      defaultStrip: read.symbols('lists.defaultStrip', base.defaultStrip, 8),
      highlights: read.symbols('lists.highlights', base.highlights, 10),
      priceAlertsLimit: read.whole(
        'limits.priceAlerts',
        base.priceAlertsLimit,
        10,
        200,
      ),
      cdiFallbackPct: read.number(
        'finance.cdiFallbackPct',
        base.cdiFallbackPct,
        0,
        40,
      ),
      ipcaFallbackPct: read.number(
        'finance.ipcaFallbackPct',
        base.ipcaFallbackPct,
        0,
        40,
      ),
      fireMonthlyIncome: read.number(
        'finance.fire.monthlyIncome',
        base.fireMonthlyIncome,
        500,
        40000,
      ),
      fireWithdrawalPct: read.number(
        'finance.fire.withdrawalPct',
        base.fireWithdrawalPct,
        3,
        7,
      ),
      fireContribution: read.number(
        'finance.fire.contribution',
        base.fireContribution,
        0,
        30000,
      ),
      fireRealReturnPct: read.number(
        'finance.fire.realReturnPct',
        base.fireRealReturnPct,
        0,
        13,
      ),
      grahamFactor: read.number(
        'finance.valuation.grahamFactor',
        base.grahamFactor,
        10,
        40,
      ),
      desiredDyPct: read.number(
        'finance.valuation.desiredDyPct',
        base.desiredDyPct,
        1,
        20,
      ),
      maintenance: read.flag('flags.maintenance', base.maintenance),
      pauseImports: read.flag('flags.pauseImports', base.pauseImports),
      pauseTransactions: read.flag(
        'flags.pauseTransactions',
        base.pauseTransactions,
      ),
      aiEnabled: read.flag('flags.aiEnabled', base.aiEnabled),
      newsEnabled: read.flag('flags.newsEnabled', base.newsEnabled),
      riskEnabled: read.flag('flags.riskEnabled', base.riskEnabled),
      fireEnabled: read.flag('flags.fireEnabled', base.fireEnabled),
      fundamentalsEnabled: read.flag(
        'flags.fundamentalsEnabled',
        base.fundamentalsEnabled,
      ),
    );
  }

  static const defaults = RemoteSettings();

  static const adoptedKeys = <String>{
    ...RefreshDefaults.adopted,
    ...CacheDefaults.adopted,
    ...PlatformDefaults.adopted,
  };

  final int revision;

  // refresh.* — closedRefresh zero é nenhuma recarga com o mercado fechado.
  final Duration b3Refresh,
      usRefresh,
      continuousRefresh,
      cardsRefresh,
      closedRefresh,
      chartMinRefresh;

  // session.* — usados pela regra de reserva dos mercados.
  final MarketHours b3Hours, usHours;

  // clientCache.*
  final Duration keepNews,
      keepMacro,
      keepProfile,
      keepHistory,
      keepEvents,
      keepFinancials;

  // lists.* e limits.*
  final List<String> defaultStrip, highlights;
  final int priceAlertsLimit;

  // finance.*
  final double cdiFallbackPct,
      ipcaFallbackPct,
      fireMonthlyIncome,
      fireWithdrawalPct,
      fireContribution,
      fireRealReturnPct,
      grahamFactor,
      desiredDyPct;

  // flags.*
  final bool maintenance,
      pauseImports,
      pauseTransactions,
      aiEnabled,
      newsEnabled,
      riskEnabled,
      fireEnabled,
      fundamentalsEnabled;

  @override
  List<Object?> get props => [
    revision,
    b3Refresh,
    usRefresh,
    continuousRefresh,
    cardsRefresh,
    closedRefresh,
    chartMinRefresh,
    b3Hours,
    usHours,
    keepNews,
    keepMacro,
    keepProfile,
    keepHistory,
    keepEvents,
    keepFinancials,
    defaultStrip,
    highlights,
    priceAlertsLimit,
    cdiFallbackPct,
    ipcaFallbackPct,
    fireMonthlyIncome,
    fireWithdrawalPct,
    fireContribution,
    fireRealReturnPct,
    grahamFactor,
    desiredDyPct,
    maintenance,
    pauseImports,
    pauseTransactions,
    aiEnabled,
    newsEnabled,
    riskEnabled,
    fireEnabled,
    fundamentalsEnabled,
  ];
}

final class _Values {
  const _Values(this._values, this._adopted);

  final Map<String, Object?> _values;
  final Set<String> _adopted;

  static final _symbol = RegExp(r'^[A-Z0-9^=.\-]{1,16}$');
  static final _clock = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');
  static final _date = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  Object? _of(String key) => _adopted.contains(key) ? _values[key] : null;

  bool flag(String key, bool fallback) {
    final raw = _of(key);
    return raw is bool ? raw : fallback;
  }

  double number(String key, double fallback, num min, num max) {
    final raw = _of(key);
    return raw is num && raw >= min && raw <= max ? raw.toDouble() : fallback;
  }

  int whole(String key, int fallback, int min, int max, {bool zero = false}) {
    final raw = _of(key);
    if (raw is! num || !raw.isFinite || raw != raw.truncate()) return fallback;
    return raw >= min && raw <= max || zero && raw == 0
        ? raw.toInt()
        : fallback;
  }

  Duration seconds(
    String key,
    Duration fallback,
    int min,
    int max, {
    bool zero = false,
  }) => Duration(seconds: whole(key, fallback.inSeconds, min, max, zero: zero));

  List<String> symbols(String key, List<String> fallback, int max) =>
      _texts(key, 1, max, _symbol.hasMatch) ?? fallback;

  List<String>? _texts(
    String key,
    int min,
    int max,
    bool Function(String) accepts,
  ) {
    final raw = _of(key);
    if (raw is! List || raw.any((item) => item is! String)) return null;
    final items = raw.cast<String>().toSet();
    return items.length >= min && items.length <= max && items.every(accepts)
        ? List.unmodifiable(items)
        : null;
  }

  /// A abertura e o fechamento só valem juntos, em ordem.
  MarketHours hours(
    String market,
    MarketHours fallback, {
    required String dates,
  }) {
    var open = _time('$market.open') ?? fallback.open;
    var close = _time('$market.close') ?? fallback.close;
    if (close <= open) (open, close) = (fallback.open, fallback.close);
    return MarketHours(
      open: open,
      close: close,
      grace: Duration(
        minutes: whole('$market.graceMinutes', fallback.grace.inMinutes, 0, 60),
      ),
      closedDates:
          _texts('$market.$dates', 0, 40, _isDate) ?? fallback.closedDates,
    );
  }

  Duration? _time(String key) {
    final raw = _of(key);
    final match = raw is String ? _clock.firstMatch(raw) : null;
    return match == null
        ? null
        : Duration(
            hours: int.parse(match.group(1)!),
            minutes: int.parse(match.group(2)!),
          );
  }

  static bool _isDate(String text) {
    if (!_date.hasMatch(text)) return false;
    // O Dart aceita 2027-02-31 e anda para março.
    final day = DateTime.tryParse('${text}T00:00:00Z');
    return day != null && day.toIso8601String().startsWith(text);
  }
}
