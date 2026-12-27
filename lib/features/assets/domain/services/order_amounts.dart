import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';

/// Exact decimal arithmetic until the existing numeric JSON boundary.
/// A dot in a monetary field can be a pt-BR thousands separator.
final class _Decimal {
  const _Decimal(this.units, this.scale);
  final BigInt units;
  final int scale;
  static final _grouped = RegExp(r'^[1-9]\d{0,2}(\.\d{3})+$');
  static final _localized = RegExp(r'^\d{1,3}(\.\d{3})+,\d+$');
  static final _digits = RegExp(r'^\d+([.,]\d+)?$');

  static _Decimal? parse(String raw, {bool money = false}) {
    var text = raw.trim();
    if (text.isEmpty || text.length > 512) return null;
    if (_localized.hasMatch(text) || (money && _grouped.hasMatch(text))) {
      text = text.replaceAll('.', '');
    }
    if (!_digits.hasMatch(text)) return null;
    final parts = text.replaceAll(',', '.').split('.');
    return _Decimal(
      BigInt.parse(parts.join(), radix: 10),
      parts.length == 1 ? 0 : parts.last.length,
    );
  }

  _Decimal operator *(_Decimal other) =>
      _Decimal(units * other.units, scale + other.scale);

  // One rounding step at gross BRL or fee, nearest cent, ties to even.
  BigInt get cents {
    final ten = BigInt.from(10);
    if (scale <= 2) return units * ten.pow(2 - scale);
    final divisor = ten.pow(scale - 2);
    final whole = units ~/ divisor;
    final twice = (units % divisor) * BigInt.two;
    return twice > divisor || (twice == divisor && whole.isOdd)
        ? whole + BigInt.one
        : whole;
  }

  static String fixed(BigInt cents) {
    final digits = cents.toString().padLeft(3, '0');
    return '${digits.substring(0, digits.length - 2)}.${digits.substring(digits.length - 2)}';
  }

  double? get brl {
    final amount = cents;
    final value = double.tryParse(fixed(amount));
    if (value == null ||
        !value.isFinite ||
        value >= 1e21 ||
        value.toStringAsFixed(2) != fixed(amount)) {
      return null;
    }
    return value;
  }

  double? get number {
    final value = double.tryParse('${units}e-$scale');
    if (value == null ||
        !value.isFinite ||
        (units != BigInt.zero && value == 0)) {
      return null;
    }
    // Do not let the double transport collapse two different quantities.
    final back = parse(OrderAmounts.plain(value));
    if (back == null ||
        units * BigInt.from(10).pow(back.scale) !=
            back.units * BigInt.from(10).pow(scale)) {
      return null;
    }
    return value;
  }
}

final class OrderAmounts {
  const OrderAmounts._();

  static double? number(String raw) => _Decimal.parse(raw)?.number;
  static double? brl(String raw) => _Decimal.parse(raw, money: true)?.brl;

  /// Expand scientific notation for very small crypto quantities and quotes.
  static String plain(double value) {
    if (!value.isFinite || value < 0) return '';
    final parts = value.toString().split('e');
    if (parts.length == 1) return parts.first;
    final mantissa = parts.first.split('.');
    final digits = mantissa.join();
    final point = mantissa.first.length + int.parse(parts.last);
    if (point <= 0) return '0.${'0' * (-point)}$digits';
    if (point >= digits.length) return digits.padRight(point, '0');
    return '${digits.substring(0, point)}.${digits.substring(point)}';
  }

  static String gross(
    String quantity,
    String unitPrice,
    CurrencyCode currency,
  ) {
    if (currency != CurrencyCode.brl) return '';
    final q = _Decimal.parse(quantity), p = _Decimal.parse(unitPrice);
    if (q == null || p == null || q.number == null || p.number == null) {
      return '';
    }
    final product = q * p;
    if (product.units == BigInt.zero || product.brl == null) return '';
    return _Decimal.fixed(product.cents).replaceAll('.', ',');
  }
}
