import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/letter_view.dart';
import 'package:flutter/widgets.dart';

/// A fonte da aba Carta. Nula enquanto não está ligada.
const InsightSource<LetterView>? letterSource = null;

/// O dono do que a aba lê, acima da página.
Widget letterHost(Widget child) => child;

void writeLetter(BuildContext context) {}
