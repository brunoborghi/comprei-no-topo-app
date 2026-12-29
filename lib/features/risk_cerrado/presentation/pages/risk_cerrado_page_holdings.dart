part of 'risk_cerrado_page.dart';

/// Colunas da tabela de notas.
Widget _noteColumns({
  required Widget asset,
  required Widget note,
  required Widget weight,
  required Widget gap,
  required Widget contribution,
  Widget? action,
}) {
  Widget end(int flex, Widget child) => Expanded(
    flex: flex,
    child: Align(alignment: Alignment.centerRight, child: child),
  );
  return Row(
    spacing: CntSpace.x5,
    children: [
      Expanded(flex: 3, child: asset),
      Expanded(flex: 4, child: note),
      Expanded(flex: 4, child: weight),
      end(2, gap),
      end(3, contribution),
      SizedBox(width: CntSize.touch, child: action),
    ],
  );
}

/// O ativo pelo código e pela empresa. A classe fica na cor e no leitor de tela,
/// e aparece por escrito quando não há outro nome.
class _RiskAsset extends StatelessWidget {
  const _RiskAsset(this.item);
  final CerradoAssetAllocation item;

  @override
  Widget build(BuildContext context) {
    final kind = item.assetClass.label, name = item.name.trim();
    final named = name.isNotEmpty && name != item.ticker;
    final cell = CntAssetCell(
      ticker: item.ticker,
      name: named ? name : kind,
      accentColor: context.cnt.assetClassColor(kind),
    );
    return named
        ? MergeSemantics(
            child: Semantics(label: kind, child: cell),
          )
        : cell;
  }
}

class _CerradoRow extends StatelessWidget {
  const _CerradoRow({
    super.key,
    required this.item,
    required this.wide,
    required this.scale,
    required this.onNoteChanged,
  });

  final CerradoAssetAllocation item;
  final bool wide;

  /// O maior peso da lista, atual ou ideal: a barra cheia.
  final double scale;
  final ValueChanged<int> onNoteChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final color = context.cnt.assetClassColor(item.assetClass.label);
    String percent(double value) => CntFormat.percent(value, decimals: 1);
    final asset = _RiskAsset(item);
    // O nome do controle diz de qual ativo é a nota.
    final note = MergeSemantics(
      child: Semantics(
        label: item.ticker,
        child: CntSliderField(
          label: 'Nota',
          min: 1,
          max: 10,
          divisions: 9,
          value: item.score.toDouble(),
          format: (v) => '${v.round()}/10',
          onChangeEnd: (v) => onNoteChanged(v.round()),
        ),
      ),
    );
    final weight = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x1_5,
      children: [
        Text(
          '${percent(item.currentWeightPct)} atual · ${percent(item.idealWeightPct)} ideal',
          style: t.label,
        ),
        CntProgress(
          scale > 0 ? item.currentWeightPct / scale : 0,
          label:
              'Peso atual de ${percent(item.currentWeightPct)}, ideal de ${percent(item.idealWeightPct)}',
          target: scale > 0 ? item.idealWeightPct / scale : null,
          color: color,
          mini: true,
        ),
      ],
    );
    final gap = CntDelta.points(item.gapPp, neutral: true);
    final contribution = item.suggestedContributionBrl > 0
        ? CntAmount(item.suggestedContributionBrl, size: CntAmountSize.body)
        : Text('Sem aporte', style: t.caption);
    final buy = CntIconButton(
      tooltip: 'Registrar compra de ${item.ticker}',
      icon: LucideIcons.plus,
      onPressed: () => context.read<AssetDestinations>().compose(
        context,
        initialTicker: item.ticker,
        initialAssetClass: item.assetClass,
      ),
    );
    if (wide) {
      return _noteColumns(
        asset: asset,
        note: note,
        weight: weight,
        gap: gap,
        contribution: contribution,
        action: buy,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        Row(
          children: [
            Expanded(child: asset),
            buy,
          ],
        ),
        note,
        weight,
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x3,
          runSpacing: CntSpace.x1,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CntSpace.x1_5,
              children: [
                Text(CntTerm.desvioDaMeta.shortLabel, style: t.caption),
                gap,
              ],
            ),
            contribution,
          ],
        ),
      ],
    );
  }
}
