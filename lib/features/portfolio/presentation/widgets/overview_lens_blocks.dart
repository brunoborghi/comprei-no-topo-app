import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:material_ui/material_ui.dart';

/// Os blocos da Visão geral que mudam de lugar com a visão.
enum OverviewBlock {
  returns('returns', 'Rentabilidade contra índices'),
  monthlyReturns('monthly-returns', 'Rentabilidade mensal'),
  riskReturn('risk-return', 'Risco × retorno por classe'),
  contribution('contribution', 'Atribuição de resultado por classe'),
  allocation('allocation', 'Alocação por classe'),
  monthlyIncome('monthly-income', 'Proventos por mês'),
  income('income', 'Renda passiva'),
  health('health', 'Risco'),
  positions('positions', 'Posições e variações do dia');

  const OverviewBlock(this.id, this.title);

  /// Vai para a conta: não muda nem é reaproveitado.
  final String id;
  final String title;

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

/// Um bloco que muda de lugar com a visão, com a troca esmaecida. A ordem é da
/// superfície `visao-geral`.
class OverviewLensBlocks extends StatelessWidget {
  const OverviewLensBlocks({
    super.key,
    required this.block,
    required this.child,
  });

  final OverviewBlock block;
  final Widget child;

  @override
  Widget build(BuildContext context) => CntLensFade(
    lens: overviewLens(context),
    child: KeyedSubtree(key: ValueKey(block), child: child),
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
