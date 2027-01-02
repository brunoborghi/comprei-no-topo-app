import 'dart:math' as math;

import 'package:clock/clock.dart';
import 'package:intl/intl.dart';

/// Moeda de um valor, com o símbolo e o nome lido pelo leitor de tela.
enum CntCurrency {
  brl('R\$', 'real', 'reais'),
  usd('US\$', 'dólar', 'dólares');

  const CntCurrency(this.symbol, this.one, this.many);
  final String symbol, one, many;
}

/// Um valor em partes, para cada uma ter o próprio tamanho e cor. [cents] traz
/// a vírgula e [unit], a magnitude por extenso ("mil").
typedef CntMoneyParts = ({
  String sign,
  String whole,
  String cents,
  String unit,
});

/// Unified Brazilian Portuguese (`pt_BR`) formatter for currency, percentages,
/// decimals, multiples, index points, dates (`dd/MM/yyyy`), and pluralization.
///
/// Replaces ad-hoc `.toStringAsFixed(...)` and raw ISO date strings in UI.
final class CntFormat {
  const CntFormat._();

  static final NumberFormat _brl2 = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  static final NumberFormat _brl0 = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 0,
  );

  static final NumberFormat _usd2 = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'US\$',
    decimalDigits: 2,
  );

  static final NumberFormat _intPtBr = NumberFormat.decimalPattern('pt_BR');

  static final NumberFormat _dec1 = NumberFormat.decimalPatternDigits(
    locale: 'pt_BR',
    decimalDigits: 1,
  );

  static final NumberFormat _dec2 = NumberFormat.decimalPatternDigits(
    locale: 'pt_BR',
    decimalDigits: 2,
  );

  static final NumberFormat _quantity = NumberFormat('#,##0.########', 'pt_BR');

  /// Sinal de menos tipográfico.
  static const minus = '\u2212';

  /// Espaço fino, entre o símbolo da moeda e o número.
  static const thinSpace = '\u2009';

  /// Sem dado.
  static const missing = '—';

  /// O indicador não vale para este ativo. Só onde o dado distingue isso de
  /// "sem dado".
  static const notApplicable = 'n/a';

  static const _months = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun', //
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];

  static final _nonZero = RegExp('[1-9]');
  static final _noTenths = RegExp(r',0$');

  /// Troca o hífen de `NumberFormat` pelo sinal de menos. O que arredonda para
  /// zero fica sem sinal.
  static String _signed(String text) => text.startsWith('-')
      ? '${text.contains(_nonZero) ? minus : ''}${text.substring(1)}'
      : text;

  /// Para texto corrido e exportação: o espaço depois do símbolo é o comum sem
  /// quebra. O espaço fino e os dois tamanhos são de `CntAmount` e `CntDelta`,
  /// que montam o valor por [moneyParts].
  static String brl(double value, {int decimals = 2}) =>
      _signed((decimals == 0 ? _brl0 : _brl2).format(value));

  static String usd(double value) => _signed(_usd2.format(value));

  /// Valor em partes. Com [compact], a partir de mil: uma casa em "mil" e "bi"
  /// e duas em "mi", ou [compactDecimals] nas três.
  static CntMoneyParts moneyParts(
    double value, {
    int decimals = 2,
    bool compact = false,
    int? compactDecimals,
    bool signed = false,
  }) {
    var abs = value.abs();
    var unit = '';
    // Os limites já contam o arredondamento: 999.960 é "1,00 mi".
    if (compact && abs >= 1000) {
      final billion = 1e9 - 5e5 / math.pow(10, compactDecimals ?? 2);
      final (scale, digits, name) = abs >= billion
          ? (1e9, 1, 'bi')
          : abs >= 999950
          ? (1e6, 2, 'mi')
          : (1e3, 1, 'mil');
      abs /= scale;
      decimals = compactDecimals ?? digits;
      unit = name;
    }
    final text = decimal(abs, decimals: decimals);
    final comma = text.indexOf(',');
    return (
      sign: !text.contains(_nonZero)
          ? ''
          : value < 0
          ? minus
          : signed
          ? '+'
          : '',
      whole: comma < 0 ? text : text.substring(0, comma),
      cents: comma < 0 ? '' : text.substring(comma),
      unit: unit,
    );
  }

  /// O valor por extenso, para o leitor de tela: "184 mil 213 reais e 56
  /// centavos".
  static String moneySpoken(
    double value, {
    CntCurrency currency = CntCurrency.brl,
  }) {
    final total = (value.abs() * 100).round();
    final units = total ~/ 100, cents = total % 100;
    final groups = [
      for (final (scale, one, many) in const [
        (1000000000, 'bilhão', 'bilhões'),
        (1000000, 'milhão', 'milhões'),
        (1000, 'mil', 'mil'),
      ])
        if (units ~/ scale % 1000 case final n when n > 0)
          n == 1 && scale == 1000 ? one : '$n ${n == 1 ? one : many}',
      if (units % 1000 > 0) '${units % 1000}',
    ];
    final whole = groups.isEmpty
        ? (cents == 0 ? '0 ${currency.many}' : null)
        : '${groups.join(' ')} '
              '${units >= 1000000 && units % 1000000 == 0 ? 'de ' : ''}'
              '${units == 1 ? currency.one : currency.many}';
    return '${value < 0 && total > 0 ? 'menos ' : ''}'
        '${[?whole, if (cents > 0) '$cents ${cents == 1 ? 'centavo' : 'centavos'}'].join(' e ')}';
  }

  /// Forma curta com a magnitude por extenso: "R\$ 184,2 mil", "R\$ 2,4 mi". Uma
  /// casa, que some quando é zero.
  static String brlCompact(double value) {
    final abs = value.abs();
    if (abs < 1000) return brl(value);
    // Os limites já contam o arredondamento: 999.960 é "1 mi".
    final (scale, unit) = abs >= 999950000
        ? (1e9, 'bi')
        : abs >= 999950
        ? (1e6, 'mi')
        : (1e3, 'mil');
    final number = _dec1.format(abs / scale).replaceFirst(_noTenths, '');
    return '${value < 0 ? minus : ''}R\$\u00A0$number\u00A0$unit';
  }

  /// Rounded amount for a sentence, such as `R$ 2,4 milhões`.
  static String brlWords(double value) {
    final abs = value.abs();
    final (scale, one, many) = abs >= 999950000
        ? (1e9, 'bilhão', 'bilhões')
        : abs >= 999950
        ? (1e6, 'milhão', 'milhões')
        : (1e3, 'mil', 'mil');
    if (abs < 1000) return brl(value);
    final rounded = double.parse((abs / scale).toStringAsFixed(1));
    final number = _dec1.format(rounded).replaceFirst(_noTenths, '');
    return '${value < 0 ? minus : ''}R\$ $number ${rounded < 2 ? one : many}';
  }

  static String decimal(double value, {int decimals = 2}) {
    return _signed(switch (decimals) {
      0 => _intPtBr.format(value.round()),
      1 => _dec1.format(value),
      2 => _dec2.format(value),
      _ => NumberFormat.decimalPatternDigits(
        locale: 'pt_BR',
        decimalDigits: decimals,
      ).format(value),
    });
  }

  /// Tamanho de arquivo: "840 KB", "1,3 MB".
  static String fileSize(int bytes) => bytes < 1000 * 1000
      ? '${_intPtBr.format((bytes / 1000).ceil())} KB'
      : '${_dec1.format(bytes / 1000 / 1000)} MB';

  /// Até oito casas, sem zeros à direita: `100` e `0,0425`.
  static String quantity(double value) => _signed(_quantity.format(value));

  static String percent(
    double value, {
    int decimals = 2,
    bool showPlusSign = false,
  }) {
    final absStr = decimal(value.abs(), decimals: decimals);
    if (!absStr.contains(_nonZero)) return '$absStr%';
    if (value > 0 && showPlusSign) return '+$absStr%';
    if (value < 0) return '$minus$absStr%';
    return '$absStr%';
  }

  static String multiple(double value, {int decimals = 2}) {
    return '${decimal(value, decimals: decimals)}x';
  }

  static String points(double value, {bool withSuffix = true}) {
    final formatted = decimal(value, decimals: 0);
    return withSuffix ? '$formatted pts' : formatted;
  }

  /// Formats an ISO date string (`YYYY-MM-DD` or ISO-8601) or [DateTime]
  /// into `dd/MM/yyyy`. Returns the original string if unparseable.
  static String dateBr(Object? input) {
    if (input == null) return '—';
    DateTime? parsed;
    if (input is DateTime) {
      parsed = input;
    } else if (input is String) {
      final trimmed = input.trim();
      if (trimmed.isEmpty) return '—';
      parsed = DateTime.tryParse(trimmed);
      if (parsed == null) return trimmed;
    } else {
      return input.toString();
    }
    final d = parsed.day.toString().padLeft(2, '0');
    final m = parsed.month.toString().padLeft(2, '0');
    final y = parsed.year.toString().padLeft(4, '0');
    return '$d/$m/$y';
  }

  /// Há quanto tempo é o dado: "Agora", "Há 3 min", "Hoje às 14:02", "Cotação
  /// de ontem" ou "Fechamento de 26/12".
  static String quoteAge(DateTime at, {DateTime? now}) {
    final time = at.toLocal();
    final today = (now ?? clock.now()).toLocal();
    final minutes = today.difference(time).inMinutes;
    // Relógio do aparelho atrasado não vira um tempo negativo.
    if (minutes < 1) return 'Agora';
    if (minutes < 60) return 'Há $minutes min';
    String two(int value) => value.toString().padLeft(2, '0');
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(time.year, time.month, time.day)).inDays;
    return switch (days) {
      0 => 'Hoje às ${two(time.hour)}:${two(time.minute)}',
      1 => 'Cotação de ontem',
      _ => 'Fechamento de ${two(time.day)}/${two(time.month)}',
    };
  }

  /// Formats an ISO timestamp as `dd/MM/yyyy HH:mm` in local time.
  static String dateTimeBr(Object? input) {
    if (input == null) return '—';
    DateTime? parsed;
    var hasClock = input is DateTime;
    if (input is DateTime) {
      parsed = input;
    } else if (input is String) {
      final trimmed = input.trim();
      if (trimmed.isEmpty) return '—';
      hasClock = trimmed.contains('T') || trimmed.contains(':');
      parsed = DateTime.tryParse(trimmed);
      if (parsed == null) return trimmed;
    } else {
      return input.toString();
    }
    final local = hasClock ? parsed.toLocal() : parsed;
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final y = local.year.toString().padLeft(4, '0');
    if (!hasClock) return '$d/$m/$y';
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$d/$m/$y $hh:$mm';
  }

  /// `nov/2025`
  static String month(DateTime date) =>
      '${_months[date.month - 1]}/${date.year}';

  /// `12 mar`. O ano fica por perto: no título do grupo ou no eixo.
  static String dateShort(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')} ${_months[date.month - 1]}';

  /// Turns a `2025-11` key into `nov/2025`. Other labels stay as they are.
  static String monthKey(String key) {
    final date = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(key)
        ? DateTime.tryParse('$key-01')
        : null;
    return date == null ? key : month(date);
  }

  /// Grammatically correct pt-BR singular/plural label (never `1 alerta(s)`).
  static String plural(int count, String singular, String pluralForm) {
    return '$count ${count == 1 ? singular : pluralForm}';
  }

  /// IFIX is quoted in index points. Values below 500 are ETF/share prices,
  /// not the official index, and must stay hidden.
  static bool isPlausibleMarketPrice(String symbol, double price) {
    if (price <= 0) return false;
    final upper = symbol.trim().toUpperCase();
    if (upper.contains('IFIX')) return price >= 500;
    return true;
  }

  /// Maps raw exchange/Yahoo index symbols (`^GSPC`, `^IXIC`, `^BVSP`, `NG=F`)
  /// into clean user-facing labels.
  static String friendlyTicker(String raw) {
    final upper = raw.trim().toUpperCase();
    return switch (upper) {
      '^GSPC' => 'S&P 500',
      '^IXIC' => 'Nasdaq',
      '^BVSP' => 'Ibovespa',
      '^DJI' => 'Dow Jones',
      '^VIX' => 'VIX',
      'NG=F' => 'Gás Natural',
      'CL=F' => 'Petróleo WTI',
      'GC=F' => 'Ouro',
      'USDBRL=X' => 'Dólar',
      'IFIX.SA' => 'IFIX',
      _ => upper.replaceFirst(RegExp(r'\.SA$'), ''),
    };
  }
}
