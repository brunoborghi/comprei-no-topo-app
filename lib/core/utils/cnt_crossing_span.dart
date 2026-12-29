import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';

/// Duração de uma travessia: em dias até 59, em meses inteiros depois.
String crossingSpan(int days) => days < 60
    ? CntFormat.plural(days, 'dia', 'dias')
    : '${math.max(2, (days * 12 / 365).floor())} meses';
