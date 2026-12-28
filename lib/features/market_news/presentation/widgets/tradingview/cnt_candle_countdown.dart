import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/visible_refresh.dart';
import 'package:flutter/widgets.dart';

/// Quanto falta para a vela atual fechar, como `04:32` ou `05:12:09`.
String candleRemaining(DateTime now, int intervalSeconds) {
  final elapsed = now.millisecondsSinceEpoch ~/ 1000 % intervalSeconds;
  final left = Duration(seconds: intervalSeconds - elapsed);
  String two(int value) => '$value'.padLeft(2, '0');
  final tail = '${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}';
  return left.inHours > 0 ? '${two(left.inHours)}:$tail' : tail;
}

/// Tempo restante da vela. Só este selo se redesenha a cada segundo, e só com
/// a tela à vista.
class CntCandleCountdown extends StatefulWidget {
  const CntCandleCountdown({
    super.key,
    required this.label,
    required this.intervalSeconds,
  });

  /// "Vela diária", "Vela de 5 min".
  final String label;
  final int intervalSeconds;

  @override
  State<CntCandleCountdown> createState() => _CntCandleCountdownState();
}

class _CntCandleCountdownState extends VisibleScreenState<CntCandleCountdown> {
  Timer? _timer;

  @override
  void visibilityChanged() {
    _timer?.cancel();
    _timer = screenVisible
        ? Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}))
        : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CntBadge(
    '${widget.label} · ${candleRemaining(clock.now(), widget.intervalSeconds)}',
  );
}
