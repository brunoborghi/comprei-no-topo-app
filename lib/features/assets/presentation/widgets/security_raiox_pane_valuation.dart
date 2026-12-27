part of 'security_raiox_pane.dart';

extension _Valuation on _SecurityRaioXPaneState {
  Widget _buildValuationTab(
    BuildContext context, {
    required PortfolioAssetEntity asset,
    required SecurityValuationResult? valuation,
    required _ChecklistResult? checklist,
    required bool isFii,
    required double? price,
    required double? vpa,
    required double? avgDps5y,
  }) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);

    final bazinPrice = valuation?.bazinPrice;
    final grahamPrice = valuation?.grahamPrice;
    final bazinMargin = valuation?.bazinMarginPct;
    final grahamMargin = valuation?.grahamMarginPct;
    final bazinCard = CntCardSurface(
      tone: CntCardTone.inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Preço-teto pelo método de Bazin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Provento médio de 5 anos (${avgDps5y != null ? AppFormatters.brl(avgDps5y) : '—'}) ÷ rendimento desejado',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: CntRadius.controls,
                  border: Border.all(color: c.borderSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final dy in const [6, 7, 8, 10])
                      CntPressable(
                        borderRadius: BorderRadius.circular(6),
                        haptic: CntHapticLevel.selection,
                        onTap: () => _bloc.add(DesiredYieldChanged(dy)),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _desiredDyPct == dy
                                ? c.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$dy%',
                            style: CntTheme.monoNum(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _desiredDyPct == dy
                                  ? Colors.white
                                  : c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_pending && bazinPrice == null)
            const CntAreaSkeleton.custom(
              label: 'Carregando preço teto',
              child: CntBone(.65, 24),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  bazinPrice != null ? AppFormatters.brl(bazinPrice) : '—',
                  style: context.cntText.kpiValueSm.copyWith(fontSize: 22),
                ),
                if (bazinMargin != null)
                  Text(
                    bazinMargin > 0
                        ? 'Margem ${CntFormat.percent(bazinMargin, decimals: 1, showPlusSign: true)} (Abaixo do teto)'
                        : '${CntFormat.percent(bazinMargin, decimals: 1)} (Acima do teto)',
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: bazinMargin > 0 ? c.positive : c.warning,
                    ),
                  )
                else
                  Text(
                    'Sem histórico de proventos',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
              ],
            ),
        ],
      ),
    );

    final grahamCard = CntCardSurface(
      tone: CntCardTone.inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFii
                ? 'Valor patrimonial (P/VP de 1,00)'
                : 'Valor justo pelo método de Graham',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isFii && vpa != null && _bloc.state.assessment.pvp != null
                ? 'VP/cota ${AppFormatters.brl(vpa)} · P/VP ${CntFormat.decimal(_bloc.state.assessment.pvp!, decimals: 2)}'
                : '√(22,5 × lucro por ação × patrimônio por ação)',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 12),
          if (_pending && (isFii ? vpa : grahamPrice) == null)
            const CntAreaSkeleton.custom(
              label: 'Carregando valor justo',
              child: CntBone(.65, 24),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  isFii && vpa != null
                      ? AppFormatters.brl(vpa)
                      : grahamPrice != null
                      ? AppFormatters.brl(grahamPrice)
                      : '—',
                  style: context.cntText.kpiValueSm.copyWith(fontSize: 22),
                ),
                if (grahamMargin != null)
                  Text(
                    grahamMargin > 0
                        ? 'Margem ${CntFormat.percent(grahamMargin, decimals: 1, showPlusSign: true)}'
                        : '${CntFormat.percent(grahamMargin, decimals: 1)} sobre valor justo',
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: grahamMargin > 0 ? c.positive : c.warning,
                    ),
                  )
                else
                  Text(
                    'Não aplicável',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
              ],
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 600) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: bazinCard),
                  const SizedBox(width: 14),
                  Expanded(child: grahamCard),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [bazinCard, const SizedBox(height: 12), grahamCard],
            );
          },
        ),
        const SizedBox(height: 20),

        if (checklist != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Checklist fundamentalista',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      '${checklist.passed} de ${checklist.items.length} critérios aprovados',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              Text(
                '${checklist.score}/100',
                style: CntTheme.monoNum(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: checklist.score >= 82
                      ? c.positive
                      : checklist.score >= 62
                      ? c.info
                      : c.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: CntRadius.cards,
              border: Border.all(color: c.borderSubtle),
            ),
            child: Column(
              children: [
                for (var i = 0; i < checklist.items.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          checklist.items[i].passed
                              ? LucideIcons.circleCheck
                              : LucideIcons.circleX,
                          size: 16,
                          color: checklist.items[i].passed
                              ? c.positive
                              : c.warning,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            checklist.items[i].label,
                            style: TextStyle(
                              fontSize: 12,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          isMasked &&
                                  (checklist.items[i].label.startsWith(
                                        'Rentabilidade',
                                      ) ||
                                      checklist.items[i].label.startsWith(
                                        'Concentração',
                                      ))
                              ? '•••'
                              : checklist.items[i].metric,
                          style: CntTheme.monoNum(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < checklist.items.length - 1)
                    Divider(height: 1, color: c.borderSubtle),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          context.watch<AssetAnalysisBuilder>()(asset: asset),
        ],
      ],
    );
  }
}
