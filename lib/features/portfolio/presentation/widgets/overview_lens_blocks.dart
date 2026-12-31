import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:material_ui/material_ui.dart';

/// Os blocos da Visão geral que mudam de lugar com a visão.
enum OverviewBlock {
  returns,
  monthlyReturns,
  riskReturn,
  contribution,
  allocation,
  monthlyIncome,
  income,
  positions,
  health;

  /// Um gráfico divide a linha com o gráfico vizinho quando os dois cabem.
  bool get isChart => switch (this) {
    returns ||
    monthlyReturns ||
    riskReturn ||
    contribution ||
    monthlyIncome => true,
    allocation || income || positions || health => false,
  };

  /// Uma faixa de poucos indicadores, que sozinha pararia no meio da linha.
  bool get isStrip => this == income || this == health;

  bool _pairsWith(OverviewBlock next) =>
      isChart && next.isChart || isStrip && next.isStrip;

  /// Menor card em que uma faixa de três indicadores os mostra com o nome inteiro
  /// e a ação fica na linha do título. Medido no card, com texto em 1,0.
  static const threeWide = 840.0;

  /// O mesmo com quatro indicadores: "Renda passiva" na Técnica.
  static const fourWide = 1072.0;

  /// O mínimo de cada card do par de faixas: o maior entre os dois da visão, no
  /// múltiplo de 8 acima. `cume_visao_geral_test` mede os cards e confere.
  static double stripWidth(CntLens lens) => switch (lens) {
    CntLens.price => fourWide,
    CntLens.business => threeWide,
  };

  /// As linhas da página, na ordem de leitura: um bloco sozinho ou um par de
  /// vizinhos, de gráficos ou de faixas de indicadores.
  static List<List<OverviewBlock>> rows(List<OverviewBlock> order) {
    final rows = <List<OverviewBlock>>[];
    for (final block in order) {
      final last = rows.lastOrNull;
      if (last?.length == 1 && last!.single._pairsWith(block)) {
        last.add(block);
      } else {
        rows.add([block]);
      }
    }
    return rows;
  }

  /// Primeiro os da visão (`lentes.md` 3), depois os demais: a visão muda a ordem
  /// e não esconde nada. Em Fundamentos, o risco vem logo depois da renda.
  static List<OverviewBlock> order(CntLens lens) => switch (lens) {
    CntLens.price => const [
      returns,
      monthlyReturns,
      riskReturn,
      contribution,
      allocation,
      monthlyIncome,
      health,
      income,
      positions,
    ],
    CntLens.business => const [
      monthlyIncome,
      income,
      health,
      allocation,
      positions,
      returns,
      riskReturn,
      monthlyReturns,
      contribution,
    ],
  };
}

/// A visão da tela. Sem [LensCubit] acima, vale a padrão.
CntLens overviewLens(BuildContext context) =>
    context.select<LensCubit?, CntLens?>((cubit) => cubit?.state) ??
    CntLens.business;

/// O primeiro bloco da visão, ou os que vêm depois dele.
enum OverviewPart { first, rest }

/// Põe os blocos na ordem da visão. Só ele se reconstrói na troca: cada bloco
/// muda de lugar com a mesma chave e o mesmo estado.
class OverviewLensBlocks extends StatelessWidget {
  const OverviewLensBlocks({
    super.key,
    required this.part,
    required this.blocks,
    required this.keys,
  });

  final OverviewPart part;
  final Map<OverviewBlock, Widget> blocks;

  /// Da página: um bloco passa de uma parte à outra sem ser remontado.
  final Map<OverviewBlock, GlobalKey> keys;

  @override
  Widget build(BuildContext context) => _Reordered(
    lens: overviewLens(context),
    part: part,
    blocks: blocks,
    keys: keys,
  );
}

/// Mostra [child] só em [lens]: um indicador que a faixa do topo não traz nela.
class OverviewLensOnly extends StatelessWidget {
  const OverviewLensOnly({super.key, required this.lens, required this.child});

  final CntLens lens;
  final Widget child;

  @override
  Widget build(BuildContext context) => overviewLens(context) == lens
      ? Padding(
          padding: const EdgeInsets.only(bottom: CntSpace.x4),
          child: child,
        )
      : const SizedBox.shrink();
}

class _Reordered extends StatelessWidget {
  const _Reordered({
    required this.lens,
    required this.part,
    required this.blocks,
    required this.keys,
  });
  final CntLens lens;
  final OverviewPart part;
  final Map<OverviewBlock, Widget> blocks;
  final Map<OverviewBlock, GlobalKey> keys;

  @override
  Widget build(BuildContext context) {
    final gap = context.cntDensity.sectionGap;
    // Um bloco desligado na plataforma não vem da página.
    final order = OverviewBlock.order(lens).where(blocks.containsKey).toList();
    final rows = OverviewBlock.rows(switch (part) {
      OverviewPart.first => order.sublist(0, 1),
      OverviewPart.rest => order.sublist(1),
    });
    // Cada bloco na sua camada: o realce sob o ponteiro repinta só ele, e não a
    // página toda, ainda mais com a rolagem passando debaixo do ponteiro.
    Widget card(OverviewBlock block) => RepaintBoundary(
      key: keys[block],
      child: KeyedSubtree(key: ValueKey(block), child: blocks[block]!),
    );
    return CntLensFade(
      lens: lens,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: [
          for (final row in rows)
            if (row.length == 1)
              card(row.single)
            else
              CntFlowGrid(
                // Um gráfico precisa da largura em que chega à altura cheia. Uma
                // faixa de indicadores, da que mostra os nomes inteiros.
                minItemWidth: row.first.isStrip
                    ? OverviewBlock.stripWidth(lens)
                    : CntChartTheme.wideWidth +
                          2 * context.cntDensity.cardPadding,
                maxColumns: 2,
                gap: gap,
                children: [for (final block in row) card(block)],
              ),
        ],
      ),
    );
  }
}
