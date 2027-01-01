import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/what_if_view.dart';
import 'package:flutter/widgets.dart';

/// A fonte da aba E se. Nula enquanto não está ligada.
const InsightSource<WhatIfView>? whatIfSource = null;

/// O dono do que a aba lê, acima da página.
Widget whatIfHost(Widget child) => child;
