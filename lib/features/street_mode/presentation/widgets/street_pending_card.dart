import 'dart:async';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/street_settings.dart';
import 'package:material_ui/material_ui.dart';

/// O pedido de afrouxar e a contagem dele. Quem decide se está pronto é a hora
/// do servidor, lida por [phase] e [remaining] a cada segundo.
class StreetPendingCard extends StatefulWidget {
  const StreetPendingCard({
    super.key,
    required this.request,
    required this.phase,
    required this.remaining,
    required this.onCancel,
    required this.onConfirm,
    required this.onRetry,
    this.networkLabel,
    this.busy = false,
  });

  final StreetRequest request;

  /// O apelido atual da rede que ganha o ponto.
  final String? networkLabel;
  final ValueGetter<StreetRequestPhase?> phase;
  final ValueGetter<Duration?> remaining;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  /// Lê de novo a hora do servidor.
  final VoidCallback onRetry;
  final bool busy;

  @override
  State<StreetPendingCard> createState() => _StreetPendingCardState();
}

typedef _Moment = ({StreetRequestPhase? phase, int seconds});

class _StreetPendingCardState extends State<StreetPendingCard> {
  late final _moment = ValueNotifier<_Moment>(_read());
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _moment.value = _read(),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _moment.dispose();
    super.dispose();
  }

  _Moment _read() => (
    phase: widget.phase(),
    // Para cima: a contagem só chega a zero com o pedido pronto.
    seconds:
        ((widget.remaining()?.inMilliseconds ?? 0) /
                Duration.millisecondsPerSecond)
            .ceil(),
  );

  String get _subject => switch (widget.request) {
    StreetRequest(kind: StreetRequestKind.disable) => 'Desligar o modo rua',
    StreetRequest(:final label, networkId: null) => 'Cadastrar a rede $label',
    StreetRequest(:final label) =>
      'Incluir um ponto em ${widget.networkLabel ?? label}',
  };

  static Widget _count(BuildContext context, int seconds) {
    final minutes = (seconds / Duration.secondsPerMinute).ceil();
    final clock =
        '${seconds ~/ Duration.secondsPerMinute}:'
        '${'${seconds % Duration.secondsPerMinute}'.padLeft(2, '0')}';
    return Text(
      'Pronto em $clock',
      // Por minuto: o leitor de tela não recomeça a cada segundo.
      semanticsLabel:
          'Pronto em $minutes ${minutes == 1 ? 'minuto' : 'minutos'}',
      style: context.cntText.body,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return CntCardSurface(
      tone: CntCardTone.featured,
      child: ValueListenableBuilder(
        valueListenable: _moment,
        builder: (context, shown, _) {
          // Uma mudança no cubit pode chegar antes do próximo segundo.
          final (:phase, :seconds) = _read();
          final cancel = CntButton.ghost(
            label: 'Cancelar',
            onPressed: widget.busy ? null : widget.onCancel,
          );
          final main = switch (phase) {
            StreetRequestPhase.ready => CntButton(
              label: 'Confirmar',
              onPressed: widget.busy ? null : widget.onConfirm,
            ),
            null => CntButton.secondary(
              label: 'Tentar de novo',
              onPressed: widget.busy ? null : widget.onRetry,
            ),
            _ => null,
          };
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x3,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x0_5,
                children: [
                  Text('Pedido pendente', style: t.label),
                  Text(_subject, style: t.bodyStrong),
                  if (phase == StreetRequestPhase.waiting)
                    _count(context, seconds)
                  else
                    Semantics(
                      liveRegion: true,
                      child: Text(switch (phase) {
                        StreetRequestPhase.ready => 'Seu pedido está pronto.',
                        StreetRequestPhase.expired =>
                          'O pedido venceu. Peça de novo.',
                        _ => 'O tempo de espera ainda não foi conferido.',
                      }, style: t.body),
                    ),
                ],
              ),
              if (main == null)
                Align(alignment: Alignment.centerLeft, child: cancel)
              else
                CntActionGroup(primary: main, secondary: [cancel]),
            ],
          );
        },
      ),
    );
  }
}
