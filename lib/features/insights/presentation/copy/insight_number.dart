import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

/// "31%" ou "31,4%": a casa decimal só aparece quando diz algo.
String insightPct(num value) => '${insightNumber(value)}%';

/// "−35%", "+22%".
String insightSignedPct(num value) =>
    '${value > 0 ? '+' : ''}${insightPct(value)}';

/// "11 p.p."
String insightPoints(num value) => '${insightNumber(value)} p.p.';

String insightNumber(num value) {
  final tenth = (value * 10).round() / 10;
  return CntFormat.decimal(
    tenth.toDouble(),
    decimals: tenth == tenth.roundToDouble() ? 0 : 1,
  );
}
