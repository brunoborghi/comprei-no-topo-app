import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

/// Deterministic financial formatters and Firestore sanitization helpers.
final class AppFormatters {
  const AppFormatters._();

  static final RegExp _docIdUnsafeRegex = RegExp(r'[^a-zA-Z0-9_-]');

  static String brl(double value) => CntFormat.brl(value);

  static String usd(double value) => CntFormat.usd(value);

  static String percent(
    double value, {
    bool showPlusSign = true,
    int decimals = 2,
  }) =>
      CntFormat.percent(value, decimals: decimals, showPlusSign: showPlusSign);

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
