import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Um bloco de apoio em 4 colunas ao lado do principal, em 8, a partir de 1200
/// px. Antes disso, e com texto grande, um embaixo do outro. É a regra do
/// `aside` de [CntPageScaffold], para uma seção só e com o apoio antes ou depois.
class PanoramaSplit extends StatelessWidget {
  const PanoramaSplit({
    super.key,
    required this.main,
    required this.support,
    this.supportFirst = false,
    this.minSupport = 0,
  });

  final Widget main, support;

  /// O apoio vem antes na leitura: à esquerda, ou em cima quando empilha.
  final bool supportFirst;

  /// Largura de que o apoio precisa para ficar ao lado. Se quatro colunas são
  /// mais estreitas, os dois empilham. Cresce com o tamanho do texto.
  final double minSupport;

  /// Se a janela e o texto deixam os blocos lado a lado.
  static bool besideOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= CntBreakpoint.desktop.min &&
      MediaQuery.textScalerOf(context).scale(1) <= 1.3;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = CntSpace.x6;
      final four = math.max(
        (box.maxWidth - gap * 2) / 3,
        CntPageScaffold.asideMin,
      );
      final beside =
          besideOf(context) &&
          four >= MediaQuery.textScalerOf(context).scale(minSupport);
      // A mesma árvore nas duas formas: mudar de largura não perde a página da
      // lista nem o resumo gerado.
      final blocks = [
        Flexible(
          key: const ValueKey('principal'),
          flex: beside ? 1 : 0,
          fit: beside ? FlexFit.tight : FlexFit.loose,
          child: main,
        ),
        SizedBox(
          key: const ValueKey('apoio'),
          width: beside ? four : null,
          child: support,
        ),
      ];
      return Flex(
        direction: beside ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: beside
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.stretch,
        spacing: beside ? gap : context.cntDensity.sectionGap,
        children: supportFirst ? blocks.reversed.toList() : blocks,
      );
    },
  );
}
