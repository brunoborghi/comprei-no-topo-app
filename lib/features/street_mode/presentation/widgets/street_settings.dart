import 'dart:async';

import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_state.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/network_reader.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/repositories/unlock_gate.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/services/network_fingerprint.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_cubit.dart';
import 'package:comprei_no_topo_app/features/street_mode/presentation/bloc/street_state_view.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'street_pending_card.dart';
import 'street_points.dart';

/// A etapa aberta abaixo da chave.
enum _Step {
  /// Explica a localização antes do pedido do sistema.
  location,

  /// O apelido da rede atual, ao ligar o modo.
  first,

  /// O apelido da rede atual, no pedido feito na rua.
  network,

  /// O nome do ponto que um pedido confirmado acabou de incluir.
  point,
}

/// Dá nome a um ponto de acesso. Em branco, tira o nome.
typedef StreetPointRename = Future<Result<void>> Function(
  String networkId,
  String pointHash,
  String label,
);

/// O conteúdo da aba Segurança.
class StreetSettingsPanel extends StatefulWidget {
  const StreetSettingsPanel({
    super.key,
    required this.reader,
    required this.gate,
    this.onRenamePoint,
    this.platform,
  });

  final NetworkReader reader;
  final UnlockGate gate;

  /// Nula, a aba não oferece dar nome aos pontos.
  final StreetPointRename? onRenamePoint;

  /// Nula, vale a do aparelho.
  final StreetPlatform? platform;

  @override
  State<StreetSettingsPanel> createState() => _StreetSettingsPanelState();
}

class _StreetSettingsPanelState extends State<StreetSettingsPanel> {
  late final _platform = widget.platform ?? _current;
  late final StreetCubit _cubit = context.read<StreetCubit>();
  final _label = TextEditingController();
  final _labelFocus = FocusNode();
  final _pointName = TextEditingController();
  final _pointFocus = FocusNode();

  _Step? _step;

  /// O ponto de [_Step.point].
  String? _newPoint;
  String? _error, _labelError;

  /// Uma etapa em curso fora do cubit: a permissão ou a leitura.
  bool _working = false;

  /// Por que não há Wi-Fi legível com o modo ligado. Nulo antes da leitura.
  ({bool allowed, bool locationOn})? _wifi;

  /// O ponto em que o aparelho está. A conta diz só a rede.
  String? _currentPoint;
  int _reads = 0;
  StreamSubscription<void>? _moves;

  /// A passkey deste navegador. Nula antes da leitura.
  UnlockAvailability? _passkey;

  static StreetPlatform get _current => kIsWeb
      ? StreetPlatform.web
      : defaultTargetPlatform == TargetPlatform.android
      ? StreetPlatform.android
      : StreetPlatform.other;

  bool get _android => _platform == StreetPlatform.android;

  @override
  void initState() {
    super.initState();
    if (_platform == StreetPlatform.web) unawaited(_readPasskey());
    unawaited(_readWifi(_cubit.state));
    // Trocar de ponto na mesma rede não muda o estado do cubit.
    if (_android) {
      _moves = widget.reader.changes.listen(
        (_) => unawaited(_readWifi(_cubit.state)),
        onError: (Object _) {},
      );
    }
  }

  @override
  void dispose() {
    unawaited(_moves?.cancel());
    _pointName.dispose();
    _pointFocus.dispose();
    _label.dispose();
    _labelFocus.dispose();
    super.dispose();
  }

  Future<void> _readPasskey() async {
    // A gaveta pode ter fechado com a janela do navegador aberta.
    if (!mounted) return;
    final answer = (await widget.gate.availability()).dataOrNull;
    if (mounted) {
      setState(() => _passkey = answer ?? UnlockAvailability.noHardware);
    }
  }

  /// Por que não há Wi-Fi, ou em que ponto o aparelho está. Com o modo
  /// desligado, a aba não lê a rede.
  Future<void> _readWifi(StreetStateView view) async {
    final settings = view.account?.settings;
    if (!_android || settings == null || !settings.enabled) return;
    final read = ++_reads;
    final reading = (await widget.reader.read()).dataOrNull;
    if (!mounted || read != _reads) return;
    setState(() {
      _wifi = reading == null
          ? null
          : (allowed: reading.allowed, locationOn: reading.locationOn);
      _currentPoint = NetworkFingerprint.mark(
        settings.salt,
        reading,
      )?.pointHash;
    });
  }

