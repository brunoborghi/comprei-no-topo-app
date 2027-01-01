import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/mirror_view.dart';
import 'package:flutter/widgets.dart';

/// A fonte da aba Espelho. Nula enquanto não está ligada.
const InsightSource<MirrorView>? mirrorSource = null;

/// O dono do que a aba lê, acima da página.
Widget mirrorHost(Widget child) => child;
