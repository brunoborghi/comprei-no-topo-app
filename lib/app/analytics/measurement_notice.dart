import 'dart:async';

import 'package:comprei_no_topo_app/app/account_tools.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_moment.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/copy/measurement_copy.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// O aviso único de medição, na primeira entrada da conta. [screen] é a tela
/// sob o navegador do app, de onde "Ajustar" abre Minha conta.
///
/// O "visto" vale pela conta. O registro no aparelho evita repetir enquanto a
/// conta não o confirma.
void showMeasurementNotice(
  BuildContext screen, {
  required DevicePreferences preferences,
}) {
  final auth = screen.read<AuthBloc>();
  final state = auth.state;
  final profile = state.session.profile;
  if (!state.isAuthenticated ||
      state.isForbidden ||
      profile.analyticsNoticeSeen ||
      !profile.analyticsEnabled) {
    return;
  }
  showCntMoment(
    screen,
    preferences: preferences,
    event: 'medicao/${profile.ownerId}',
    title: MeasurementCopy.noticeTitle,
    message: MeasurementCopy.notice,
    actionLabel: MeasurementCopy.noticeAction,
    onAction: () {
      if (screen.mounted) unawaited(showAccountTools(screen));
    },
  );
  auth.add(AuthMeasurementNoticeSeen(profile.ownerId));
}