  void _changed(BuildContext context, StreetStateView view) {
    if (view.account == null) {
      setState(() {
        _step = null;
        _error = null;
      });
    } else if (_step == _Step.network && !_canAskNetwork(view)) {
      setState(() => _step = null);
    }
    unawaited(_readWifi(view));
  }

  static bool _canAskNetwork(StreetStateView view) =>
      view.status == StreetStatus.unlocked &&
      view.onWifi &&
      view.current == null;

  // Ações

  /// Cancelar a verificação não é erro.
  void _show<T>(Result<T> result) {
    if (!mounted) return;
    final failure = result.failureOrNull;
    setState(
      () => _error =
          failure == null || (failure is AuthFailure && failure.isCancelled)
          ? null
          : failure.message,
    );
  }

  Future<bool> _run(Future<Result<void>> Function() action) async {
    if (_working || _cubit.state.busy) return false;
    setState(() => _error = null);
    final result = await action();
    _show(result);
    return result.isSuccess;
  }

  Future<void> _work(Future<void> Function() body) async {
    if (_working || _cubit.state.busy) return;
    setState(() {
      _working = true;
      _error = null;
    });
    try {
      await body();
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _toggle(bool on) async {
    if (!on) {
      if (_cubit.state.status != StreetStatus.home && !await _replace()) return;
      await _run(_cubit.disable);
      return;
    }
    if (_platform == StreetPlatform.web) {
      if (_passkey == UnlockAvailability.noneEnrolled) {
        setState(
          () => _error = 'Crie a passkey deste navegador antes de ligar.',
        );
        return;
      }
      await _run(_cubit.enable);
      return;
    }
    await _work(() async {
      final gate = (await widget.gate.availability()).dataOrNull;
      if (!mounted) return;
      if (gate != UnlockAvailability.ready) {
        setState(
          () => _error = gate == UnlockAvailability.noneEnrolled
              ? 'Cadastre a biometria nos ajustes do aparelho para ligar o '
                    'modo rua.'
              : 'Este aparelho não tem a biometria que o modo rua exige.',
        );
        return;
      }
      await _advance(ask: true);
    });
  }

  /// A próxima etapa de ligar. [ask]: pode mostrar o motivo da permissão.
  Future<void> _advance({required bool ask}) async {
    final result = await widget.reader.read();
    if (!mounted) return;
    final reading = result.dataOrNull;
    if (reading == null) return _show(result);
    if (!reading.allowed) {
      setState(() {
        _step = ask ? _Step.location : null;
        _error = ask
            ? null
            : 'O modo rua continua desligado. Permita a localização nos '
                  'ajustes do aparelho para o app ler o Wi-Fi.';
      });
      return;
    }
    if (_cubit.state.account?.networks.isNotEmpty ?? false) {
      setState(() => _step = null);
      return _show(await _cubit.enable());
    }
    final missing = !reading.locationOn
        ? 'Ligue a localização do aparelho para o app ler o Wi-Fi.'
        : (reading.name ?? '').isEmpty
        ? 'Conecte-se ao Wi-Fi que quer cadastrar.'
        : null;
    setState(() {
      _step = missing == null ? _Step.first : null;
      _error = missing;
      _labelError = null;
      _label.clear();
      _pointName.clear();
    });
    _focusLabel();
  }

  /// O `autofocus` não tira o foco da chave ou do botão que abriu o campo.
  void _focusLabel() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    if (_step == _Step.first || _step == _Step.network) {
      _labelFocus.requestFocus();
    } else if (_step == _Step.point) {
      _pointFocus.requestFocus();
    }
  });

  Future<void> _allow() => _work(() async {
    final asked = await widget.reader.requestPermission();
    if (!mounted) return;
    if (asked.isErr) return _show(asked);
    if (!(_cubit.state.account?.settings.enabled ?? false)) {
      return _advance(ask: false);
    }
    setState(() {
      _step = null;
      _error = asked.dataOrNull!
          ? null
          : 'Permita a localização nos ajustes do aparelho para o app ler o '
                'Wi-Fi.';
    });
    // Relê a rede com a permissão nova.
    if (asked.dataOrNull!) await _cubit.retry();
  });

