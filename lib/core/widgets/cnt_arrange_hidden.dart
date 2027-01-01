import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:material_ui/material_ui.dart';

/// Lista "Ocultos", no fim da tela em modo Organizar. Um bloco solto sobre ela
/// também é ocultado.
class CntArrangeHidden extends StatelessWidget {
  const CntArrangeHidden({
    super.key,
    required this.hidden,
    required this.onShow,
    this.highlighted = false,
  });

  /// Id e nome de cada bloco oculto.
  final Map<String, String> hidden;
  final ValueChanged<String> onShow;

  /// Há um bloco erguido sobre a lista.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, text = context.cntText;
    return DecoratedBox(
      decoration: CntShape.box(
        color: highlighted ? c.primarySoft : c.surface,
        radius: CntRadius.cards,
        side: BorderSide(color: highlighted ? c.primaryBorder : c.borderSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(CntSpace.x4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: CntSpace.x2,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Ocultos',
                style: text.sectionTitle.copyWith(color: c.textPrimary),
              ),
            ),
            if (hidden.isEmpty)
              Text(
                'Nenhum bloco oculto. Arraste um bloco até aqui ou use '
                '"Ocultar" no menu dele.',
                style: text.body.copyWith(color: c.textSecondary),
              ),
            for (final MapEntry(key: id, value: title) in hidden.entries)
              Row(
                key: ValueKey(id),
                spacing: CntSpace.x2,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: text.body.copyWith(color: c.textPrimary),
                    ),
                  ),
                  Semantics(
                    container: true,
                    label: 'Mostrar $title',
                    button: true,
                    excludeSemantics: true,
                    onTap: () => onShow(id),
                    child: CntButton(
                      label: 'Mostrar',
                      kind: CntButtonKind.ghost,
                      icon: CntIcons.showValues,
                      onPressed: () => onShow(id),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Fora do modo, a última linha de uma tela com blocos ocultos.
class CntArrangeHiddenLine extends StatelessWidget {
  const CntArrangeHiddenLine({
    super.key,
    required this.count,
    required this.onArrange,
  });

  final int count;
  final VoidCallback onArrange;

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: CntSpace.x2,
    children: [
      Text(
        count == 1 ? '1 bloco oculto' : '$count blocos ocultos',
        style: context.cntText.body.copyWith(color: context.cnt.textSecondary),
      ),
      CntButton(
        label: 'Organizar',
        kind: CntButtonKind.ghost,
        onPressed: onArrange,
      ),
    ],
  );
}
