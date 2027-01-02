import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/street_texts.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

enum _Action { unlock, passkey, retry, location, settings, confirm }

/// A tela de bloqueio do modo rua: o motivo e o que dá para fazer. Nunca mostra
/// apelido de rede, conta, foto ou dado da carteira. Fica fora do Navigator.
class StreetLockPage extends StatefulWidget {
  const StreetLockPage({
    super.key,
    required this.onAllowLocation,
    required this.onSignOut,
    this.onCreatePasskey,
    this.onOpenSettings,
    this.web = kIsWeb,
  });

  static const _mark = 72.0;

  final Future<void> Function() onAllowLocation;
  final VoidCallback onSignOut;

  /// Cria a passkey deste navegador. Não desbloqueia: criada, a tela passa a
  /// oferecer o uso dela. Nulo, não há botão.
  final Future<Result<void>> Function()? onCreatePasskey;

  /// Abre no sistema o ajuste que o motivo pede: a localização ou a biometria.
  /// Nulo, a tela só diz onde ligar.
  final Future<void> Function(StreetReason reason)? onOpenSettings;
  final bool web;

  @override
  State<StreetLockPage> createState() => _StreetLockPageState();
}

class _StreetLockPageState extends State<StreetLockPage> {
  late final _cubit = context.read<StreetCubit>();
  _Action? _running;
  ({CntNoticeType type, String message})? _notice;

  /// A passkey pode ter sido apagada no sistema, e o navegador não diz: a
  /// recusa chega igual a um cancelamento. Depois dela, a tela oferece criar.
  var _passkeyRefused = false;

  /// O pedido fica pronto com a tela aberta. O estado traz só uma foto da fase.
  Timer? _ready;

  @override
  void initState() {
    super.initState();
    _waitRequest();
  }

  @override
  void dispose() {
    _ready?.cancel();
    super.dispose();
  }

  void _waitRequest() {
    _ready?.cancel();
    _ready = _cubit.requestPhase == StreetRequestPhase.waiting
        ? Timer(_cubit.requestRemaining!, () => setState(_waitRequest))
        : null;
  }

  Future<void> _run(
    _Action action,
    Future<Result<void>> Function() body, {
    String? done,
  }) async {
    if (_running != null) return;
    setState(() {
      _running = action;
      _notice = null;
    });
    final result = await body();
    if (!mounted) return;
    setState(() {
      _running = null;
      _passkeyRefused = switch (action) {
        _Action.unlock => !result.isSuccess,
        _Action.passkey => _passkeyRefused && !result.isSuccess,
        _ => _passkeyRefused,
      };
      _notice = switch (result) {
        Success() when done != null => (
          type: CntNoticeType.success,
          message: done,
        ),
        // Cancelar não é erro: a tela fica como estava.
        Err(failure: AuthFailure(isCancelled: true)) || Success() => null,
        // O motivo na tela já diz isso.
        Err() when _cubit.state.reason == StreetReason.biometricsLocked => null,
        Err(:final failure) => (
          type: CntNoticeType.error,
          message: failure.message,
        ),
      };
    });
  }

  Future<void> _unlock() => _run(_Action.unlock, _cubit.unlock);

  Future<void> _createPasskey() =>
      _run(_Action.passkey, widget.onCreatePasskey!);

  Future<void> _openSettings(StreetReason reason) =>
      _run(_Action.settings, () async {
        await widget.onOpenSettings!(reason);
        return const Success(null);
      });

  Future<void> _retry() => _run(_Action.retry, () async {
    await _cubit.retry();
    return const Success(null);
  });

  Future<void> _allowLocation() => _run(_Action.location, () async {
    await widget.onAllowLocation();
    // O pedido do sistema não tira o app da tela: a leitura é refeita aqui.
    await _cubit.returnedToScreen();
    return const Success(null);
  });

  Future<void> _confirm() => _run(
    _Action.confirm,
    _cubit.confirmRequest,
    done: StreetTexts.requestConfirmed,
  );

  static bool _needsPasskey(StreetStateView state) =>
      state.reason == StreetReason.web &&
      state.availability == UnlockAvailability.noneEnrolled;

  /// O rótulo de desbloqueio. Nulo quando não há desbloqueio.
  String? _unlockLabel(StreetStateView state) => switch (state.reason) {
    StreetReason.web when _needsPasskey(state) => null,
    StreetReason.web => StreetTexts.usePasskey,
    StreetReason.biometricsLocked => StreetTexts.tryAgain,
    final reason? when reason.canUnlock => StreetTexts.unlock,
    _ => null,
  };