  Future<void> _submitLabel() async {
    final label = _label.text.trim();
    if (label.isEmpty) {
      setState(() => _labelError = 'Escreva um apelido, como Casa.');
      return;
    }
    final step = _step;
    final done = await _run(
      () => step == _Step.first
          ? _cubit.enable(label: label)
          : _cubit.requestNetwork(label: label),
    );
    if (!done || !mounted) return;
    setState(() => _step = null);
    if (step != _Step.first) return;
    // A rede recém-cadastrada tem um ponto só.
    final network = _cubit.state.account?.networks.lastOrNull;
    if (network != null) await _namePoint(network.points.last);
  }

  // Nome do ponto

  TrustedNetwork? _networkOf(String pointHash) => _cubit.state.account?.networks
      .where((network) => network.points.contains(pointHash))
      .firstOrNull;

  /// Grava o nome digitado para um ponto que já entrou. Em branco, ele fica com
  /// o número.
  Future<void> _namePoint(String pointHash) async {
    final name = _pointName.text.trim(), rename = widget.onRenamePoint;
    final network = _networkOf(pointHash);
    if (name.isEmpty || rename == null || network == null) return;
    final saved = await _run(() => rename(network.id, pointHash, name));
    if (!saved && mounted) {
      setState(
        () => _error =
            'O ponto foi cadastrado, mas o nome não foi salvo. Renomeie o '
            'ponto na lista.',
      );
    }
  }

  Future<void> _confirm() async {
    final point = _cubit.state.request?.mark?.pointHash;
    final done = await _run(_cubit.confirmRequest);
    if (!done || !mounted || point == null || widget.onRenamePoint == null) {
      return;
    }
    setState(() {
      _step = _Step.point;
      _newPoint = point;
      _pointName.clear();
    });
    _focusLabel();
  }

  Future<void> _submitPoint() async {
    final point = _newPoint;
    if (_working || _cubit.state.busy || point == null) return;
    setState(() => _step = null);
    await _namePoint(point);
  }

  Future<void> _renamePoint(TrustedNetwork network, String pointHash) async {
    final name = await showCntDialog<String>(
      context: context,
      builder: (_) => StreetPointDialog(network: network, pointHash: pointHash),
    );
    if (name == null ||
        name == (network.pointLabels[pointHash] ?? '') ||
        !mounted) {
      return;
    }
    await _run(() => widget.onRenamePoint!(network.id, pointHash, name));
  }

  Future<void> _removePoint(TrustedNetwork network, String pointHash) async {
    final enabled = _cubit.state.account?.settings.enabled ?? false;
    final yes = await showCntDialog<bool>(
      context: context,
      builder: (_) => CntActionDialog(
        title: 'Remover ${streetPointName(network, pointHash)}?',
        content: Text(
          !enabled
              ? 'Ele sai dos pontos de ${network.label}.'
              : pointHash == _currentPoint
              ? 'Você está neste ponto: o app bloqueia agora. Incluir de '
                    'novo leva 1 hora.'
              : 'Nele, o app passa a abrir só com biometria. Incluir de novo '
                    'leva 1 hora.',
        ),
        action: 'Remover',
        destructive: true,
      ),
    );
    if (yes == true && mounted) {
      await _run(() => _cubit.removePoint(network.id, pointHash));
    }
  }

  Future<void> _askNetwork() async {
    final view = _cubit.state;
    final full =
        view.account!.networks.length >= StreetAccount.maxNetworks &&
        view.sameName == null;
    if (!full && !await _replace()) return;
    if (!mounted) return;
    // Com o limite cheio, o cubit recusa e diz o motivo.
    if (view.sameName != null || full) {
      await _run(_cubit.requestNetwork);
      return;
    }
    setState(() {
      _step = _Step.network;
      _error = _labelError = null;
      _label.clear();
    });
    _focusLabel();
  }

  /// Um pedido novo apaga o atual e a espera dele.
  Future<bool> _replace() async {
    final view = _cubit.state;
    if (view.request == null ||
        _cubit.requestPhase == StreetRequestPhase.expired) {
      return true;
    }
    final yes = await showCntDialog<bool>(
      context: context,
      builder: (_) => const CntActionDialog(
        title: 'Substituir o pedido pendente?',
        content: Text('O pedido novo espera 1 hora a partir de agora.'),
        action: 'Substituir',
      ),
    );
    return yes == true && mounted;
  }

