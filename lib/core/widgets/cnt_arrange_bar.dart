import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Barra do modo Organizar, presa acima do conteúdo. No celular, "Cancelar" e
/// "Concluir" ficam em [CntArrangeActions], no lugar da barra inferior.
class CntArrangeBar extends StatelessWidget {
  const CntArrangeBar({
    super.key,
    required this.screen,
    required this.form,
    this.lens,
    required this.onUndo,
    required this.onRestore,
    required this.onCancel,
    required this.onConclude,
  });

  final String screen;
  final CntLayoutForm form;

  /// Nula numa tela igual nas duas visões.
  final CntLens? lens;

  /// Nulos sem o que desfazer ou restaurar.
  final VoidCallback? onUndo, onRestore;
  final VoidCallback onCancel, onConclude;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth));

  Widget _build(BuildContext context, double area) {
    final c = context.cnt, text = context.cntText;
    final width = MediaQuery.sizeOf(context).width;
    final phone = CntLayoutForm.forWidth(width) == CntLayoutForm.phone;
    final named =
        width >= CntBreakpoint.desktop.min &&
        // Num painel, os nomes deixariam "Concluir" sozinho na linha de baixo.
        area >= CntBreakpoint.tablet.min &&
        MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    Widget tool(String label, IconData icon, VoidCallback? onPressed) => named
        ? CntButton.ghost(label: label, icon: icon, onPressed: onPressed)
        : CntIconButton(icon: icon, tooltip: label, onPressed: onPressed);
    final title = Semantics(
      header: true,
      liveRegion: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: 'Organizando $screen',
              style: text.bodyStrong.copyWith(color: c.textPrimary),
            ),
            TextSpan(
              text: [
                '',
                if (lens case final lens?) lens.label,
                form.label,
              ].join(' · '),
            ),
          ],
          style: text.body.copyWith(color: c.textSecondary),
        ),
      ),
    );
    final tools = [
      tool('Desfazer', LucideIcons.undo2, onUndo),
      tool('Restaurar padrão', LucideIcons.rotateCcw, onRestore),
    ];
    return ColoredBox(
      color: c.canvas,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CntDivider(),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: CntPageScaffold.marginFor(width),
              vertical: CntSpace.x2,
            ),
            child: phone
                ? Row(
                    children: [
                      Expanded(child: title),
                      ...tools,
                    ],
                  )
                : Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: CntSpace.x4,
                    runSpacing: CntSpace.x2,
                    children: [
                      title,
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: CntSpace.x2,
                        runSpacing: CntSpace.x2,
                        children: [
                          ...tools,
                          CntButton.secondary(
                            label: 'Cancelar',
                            onPressed: onCancel,
                          ),
                          CntButton(label: 'Concluir', onPressed: onConclude),
                        ],
                      ),
                    ],
                  ),
          ),
          const CntDivider(),
        ],
      ),
    );
  }
}

/// "Cancelar" e "Concluir" no pé da tela do celular, enquanto o modo dura.
class CntArrangeActions extends StatelessWidget {
  const CntArrangeActions({
    super.key,
    required this.onCancel,
    required this.onConclude,
  });

  final VoidCallback onCancel, onConclude;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.cnt.canvas,
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CntDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CntSpace.x4,
              vertical: CntSpace.x2,
            ),
            child: Row(
              spacing: CntSpace.x2,
              children: [
                Expanded(
                  child: CntButton.secondary(
                    label: 'Cancelar',
                    expand: true,
                    onPressed: onCancel,
                  ),
                ),
                Expanded(
                  child: CntButton(
                    label: 'Concluir',
                    expand: true,
                    onPressed: onConclude,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
