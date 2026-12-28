import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/utils/magic_number.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Quantas cotas faltam para o rendimento de um mês comprar mais uma. A conta é
/// a de `magic_number.dart`.
class CntMagicNumber extends StatelessWidget {
  const CntMagicNumber({
    super.key,
    required this.price,
    required this.dividendYield12m,
    this.held,
    this.monthsMissing = 0,
    this.currency = CntCurrency.brl,
    this.one = 'cota',
    this.many = 'cotas',
    this.loading = false,
  });

  final double? price;

  /// Rendimento em 12 meses, em porcento.
  final double? dividendYield12m;

  /// Cotas que o investidor tem. Nulo ou zero é fora da carteira.
  final double? held;

  /// Meses que faltam para um ano de proventos. Acima de zero, não há conta.
  final int monthsMissing;
  final CntCurrency currency;

  /// "ação" e "ações" no lugar de "cota" e "cotas".
  final String one, many;

  /// Primeira carga.
  final bool loading;

  @override
  Widget build(BuildContext context) => CntPending(
    loading: loading,
    label: 'Carregando Magic Number',
    placeholder: const CntShapedSkeleton.lines(count: 2),
    child: Builder(builder: _content),
  );

  Widget _content(BuildContext context) {
    final masked = context.select<PrivacyCubit?, bool>(
      (cubit) => cubit?.state ?? false,
    );
    final units = held ?? 0, owned = units > 0;
    final needed = monthsMissing > 0 ? null : magicNumber(dividendYield12m);
    final monthly = monthlyIncomePerUnit(price, dividendYield12m);
    String money(double value) => currency == CntCurrency.usd
        ? CntFormat.usd(value)
        : CntFormat.brl(value);
    final missing = needed == null ? 0 : (needed - units).ceil();
    final readout = magicNumberReadout(
      held: units,
      needed: needed,
      monthsMissing: monthsMissing,
      masked: masked,
      owned: owned,
      one: one,
      many: many,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        ?CntReadoutText.optional(context, readout),
        if (needed != null)
          CntStatStrip(
            minItemWidth: 120,
            children: [
              CntMetric(
                label:
                    '${many[0].toUpperCase()}${many.substring(1)} necessárias',
                value: Text('$needed'),
              ),
              if (owned)
                CntMetric(
                  label: 'Faltam',
                  // Quantas faltam diria quantas a pessoa tem.
                  value: missing <= 0
                      ? const Text('Nenhuma')
                      : masked
                      ? CntMaskedValue('$missing', placeholder: '•••••')
                      : Text('$missing'),
                ),
            ],
          ),
        // As cotas necessárias são públicas: a proporção diria quantas a pessoa
        // tem.
        if (needed != null && owned && masked)
          const CntMaskedValue(
            'Caminho oculto',
            placeholder: '••••• do caminho',
          )
        else if (needed != null && owned)
          Semantics(
            container: true,
            // Para baixo: "100%" só quando chegou.
            label:
                '${(units / needed * 100).clamp(0, 100).floor()}% do caminho',
            excludeSemantics: true,
            child: CntProgress(units / needed, label: 'Caminho'),
          ),
        if (needed != null && monthly != null)
          Text(
            'Preço da $one: ${money(price!)} · '
            'Provento médio por mês: ${money(monthly)}',
            style: context.cntText.caption.copyWith(
              color: context.cnt.textSecondary,
            ),
          ),
      ],
    );
  }
}
