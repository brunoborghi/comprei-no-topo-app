part of 'security_raiox_pane.dart';

String _curveIndex(YieldCurveConfig curve) => switch (curve.curveType) {
  YieldCurveType.pctCdi || YieldCurveType.cdiPlus => 'CDI',
  YieldCurveType.ipcaPlus => 'IPCA',
  YieldCurveType.prefixado => 'Prefixado',
};

String _curveRate(YieldCurveConfig curve) {
  final rate = CntFormat.percent(
    curve.rateValue,
    decimals: curve.rateValue == curve.rateValue.roundToDouble() ? 0 : 2,
  );
  return switch (curve.curveType) {
    YieldCurveType.pctCdi => '$rate do CDI',
    YieldCurveType.cdiPlus => 'CDI + $rate ao ano',
    YieldCurveType.ipcaPlus => 'IPCA + $rate ao ano',
    YieldCurveType.prefixado => '$rate ao ano',
  };
}

/// A posição na carteira. Com valores ocultos, dinheiro e quantidade viram
/// pontos e os percentuais ficam.
class _OwnedPosition extends StatefulWidget {
  const _OwnedPosition(
    this.asset, {
    required this.masked,
    required this.report,
    required this.transactions,
    required this.rangeShown,
    required this.summit,
  });
  final PortfolioAssetEntity asset;

  /// [summit]: o gráfico do saldo e as compras entram aqui.
  final bool masked, rangeShown, summit;
  final ReturnReport? report;
  final List<PortfolioTransactionEntity> transactions;

  @override
  State<_OwnedPosition> createState() => _OwnedPositionState();
}

class _OwnedPositionState extends State<_OwnedPosition> {
  late List<WealthPoint> _points = _history();
  late CntHighWater? _summit = WealthPoint.highWater(_points);

  PortfolioAssetEntity get asset => widget.asset;
  bool get masked => widget.masked;

  List<WealthPoint> _history() =>
      positionPoints(WealthHistory.position(widget.report, asset.ticker));

