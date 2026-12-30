import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_step_heading.dart';
import 'package:material_ui/material_ui.dart';

/// Tarefa longa demais para os dois tamanhos de `CntDialog`.
const transferDialogSize = Size(920, 740);

/// Folha no celular, diálogo largo nos demais. `framed` diz que a folha já traz
/// o título e o botão de fechar.
Future<void> showTransferPanel(
  BuildContext context, {
  required String title,
  required Widget Function(bool framed) builder,
}) {
  if (MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth) {
    return showCntSheet<void>(
      context: context,
      title: title,
      scrollBody: false,
      body: builder(true),
    );
  }
  return showCntDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.all(CntSpace.x6),
      constraints: BoxConstraints.loose(transferDialogSize),
      child: CntGround(
        CntGroundTone.surface,
        child: ClipRSuperellipse(
          borderRadius: CntRadius.dialogs,
          child: builder(false),
        ),
      ),
    ),
  );
}

/// Título e fechar, no diálogo.
class TransferHeader extends StatelessWidget {
  const TransferHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      CntSpace.x6,
      CntSpace.x4,
      CntSpace.x3,
      0,
    ),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            namesRoute: true,
            child: Text(title, style: context.cntText.pageTitle),
          ),
        ),
        CntIconButton(
          icon: CntIcons.close,
          tooltip: 'Fechar',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    ),
  );
}

/// As etapas em linha. Sem largura, só a atual.
class TransferSteps extends StatelessWidget {
  const TransferSteps(this.names, this.current, {super.key});
  final List<String> names;
  final int current;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < MediaQuery.textScalerOf(context).scale(560)) {
        return CntStepHeading(
          number: current + 1,
          title: names[current],
          state: CntStepState.current,
          summary: 'Etapa ${current + 1} de ${names.length}',
          last: true,
        );
      }
      return Row(
        spacing: CntSpace.x3,
        children: [
          for (final (i, name) in names.indexed)
            Expanded(
              child: CntStepHeading(
                number: i + 1,
                title: name,
                state: i < current
                    ? CntStepState.done
                    : i == current
                    ? CntStepState.current
                    : CntStepState.pending,
                last: true,
              ),
            ),
        ],
      );
    },
  );
}
