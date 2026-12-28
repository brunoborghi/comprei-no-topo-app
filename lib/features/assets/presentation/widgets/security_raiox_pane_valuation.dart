part of 'security_raiox_pane.dart';

/// O preço que cada método aceita pagar, e a margem até ele.
class _PriceCeiling extends StatelessWidget {
  const _PriceCeiling(this.data, {required this.onDesiredYield});

  final _RaioXData data;
  final ValueChanged<int> onDesiredYield;

  @override
  Widget build(BuildContext context) {
    final asset = data.asset, analysis = data.profile.assessment;
    final isFii = asset.effectiveDisplayProfile.isFii;
    final (:price, :dy, :lpa, :vpa, :pvp, :avgDps5y, :valuation, checklist: _) =
        analysis;
    final pending = data.pending;
    // Um método basta: o outro diz o que falta nele.
    final known =
        valuation != null &&
        (avgDps5y != null || vpa != null && (isFii || lpa != null));
    if (!pending && !known) {
      return CntEmptyState(
        kind: CntEmptyKind.unavailable,
        title: 'Ainda não dá para analisar este ativo',
        message: _missingAnalysis([
          if (price == null) 'preço atual',
          if (lpa == null && !isFii) 'lucro por ação',
          if (vpa == null)
            isFii ? 'valor patrimonial por cota' : 'patrimônio por ação',
          if (avgDps5y == null) 'proventos dos últimos 5 anos',
          if (dy == null) 'rendimento em 12 meses',
        ]),
      );
    }
    final currency = _currencyOf(asset);
    String money(double value) => currency == CntCurrency.usd
        ? CntFormat.usd(value)
        : CntFormat.brl(value);
    final bazin = _MethodCard(
      title: 'Preço-teto pelo método de Bazin',
      explanation: avgDps5y == null
          ? 'Provento médio de 5 anos dividido pelo rendimento desejado.'
          : 'Provento médio de 5 anos, ${money(avgDps5y)}, dividido pelo rendimento desejado.',
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x1,
        children: [
          Text('Rendimento desejado', style: context.cntText.label),
          CntChoiceChips<int>(
            label: 'Rendimento desejado',
            options: const {6: '6%', 7: '7%', 8: '8%', 10: '10%'},
            value: data.profile.desiredDyPct,
            onChanged: onDesiredYield,
          ),
        ],
      ),
      target: valuation?.bazinPrice,
      targetName: 'preço-teto',
      price: price,
      marginPct: valuation?.bazinMarginPct,
      currency: currency,
      pending: pending,
      missing: 'Sem histórico de proventos',
    );
    final graham = _MethodCard(
      title: isFii
          ? 'Valor patrimonial (P/VP de 1,00)'
          : 'Valor justo pelo método de Graham',
      explanation: !isFii
          ? 'Raiz de 22,5 × lucro por ação × patrimônio por ação.'
          : pvp == null
          ? 'Patrimônio do fundo dividido pelas cotas.'
          : 'Patrimônio do fundo dividido pelas cotas. P/VP de ${CntFormat.decimal(pvp)}.',
      target: isFii ? vpa : valuation?.grahamPrice,
      targetName: isFii ? 'valor patrimonial' : 'valor justo',
      price: price,
      marginPct: isFii ? null : valuation?.grahamMarginPct,
      currency: currency,
      pending: pending,
      missing: isFii
          ? 'Sem valor patrimonial'
          : 'Sem lucro e patrimônio por ação',
    );

    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth >= MediaQuery.textScalerOf(context).scale(560)
          ? CntEqualHeightRow(gap: CntSpace.x3, children: [bazin, graham])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: [bazin, graham],
            ),
    );
  }
}

/// Um método de avaliação: o preço que ele aceita e quanto falta até ele.
class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.title,
    required this.explanation,
    required this.target,
    required this.targetName,
    required this.price,
    required this.marginPct,
    required this.currency,
    required this.pending,
    required this.missing,
    this.controls,
  });

  final String title, explanation, targetName, missing;
  final Widget? controls;
  final double? target, price, marginPct;
  final CntCurrency currency;
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final target = this.target, margin = marginPct;
    return CntCardSurface(
      tone: CntCardTone.inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: CntSpace.x0_5,
            children: [
              Text(title, style: t.bodyStrong),
              Text(
                explanation,
                style: t.caption.copyWith(color: c.textSecondary),
              ),
            ],
          ),
          ?controls,
          CntPending(
            loading: pending && target == null,
            label: 'Carregando $targetName',
            placeholder: const CntBone(.65, CntSpace.x6),
            child: target == null
                ? Text(missing, style: t.body.copyWith(color: c.textSecondary))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x3,
                    children: [
                      Wrap(
                        spacing: CntSpace.x3,
                        runSpacing: CntSpace.x1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          CntAmount(
                            target,
                            currency: currency,
                            size: CntAmountSize.kpiSm,
                            masked: false,
                          ),
                          if (margin != null)
                            CntDelta(margin, decimals: 1, period: 'de margem'),
                        ],
                      ),
                      if (price != null)
                        CntRangeBar(
                          value: price,
                          min: 0,
                          max: target,
                          minName: 'zero',
                          maxName: targetName,
                          inline: true,
                          currency: currency,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist(this.result);
  final _ChecklistResult result;

  @override
  Widget build(BuildContext context) {
    final last = result.items.length - 1;
    return CntSectionCard(
      embedded: true,
      title: 'Checklist fundamentalista',
      subtitle:
          '${result.passed} de ${result.items.length} critérios aprovados',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          CntMeter.linear(
            result.score.toDouble(),
            label: 'Nota do checklist',
            bands: _ChecklistResult.bands,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, item) in result.items.indexed)
                CntDataRow(
                  divider: i < last,
                  child: CntRecord(
                    leading: CntIcon(
                      item.passed ? CntIcons.success : CntIcons.error,
                      tone: item.passed ? CntTone.positive : CntTone.warning,
                      label: item.passed ? 'Aprovado' : 'Reprovado',
                    ),
                    title: Text(item.label),
                    subtitle: Text(item.why),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
