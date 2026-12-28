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

/// A posição na carteira. Com valores ocultos os rótulos ficam e os números
/// viram pontos.
class _OwnedPosition extends StatefulWidget {
  const _OwnedPosition(
    this.asset, {
    required this.masked,
    required this.report,
    required this.transactions,
    required this.rangeShown,
  });
  final PortfolioAssetEntity asset;
  final bool masked, rangeShown;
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
            message: masked
                ? 'Posição oculta pelo modo de privacidade.'
                : [
                    'Quantidade: ${CntFormat.quantity(asset.quantity)}',
                    if (asset.referenceBrl case final value?)
                      asset.lacksValuation
                          ? 'Custo: ${CntFormat.brl(value)}'
                          : 'Saldo: ${CntFormat.brl(value)}',
                    if (asset.profitabilityPct case final result?)
                      'Rentabilidade: ${CntFormat.percent(result, showPlusSign: true)}',
                  ].join(' · '),
          )
        else ...[
          LayoutBuilder(
            // Colunas estreitas abreviam o saldo no painel largo. No celular,
            // duas colunas ainda cabem com os valores inteiros.
            builder: (context, box) => CntStatStrip(
              minItemWidth: fixed || box.maxWidth > 400 ? 240 : 136,
              children: fixed ? _bond(context) : _listed(context),
            ),
          ),
          if (fixed) CntKeyValueList(children: _contract(context)),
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
    final value = asset.observedReturn;
    if (value == null) {
      return Text(
        labelled ? 'Rentabilidade indisponível' : 'Indisponível',
        key: const Key('raiox_twr_profitability'),
      );
    }
    return CntDelta(
      value,
      key: const Key('raiox_twr_profitability'),
      private: true,
      style: style,
      period: labelled ? 'de rentabilidade' : null,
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
        label: 'Resultado',
        value: CntAmount(_gross, signed: true, tone: true),
        change: CntDelta(
          asset.effectiveVariationPct,
          private: true,
          period: 'sobre o custo',
        ),
        caption: _return(labelled: true),
      ),
      CntMetric(
        label: 'Peso na carteira',
        value: _hidden(CntFormat.percent(asset.weightPct, decimals: 1)),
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
              : CntMaskedValue(
                  '${CntFormat.percent(asset.yoc12m!)} sobre o custo em 12 meses',
                  placeholder: '••••• sobre o custo em 12 meses',
                  maxLines: null,
                ),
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
      caption: CntDelta(asset.netProfitPct ?? _grossPct, private: true),
    ),
    CntSummitMetric(_summit, masked: masked),
  ];

  List<CntKeyValue> _contract(BuildContext context) {
    final profile = asset.effectiveDisplayProfile;
    final curve = asset.yieldCurve, tax = asset.estimatedIrRatePct;
    return [
      if (curve != null) ...[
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
        label: 'Peso na carteira',
        value: _hidden(CntFormat.percent(asset.weightPct, decimals: 1)),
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
      CntKeyValue(
        label: 'Saldo líquido estimado',
        kind: CntKeyValueKind.emphasis,
        value: CntAmount(asset.netBalanceBrl ?? asset.balanceBrl),
      ),
    ];
  }
}