  @override
  void didUpdateWidget(_OwnedPosition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.report, oldWidget.report) ||
        asset.ticker != oldWidget.asset.ticker) {
      _points = _history();
      _summit = WealthPoint.highWater(_points);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = asset.effectiveDisplayProfile;
    final fixed = profile.isFixedIncome || profile.isTreasury;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Semantics(
          header: true,
          child: Text('Minha posição', style: context.cntText.sectionTitle),
        ),
        if (asset.hasPricingGap)
          CntNotice(
            type: CntNoticeType.info,
            title: asset.pricingLabel,
            message: [
              if (masked)
                'Quantidade e valores ocultos'
              else ...[
                'Quantidade: ${CntFormat.quantity(asset.quantity)}',
                if (asset.referenceBrl case final value?)
                  asset.lacksValuation
                      ? 'Custo: ${CntFormat.brl(value)}'
                      : 'Saldo: ${CntFormat.brl(value)}',
              ],
              if (asset.profitabilityPct case final result?)
                'Rentabilidade: ${CntFormat.percent(result, showPlusSign: true)}',
              if (asset.pricing?['reason'] == 'missing_quote')
                'Envie o extrato do plano para ver o saldo',
            ].join(' · '),
          )
        else ...[
          if (asset.planQuoteOutdated)
            CntNotice(
              type: CntNoticeType.warning,
              title: 'Cota desatualizada',
              message:
                  'O saldo usa a cota de ${CntFormat.dateBr(asset.pricing!['asOf'])}. Envie um extrato mais recente do plano.',
            ),
          LayoutBuilder(
            // Colunas estreitas abreviam o saldo no painel largo. No celular,
            // duas colunas ainda cabem com os valores inteiros.
            builder: (context, box) => CntStatStrip(
              minItemWidth: fixed || box.maxWidth > 400 ? 240 : 136,
              maxItemWidth: CntStatStrip.itemMax,
              children: fixed ? _bond(context) : _listed(context),
            ),
          ),
          if (fixed)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _KeyValueGrid(_contract(context)),
                CntKeyValue(
                  label: 'Saldo líquido estimado',
                  kind: CntKeyValueKind.emphasis,
                  value: CntAmount(asset.netBalanceBrl ?? asset.balanceBrl),
                ),
              ],
            ),
          if (widget.summit)
            PositionSummit(
              asset: asset,
              points: _points,
              transactions: widget.transactions,
              masked: masked,
              rangeShown: widget.rangeShown,
            ),
        ],
      ],
    );
  }

  static Widget _hidden(String value) =>
      CntMaskedValue(value, placeholder: '•••••');

  double get _gross => asset.grossProfitBrl ?? asset.profitBrl;
  double get _grossPct => asset.grossProfitPct ?? asset.profitPct;

  /// O retorno no tempo é outra medida, e pode faltar.
  Widget _return({required bool labelled, TextStyle? style}) {
    final value = asset.observedReturn, note = _returnNote(asset);
    if (value == null) {
      return Text.rich(
        TextSpan(
          text: labelled ? 'Rentabilidade indisponível' : 'Indisponível',
          children: [
            if (note.isNotEmpty)
              TextSpan(
                text: note,
                style: context.cntText.caption.copyWith(
                  color: context.cnt.textSecondary,
                ),
              ),
          ],
        ),
        key: const Key('raiox_twr_profitability'),
      );
    }
    final period = '${labelled ? 'de rentabilidade' : ''}$note'.trim();
    return CntDelta(
      value,
      key: const Key('raiox_twr_profitability'),
      style: style,
      period: period.isEmpty ? null : period,
    );
  }

  List<Widget> _listed(BuildContext context) {
    final profile = asset.effectiveDisplayProfile;
    final usd = asset.currency == CurrencyCode.usd;
    final native = asset.balanceNative, cost = asset.investedNative;
    return [
      CntMetric(
        label: 'Quantidade',
        value: _hidden(CntFormat.quantity(asset.quantity)),
      ),
      CntMetric(
        label: 'Preço médio',
        value: CntAmount(asset.avgPrice, currency: _currencyOf(asset)),
      ),
      CntMetric(
        label: 'Saldo',
        value: CntAmount(asset.balanceBrl),
        caption: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (usd && native != null)
              CntMaskedValue(CntFormat.usd(native), placeholder: 'US\$ •••••'),
            CntMaskedValue(
              'Custo ${CntFormat.brl(asset.investedBrl)}',
              placeholder: 'Custo R\$ •••••',
            ),
            if (usd && cost != null)
              CntMaskedValue(
                'Custo ${CntFormat.usd(cost)}',
                placeholder: 'Custo US\$ •••••',
              ),
          ],
        ),
      ),
      CntMetric(
        term: CntTerm.resultadoSobreCusto,
        value: CntAmount(_gross, signed: true, tone: true),
        change: CntDelta(asset.effectiveVariationPct, period: 'sobre o custo'),
        caption: _return(labelled: true),
      ),
      CntMetric(
        label: '% da carteira',
        value: Text(CntFormat.percent(asset.weightPct, decimals: 1)),
      ),
      CntSummitMetric(_summit, masked: masked),
      if (profile.hasDividends)
        CntMetric(
          label: 'Proventos recebidos',
          value: asset.totalDividendsBrl == null
              ? const Text(CntFormat.missing)
              : CntAmount(asset.totalDividendsBrl),
          caption: asset.yoc12m == null
              ? null
              : Text('YoC ${CntFormat.percent(asset.yoc12m!)}'),
        ),
    ];
  }

  List<Widget> _bond(BuildContext context) => [
    CntMetric(label: 'Saldo bruto', value: CntAmount(asset.balanceBrl)),
    CntMetric(label: 'Valor investido', value: CntAmount(asset.investedBrl)),
    CntMetric(
      label: 'Rentabilidade',
      value: _return(labelled: false, style: context.cntText.kpi),
      caption: CntDelta.money(
        _gross,
        percent: _grossPct,
        period: 'sobre o custo',
      ),
    ),
    CntMetric(
      label: 'Rendimento líquido',
      value: CntAmount(asset.netProfitBrl ?? _gross, signed: true, tone: true),
      caption: CntDelta(asset.netProfitPct ?? _grossPct),
    ),
    CntSummitMetric(_summit, masked: masked),
  ];

  List<CntKeyValue> _contract(BuildContext context) {
    final profile = asset.effectiveDisplayProfile;
    final curve = asset.yieldCurve, tax = asset.estimatedIrRatePct;
    return [
      if (asset.planQuoteMonth case final month?) ...[
        CntKeyValue(
          label: 'Cotas',
          value: _hidden(CntFormat.quantity(asset.quantity)),
        ),
        CntKeyValue(
          label: 'Cota do plano',
          // Preço público do plano: não se oculta.
          value: CntAmount(
            asset.currentPrice > 0 ? asset.currentPrice : null,
            size: CntAmountSize.body,
            decimals: 4,
            masked: false,
          ),
        ),
        CntKeyValue(
          label: 'Competência',
          value: Text(CntFormat.monthKey(month)),
        ),
      ] else if (curve != null) ...[
        CntKeyValue(label: 'Indexador', value: Text(_curveIndex(curve))),
        CntKeyValue(label: 'Taxa contratada', value: Text(_curveRate(curve))),
      ] else if (profile.isFixedIncome)
        CntKeyValue(
          label: 'Taxa contratada',
          value: Text(
            asset.manualBalanceBrl != null
                ? 'Saldo informado à mão'
                : 'Sem curva configurada',
          ),
        ),
      if (profile.isTreasury) ...[
        CntKeyValue(
          label: 'Títulos',
          value: _hidden(CntFormat.quantity(asset.quantity)),
        ),
        CntKeyValue(
          label: 'PU médio',
          value: CntAmount(asset.avgPrice, size: CntAmountSize.body),
        ),
        CntKeyValue(
          label: 'PU atual',
          value: CntAmount(
            asset.currentPrice,
            size: CntAmountSize.body,
            masked: false,
          ),
        ),
      ],
      CntKeyValue(
        label: '% da carteira',
        value: Text(CntFormat.percent(asset.weightPct, decimals: 1)),
      ),
      CntKeyValue(
        label: 'Imposto de renda',
        value: Text(
          tax == null
              ? 'Estimado'
              : tax <= 0
              ? 'Isento'
              : 'Estimado em ${CntFormat.percent(tax, decimals: 1)}',
        ),
      ),
    ];
  }
}

/// Rótulos e valores em quantas colunas couberem, para um não se afastar do
/// outro numa área larga.
class _KeyValueGrid extends StatelessWidget {
  const _KeyValueGrid(this.children);
  final List<CntKeyValue> children;

  @override
  Widget build(BuildContext context) => CntFlowGrid(
    minItemWidth: CntPageScaffold.asideMin,
    rowGap: 0,
    children: [
      for (final child in children)
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: context.cnt.borderFaint)),
          ),
          child: child,
        ),
    ],
  );
}
