import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_menu.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/features/street_mode/domain/entities/trusted_network.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// O nome que aparece quando o ponto não tem um: a posição dele na rede.
String streetPointNumber(TrustedNetwork network, String pointHash) =>
    'Ponto ${network.points.indexOf(pointHash) + 1}';

String streetPointName(TrustedNetwork network, String pointHash) =>
    network.pointLabels[pointHash] ?? streetPointNumber(network, pointHash);

/// Os pontos de acesso de uma rede segura. Mostra o nome ou o número, nunca o
/// identificador nem o hash.
class StreetPoints extends StatelessWidget {
  const StreetPoints({
    super.key,
    required this.network,
    required this.onRemove,
    this.onRename,
    this.current,
    this.busy = false,
  });

  final TrustedNetwork network;

  /// O hash do ponto em que o aparelho está.
  final String? current;
  final bool busy;
  final ValueChanged<String> onRemove;

  /// Nulo, a lista não oferece renomear.
  final ValueChanged<String>? onRename;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final points = network.points;
    final last = points.length == 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x1,
      children: [
        Semantics(
          header: true,
          child: Text('Pontos de acesso', style: t.label),
        ),
        for (final point in points)
          CntDataRow(
            key: ValueKey(point),
            divider: point != points.last,
            child: Row(
              spacing: CntSpace.x3,
              children: [
                Expanded(child: _name(context, point)),
                if (!last || onRename != null)
                  CntActionMenu<bool>(
                    label:
                        'Ações de ${streetPointName(network, point)} em '
                        '${network.label}',
                    entries: [
                      if (onRename != null)
                        const CntMenuItem(
                          value: false,
                          label: 'Renomear',
                          icon: CntIcons.edit,
                        ),
                      if (!last)
                        const CntMenuItem(
                          value: true,
                          label: 'Remover',
                          icon: CntIcons.delete,
                          destructive: true,
                        ),
                    ],
                    onSelected: busy
                        ? null
                        : (remove) =>
                              remove ? onRemove(point) : onRename!(point),
                  ),
              ],
            ),
          ),
        if (last)
          Text('Para tirar o último ponto, remova a rede.', style: t.label),
      ],
    );
  }

  Widget _name(BuildContext context, String point) {
    final t = context.cntText;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x0_5,
        children: [
          Text(streetPointName(network, point), style: t.body),
          if (point == current)
            Row(
              spacing: CntSpace.x1,
              children: [
                const CntIcon(
                  LucideIcons.wifi,
                  size: CntIconSize.xs,
                  tone: CntTone.positive,
                ),
                Expanded(child: Text('Você está neste ponto', style: t.label)),
              ],
            ),
        ],
      ),
    );
  }
}

/// "Nome deste ponto", sempre opcional.
class StreetPointField extends StatelessWidget {
  const StreetPointField({
    super.key,
    required this.controller,
    required this.onSubmitted,
    this.number,
    this.focusNode,
    this.enabled = true,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  /// Como o ponto aparece sem nome. Nulo, ele é o primeiro da rede.
  final String? number;
  final FocusNode? focusNode;
  final bool enabled, autofocus;

  @override
  Widget build(BuildContext context) => CntTextField(
    label: 'Nome deste ponto',
    hint: 'Sala',
    helper: 'Em branco, fica ${number ?? 'Ponto 1'}.',
    optional: true,
    controller: controller,
    focusNode: focusNode,
    enabled: enabled,
    autofocus: autofocus,
    inputFormatters: [
      LengthLimitingTextInputFormatter(TrustedNetwork.maxLabel),
    ],
    textInputAction: TextInputAction.done,
    onSubmitted: (_) => onSubmitted(),
  );
}

/// Devolve o nome digitado. Em branco, o ponto volta ao número.
class StreetPointDialog extends StatefulWidget {
  const StreetPointDialog({
    super.key,
    required this.network,
    required this.pointHash,
  });

  final TrustedNetwork network;
  final String pointHash;

  @override
  State<StreetPointDialog> createState() => _StreetPointDialogState();
}

class _StreetPointDialogState extends State<StreetPointDialog> {
  late final _text = TextEditingController(
    text: widget.network.pointLabels[widget.pointHash],
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(context, _text.text.trim());

  @override
  Widget build(BuildContext context) => CntActionDialog(
    title: 'Renomear ponto',
    icon: null,
    content: StreetPointField(
      controller: _text,
      number: streetPointNumber(widget.network, widget.pointHash),
      autofocus: true,
      onSubmitted: _save,
    ),
    primary: CntButton(label: 'Salvar', onPressed: _save),
  );
}