  /// O que a pessoa faz fora do app.
  String? _hint(StreetStateView state) => switch (state.reason) {
    StreetReason.locationOff => StreetTexts.turnLocationOn,
    // Sem sensor forte, não há o que cadastrar.
    StreetReason.noBiometrics
        when state.availability == UnlockAvailability.noneEnrolled =>
      StreetTexts.enrollBiometrics,
    _ => null,
  };

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<StreetCubit, StreetStateView>(
        listener: (_, _) => _waitRequest(),
        builder: (context, state) {
          final reason = state.reason;
          final unlock = _unlockLabel(state);
          final hint = _hint(state);
          final busy = state.busy || _running != null;
          VoidCallback? idle(VoidCallback action, _Action own) =>
              busy && _running != own ? null : action;
          final ready =
              (reason?.canUnlock ?? false) &&
              _cubit.requestPhase == StreetRequestPhase.ready;

          return Scaffold(
            backgroundColor: context.cnt.canvas,
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(CntSpace.x4),
                  child: CntStateLayout(
                    size: CntStateSize.page,
                    title: StreetTexts.title,
                    icon: CntIcons.info,
                    art: const ExcludeSemantics(
                      child: CntBrandMark(size: StreetLockPage._mark),
                    ),
                    detail: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: CntSpace.x4,
                      children: [
                        // O motivo muda com a tela aberta, e é lido de novo.
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            reason == null
                                ? StreetTexts.unread
                                : StreetTexts.reason(reason, web: widget.web),
                            textAlign: TextAlign.center,
                            style: context.cntText.body.copyWith(
                              color: context.cnt.textSecondary,
                            ),
                          ),
                        ),
                        if (hint != null)
                          Text(
                            hint,
                            textAlign: TextAlign.center,
                            style: context.cntText.body,
                          ),
                        if (ready)
                          CntNotice(
                            type: CntNoticeType.info,
                            message: StreetTexts.requestReady,
                            action: CntButton.ghost(
                              label: StreetTexts.confirm,
                              size: CntControlSize.sm,
                              loading: _running == _Action.confirm,
                              onPressed: idle(_confirm, _Action.confirm),
                            ),
                          ),
                        if (_notice case (:final type, :final message))
                          CntNotice(type: type, message: message),
                      ],
                    ),
                    actions: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: CntSpace.x2,
                        children: [
                          if (unlock != null)
                            CntButton(
                              label: unlock,
                              loadingLabel: StreetTexts.waiting,
                              size: CntControlSize.lg,
                              expand: true,
                              autofocus: true,
                              loading: _running == _Action.unlock,
                              onPressed: idle(_unlock, _Action.unlock),
                            ),
                          if (_needsPasskey(state) &&
                              widget.onCreatePasskey != null)
                            CntButton(
                              label: StreetTexts.createPasskey,
                              loadingLabel: StreetTexts.waiting,
                              size: CntControlSize.lg,
                              expand: true,
                              autofocus: true,
                              loading: _running == _Action.passkey,
                              onPressed: idle(_createPasskey, _Action.passkey),
                            ),
                          if (reason == StreetReason.web &&
                              unlock != null &&
                              _passkeyRefused &&
                              widget.onCreatePasskey != null)
                            CntButton.secondary(
                              label: StreetTexts.createPasskey,
                              loadingLabel: StreetTexts.waiting,
                              size: CntControlSize.lg,
                              expand: true,
                              loading: _running == _Action.passkey,
                              onPressed: idle(_createPasskey, _Action.passkey),
                            ),
                          if (reason == null)
                            CntButton(
                              label: StreetTexts.tryAgain,
                              loadingLabel: StreetTexts.waiting,
                              size: CntControlSize.lg,
                              expand: true,
                              autofocus: true,
                              loading: _running == _Action.retry,
                              onPressed: idle(_retry, _Action.retry),
                            ),
                          if (reason == StreetReason.noPermission)
                            CntButton.secondary(
                              label: StreetTexts.allowLocation,
                              loadingLabel: StreetTexts.waiting,
                              size: CntControlSize.lg,
                              expand: true,
                              loading: _running == _Action.location,
                              onPressed: idle(_allowLocation, _Action.location),
                            ),
                          if (hint != null && widget.onOpenSettings != null)
                            CntButton.secondary(
                              label: StreetTexts.openSettings,
                              size: CntControlSize.lg,
                              expand: true,
                              onPressed: idle(
                                () => _openSettings(reason!),
                                _Action.settings,
                              ),
                            ),
                          CntButton.ghost(
                            label: StreetTexts.signOut,
                            size: CntControlSize.lg,
                            expand: true,
                            onPressed: widget.onSignOut,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
}
