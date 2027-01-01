import 'package:comprei_no_topo_app/features/insights/presentation/bloc/findings_cubit.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/findings_view.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/models/insight_tabs.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A fonte da aba Achados. Nula enquanto não está ligada.
const InsightSource<FindingsView>? findingsSource = null;

/// O dono do que a aba lê, acima da página.
Widget findingsHost(Widget child) => child;

void findingsShown(BuildContext context) {}

void retryFunds(BuildContext context) {}

/// O ponto do item Bússola na navegação. Falso fora do app completo, e enquanto o
/// Cubit só emite o estado inicial.
bool hasNewFindings(BuildContext context) => context
    .select<FindingsCubit?, bool>((cubit) => cubit?.state.hasNew ?? false);
