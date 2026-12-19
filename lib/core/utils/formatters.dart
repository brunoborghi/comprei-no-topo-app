import 'package:intl/intl.dart';

/// Deterministic financial formatters and Firestore sanitization helpers.
final class AppFormatters {
  const AppFormatters._();

  static final NumberFormat _brlFormat = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
    decimalDigits: 2,
  );

  static final NumberFormat _usdFormat = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'US\$',
    decimalDigits: 2,
  );

  static final NumberFormat _percentFormat = NumberFormat.decimalPatternDigits(
    locale: 'pt_BR',
    decimalDigits: 2,
  );

  static final RegExp _docIdUnsafeRegex = RegExp(r'[^a-zA-Z0-9_-]');

  static String brl(double value) => _brlFormat.format(value);

  static String usd(double value) => _usdFormat.format(value);

  static String percent(
    double value, {
    bool showPlusSign = true,
    int decimals = 2,
  }) {
    final formatter = decimals == 2
        ? _percentFormat
        : NumberFormat.decimalPatternDigits(
            locale: 'pt_BR',
            decimalDigits: decimals,
          );
    final formatted = formatter.format(value.abs());
    if (value > 0) {
      return '${showPlusSign ? '+' : ''}$formatted%';
    }
    if (value < 0) {
      return '-$formatted%';
    }
    return '$formatted%';
  }

  /// Sanitizes a Firestore document ID according to `openspec/contracts/firestore-contract.json`:
  /// replaces `[^a-zA-Z0-9_-]` with `_` and clamps max length to 64.
  static String sanitizeDocId(String raw) {
    final sanitized = raw.trim().replaceAll(_docIdUnsafeRegex, '_');
    if (sanitized.isEmpty) return 'doc';
    return sanitized.length > 64 ? sanitized.substring(0, 64) : sanitized;
  }

  /// Computes up to 4 uppercase initials from a display name or email.
  static String computeInitials(String name, {String fallback = 'US'}) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return fallback;
    if (parts.length == 1) {
      final word = parts.first.toUpperCase();
      return word.length >= 2 ? word.substring(0, 2) : word;
    }
    final first = parts.first[0];
    final last = parts.last[0];
    return '$first$last'.toUpperCase();
  }
}
