import 'package:intl/intl.dart';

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

  static String brl(double value, {int decimals = 2}) {
    if (decimals == 0) return _brl0.format(value);
    return _brl2.format(value);
  }

  static String brlCompact(double value) {
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    if (abs >= 1000000) {
      return '${sign}R\$ ${_dec1.format(abs / 1000000)}M';
    }
    if (abs >= 1000) {
      final k = abs / 1000;
      final formatted = k == k.roundToDouble()
          ? _intPtBr.format(k.round())
          : _dec1.format(k);
      return '${sign}R\$ ${formatted}k';
    }
    return brl(value);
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
    final number = _dec1.format(rounded).replaceFirst(RegExp(r',0$'), '');
    return '${value < 0 ? '-' : ''}R\$ $number ${rounded < 2 ? one : many}';
  }

  static String decimal(double value, {int decimals = 2}) {
    if (decimals == 0) return _intPtBr.format(value.round());
    if (decimals == 1) return _dec1.format(value);
    if (decimals == 2) return _dec2.format(value);
    return NumberFormat.decimalPatternDigits(
      locale: 'pt_BR',
      decimalDigits: decimals,
    ).format(value);
  }

  /// Tamanho de arquivo: "840 KB", "1,3 MB".
  static String fileSize(int bytes) => bytes < 1000 * 1000
      ? '${_intPtBr.format((bytes / 1000).ceil())} KB'
      : '${_dec1.format(bytes / 1000 / 1000)} MB';

  /// Até oito casas, sem zeros à direita: `100` e `0,0425`.
  static String quantity(double value) => _quantity.format(value);

  static String percent(
    double value, {
    int decimals = 2,
    bool showPlusSign = false,
  }) {
    final absStr = decimal(value.abs(), decimals: decimals);
    if (value > 0 && showPlusSign) return '+$absStr%';
    if (value < 0) return '-$absStr%';
    return '$absStr%';
  }

  static String multiple(double value, {int decimals = 2}) {
    return '${decimal(value, decimals: decimals)}x';
  }

  static String points(double value, {bool withSuffix = true}) {
    final formatted = _intPtBr.format(value.round());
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
      '${const ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'][date.month - 1]}/${date.year}';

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