  Future<void> _rename(TrustedNetwork network) async {
    final label = await showCntDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(label: network.label),
    );
    if (label == null || label == network.label || !mounted) return;
    await _run(() => _cubit.rename(network.id, label));
  }

  Future<void> _remove(TrustedNetwork network) async {
    final view = _cubit.state;
    final enabled = view.account?.settings.enabled ?? false;
    final yes = await showCntDialog<bool>(
      context: context,
      builder: (_) => CntActionDialog(
        title: 'Remover ${network.label}?',
        content: Text(
          !enabled
              ? 'Ela sai da lista de redes seguras.'
              : view.current?.id == network.id
              ? 'Você está nesta rede: o app bloqueia agora. Cadastrar de '
                    'novo leva 1 hora.'
              : 'Nela, o app passa a abrir só com biometria. Cadastrar de '
                    'novo leva 1 hora.',
        ),
        action: 'Remover',
        destructive: true,
      ),
    );
    if (yes == true && mounted) {
      await _run(() => _cubit.removeNetwork(network.id));
    }
  }

  Future<void> _createPasskey() async {
    await _run(_cubit.createPasskey);
    await _readPasskey();
  }

  Future<void> _removePasskey() async {
    final yes = await showCntDialog<bool>(
      context: context,
      builder: (_) => const CntActionDialog(
        title: 'Remover a passkey deste navegador?',
        content: Text(
          'Com o modo rua ligado, o app só abre aqui depois de criar outra.',
        ),
        action: 'Remover',
        destructive: true,
      ),
    );
    if (yes != true || !mounted) return;
    await _run(_cubit.removePasskey);
    await _readPasskey();
  }

  // Desenho

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<StreetCubit, StreetStateView>(
        listener: _changed,
        builder: (context, view) {
          final account = view.account;
          if (_platform == StreetPlatform.other) return _elsewhere(account);
          if (view.loadFailed) {
            return CntLoadFailure(
              subject: 'o modo rua',
              onRetry: () => unawaited(_cubit.retry()),
            );
          }
          // A cópia deste aparelho não guarda os apelidos.
          final loading =
              account == null ||
              account.networks.any((network) => network.label.isEmpty);
          return CntPending(
            loading: loading,
            label: 'Carregando o modo rua',
            placeholder: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x3,
              children: [CntBone(.5, CntSpace.x4), CntBone(.9, CntSpace.x3)],
            ),
            child: loading ? const SizedBox.shrink() : _content(view, account),
          );
        },
      );

  Widget _elsewhere(StreetAccount? account) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: CntSpace.x1,
    children: [
      Text(
        'O modo rua ainda não funciona no iPhone.',
        style: context.cntText.body,
      ),
      if (account?.settings.enabled ?? false)
        Text(
          'Ligado nos seus outros aparelhos',
          style: context.cntText.bodyStrong,
        ),
    ],
  );

  Widget _content(StreetStateView view, StreetAccount account) {
    final request = view.request;
    final enabled = account.settings.enabled;
    final busy = _working || view.busy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        CntPreferenceSwitch(
          icon: LucideIcons.shieldCheck,
          title: 'Modo rua',
          subtitle:
              'Fora de uma rede segura, o app só abre com biometria. Vale em '
              'todos os seus aparelhos.',
          value: enabled,
          onChanged: (on) => unawaited(_toggle(on)),
        ),
        if (_error case final error?)
          CntNotice(type: CntNoticeType.error, message: error),
        if (_step case final step?)
          switch (step) {
            _Step.location => _whyLocation(busy),
            _Step.first || _Step.network => _labelForm(step, busy),
            _Step.point => _pointForm(busy),
          },
        if (enabled && _android) _whereabouts(view, busy),
        if (request != null)
          StreetPendingCard(
            request: request,
            networkLabel: switch (request.networkId) {
              final id? => account.network(id)?.label,
              null => null,
            },
            phase: () => _cubit.requestPhase,
            remaining: () => _cubit.requestRemaining,
            busy: busy,
            onCancel: () => unawaited(_run(_cubit.cancelRequest)),
            onConfirm: () => unawaited(_confirm()),
            onRetry: () => unawaited(_cubit.retry()),
          ),
        if (_android && (enabled || account.networks.isNotEmpty))
          _networks(view, account, busy),
        if (_platform == StreetPlatform.web) _passkeyRow(busy),
      ],
    );
  }

  Widget _whyLocation(bool busy) => CntCardSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Por que a localização',
            style: context.cntText.bodyStrong,
          ),
        ),
        Text(
          'O Android só informa o nome do Wi-Fi a apps com permissão de '
          'localização. O app lê só o Wi-Fi conectado e não guarda onde você '
          'está.',
          style: context.cntText.body,
        ),
        CntActionGroup(
          primary: CntButton(
            label: 'Continuar',
            loading: busy,
            onPressed: () => unawaited(_allow()),
          ),
          secondary: [_dismiss(busy)],
        ),
      ],
    ),
  );

  Widget _labelForm(_Step step, bool busy) {
    final first = step == _Step.first;
    final named = first && widget.onRenamePoint != null;
    return CntCardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          CntTextField(
            label: 'Apelido desta rede',
            hint: 'Casa',
            helper: 'O nome do Wi-Fi não sai deste aparelho.',
            error: _labelError,
            controller: _label,
            focusNode: _labelFocus,
            enabled: !busy,
            inputFormatters: [
              LengthLimitingTextInputFormatter(TrustedNetwork.maxLabel),
            ],
            textInputAction: named
                ? TextInputAction.next
                : TextInputAction.done,
            onChanged: (_) {
              if (_labelError != null) setState(() => _labelError = null);
            },
            onSubmitted: named ? null : (_) => unawaited(_submitLabel()),
          ),
          if (named)
            StreetPointField(
              controller: _pointName,
              focusNode: _pointFocus,
              enabled: !busy,
              onSubmitted: () => unawaited(_submitLabel()),
            ),
          if (!first)
            Text(
              'O pedido fica pronto em 1 hora. Depois, confirme aqui.',
              style: context.cntText.body,
            ),
          CntActionGroup(
            primary: CntButton(
              label: first ? 'Ligar modo rua' : 'Pedir cadastro',
              loading: busy,
              onPressed: () => unawaited(_submitLabel()),
            ),
            secondary: [_dismiss(busy)],
          ),
        ],
      ),
    );
  }

  Widget _pointForm(bool busy) {
    final point = _newPoint!, network = _networkOf(point);
    return CntCardSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              network == null
                  ? 'Pedido confirmado.'
                  : 'Pedido confirmado. O ponto entrou em ${network.label}.',
              style: context.cntText.body,
            ),
          ),
          StreetPointField(
            controller: _pointName,
            focusNode: _pointFocus,
            number: network == null ? null : streetPointNumber(network, point),
            enabled: !busy,
            onSubmitted: () => unawaited(_submitPoint()),
          ),
          CntActionGroup(
            primary: CntButton(
              label: 'Salvar nome',
              loading: busy,
              onPressed: () => unawaited(_submitPoint()),
            ),
            secondary: [_dismiss(busy)],
          ),
        ],
      ),
    );
  }

  Widget _dismiss(bool busy) => CntButton.ghost(
    label: 'Agora não',
    onPressed: busy
        ? null
        : () => setState(() {
            _step = null;
            _error = null;
          }),
  );

  Widget _whereabouts(StreetStateView view, bool busy) {
    final wifi = view.onWifi ? null : _wifi;
    final label = view.current?.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x2,
      children: [
        Semantics(
          liveRegion: true,
          child: Row(
            spacing: CntSpace.x2,
            children: [
              CntIcon(
                label == null ? LucideIcons.wifiOff : LucideIcons.wifi,
                size: CntIconSize.sm,
                tone: label == null ? CntTone.neutral : CntTone.positive,
              ),
              Expanded(
                child: Text(
                  label == null
                      ? 'Você está fora de uma rede segura'
                      : 'Você está em: $label',
                  style: context.cntText.bodyStrong,
                ),
              ),
            ],
          ),
        ),
        if (wifi != null && !wifi.allowed && _step != _Step.location) ...[
          Text(
            'Sem a permissão de localização, o app não consegue ler o Wi-Fi.',
            style: context.cntText.body,
          ),
          CntButton.secondary(
            label: 'Permitir localização',
            onPressed: busy
                ? null
                : () => setState(() {
                    _step = _Step.location;
                    _error = null;
                  }),
          ),
        ] else if (wifi != null && wifi.allowed && !wifi.locationOn)
          Text(
            'Com a localização desligada, o app não consegue ler o Wi-Fi.',
            style: context.cntText.body,
          ),
      ],
    );
  }

  Widget _networks(StreetStateView view, StreetAccount account, bool busy) {
    final t = context.cntText;
    final networks = account.networks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Row(
          children: [
            Flexible(
              child: Semantics(
                header: true,
                child: Text('Redes seguras', style: t.bodyStrong),
              ),
            ),
            const CntTermHelpButton(CntTerm.redeSegura),
          ],
        ),
        if (networks.isEmpty)
          Text('Nenhuma rede cadastrada.', style: t.body)
        else
          CntDisclosureGroup(
            children: [
              for (final network in networks)
                CntDisclosure(
                  key: ValueKey(network.id),
                  title: network.label,
                  subtitle: network.points.length == 1
                      ? '1 ponto de acesso'
                      : '${network.points.length} pontos de acesso',
                  action: CntActionMenu<bool>(
                    label: 'Ações de ${network.label}',
                    entries: const [
                      CntMenuItem(
                        value: false,
                        label: 'Renomear',
                        icon: CntIcons.edit,
                      ),
                      CntMenuItem(
                        value: true,
                        label: 'Remover',
                        icon: CntIcons.delete,
                        destructive: true,
                      ),
                    ],
                    onSelected: busy
                        ? null
                        : (remove) => unawaited(
                            remove ? _remove(network) : _rename(network),
                          ),
                  ),
                  // Alinhado ao nome da rede, depois da seta.
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: CntSize.iconSm + CntSpace.x2,
                    ),
                    child: StreetPoints(
                      network: network,
                      current: _currentPoint,
                      busy: busy,
                      onRename: widget.onRenamePoint == null
                          ? null
                          : (point) => unawaited(_renamePoint(network, point)),
                      onRemove: (point) =>
                          unawaited(_removePoint(network, point)),
                    ),
                  ),
                ),
            ],
          ),
        if (_canAskNetwork(view) && _step == null)
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.secondary(
              icon: CntIcons.register,
              label: switch (view.sameName) {
                final same? => 'Incluir este ponto em ${same.label}',
                null => 'Cadastrar esta rede',
              },
              loading: busy,
              onPressed: () => unawaited(_askNetwork()),
            ),
          ),
        Text(
          'Se o seu roteador tem um nome para cada faixa, cadastre as duas.',
          style: t.label,
        ),
      ],
    );
  }

  Widget _passkeyRow(bool busy) {
    final t = context.cntText;
    final supported = _passkey != UnlockAvailability.noHardware;
    final ready = _passkey == UnlockAvailability.ready;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Row(
          spacing: CntSpace.x3,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x0_5,
                children: [
                  Text('Passkey deste navegador', style: t.bodyStrong),
                  if (_passkey != null)
                    Text(
                      !supported
                          ? 'Este navegador não aceita passkey'
                          : ready
                          ? 'Criada'
                          : 'Não criada',
                      style: t.label,
                    ),
                ],
              ),
            ),
            if (supported && _passkey != null)
              CntButton.secondary(
                label: ready ? 'Remover' : 'Criar',
                loading: busy,
                onPressed: () =>
                    unawaited(ready ? _removePasskey() : _createPasskey()),
              ),
          ],
        ),
        Text(
          'No navegador, a passkey pode ser confirmada com a biometria ou com '
          'o PIN deste aparelho.',
          style: t.label,
        ),
      ],
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.label});
  final String label;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _text = TextEditingController(text: widget.label);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    final label = _text.text.trim();
    if (label.isEmpty) {
      setState(() => _error = 'Escreva um apelido, como Casa.');
      return;
    }
    Navigator.pop(context, label);
  }

  @override
  Widget build(BuildContext context) => CntActionDialog(
    title: 'Renomear rede',
    icon: null,
    content: CntTextField(
      label: 'Apelido',
      controller: _text,
      error: _error,
      autofocus: true,
      inputFormatters: [
        LengthLimitingTextInputFormatter(TrustedNetwork.maxLabel),
      ],
      onSubmitted: (_) => _save(),
    ),
    primary: CntButton(label: 'Salvar', onPressed: _save),
  );
}
