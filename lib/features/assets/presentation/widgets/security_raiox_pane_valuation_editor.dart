part of 'security_raiox_pane.dart';

Future<void> _openValuationEditor(
  BuildContext context,
  PortfolioAssetEntity asset,
) {
  final origin = context.read<PortfolioFeed>().state;
  final products = context.read<PortfolioProducts>();
  return showCntRightDrawer<void>(
    context: context,
    title: 'Curva ou saldo · ${asset.ticker}',
    useRootNavigator: false,
    body: _ValuationEditor(
      asset: asset,
      onSave: (selectedCurve, parsedRate, parsedBal) {
        final hasManualBal = parsedBal != null;
        products.updateValuation(
          origin,
          ticker: asset.ticker,
          manualBalanceBrl: hasManualBal ? parsedBal : null,
          clearManualBalance: !hasManualBal,
          yieldCurve:
              parsedRate != null &&
                  parsedRate >= 0 &&
                  !asset.effectiveDisplayProfile.isTreasury
              ? YieldCurveConfig(
                  curveType: selectedCurve,
                  rateValue: parsedRate,
                )
              : null,
        );
      },
    ),
  );
}

class _ValuationEditor extends StatefulWidget {
  const _ValuationEditor({required this.asset, required this.onSave});

  final PortfolioAssetEntity asset;
  final void Function(YieldCurveType curve, double? rate, double? balance)
  onSave;

  @override
  State<_ValuationEditor> createState() => _ValuationEditorState();
}

class _ValuationEditorState extends State<_ValuationEditor> {
  late YieldCurveType selectedCurve =
      widget.asset.yieldCurve?.curveType ?? YieldCurveType.pctCdi;
  final rateFocus = FocusNode();
  final balanceFocus = FocusNode();
  bool attempted = false;
  late final rateCtrl = TextEditingController(
    text: widget.asset.yieldCurve != null
        ? widget.asset.yieldCurve!.rateValue
              .toStringAsFixed(2)
              .replaceAll('.', ',')
        : '',
  );
  late final balanceCtrl = TextEditingController(
    text: widget.asset.manualBalanceBrl != null
        ? widget.asset.manualBalanceBrl!.toStringAsFixed(2).replaceAll('.', ',')
        : '',
  );

  @override
  void dispose() {
    rateFocus.dispose();
    balanceFocus.dispose();
    rateCtrl.dispose();
    balanceCtrl.dispose();
    super.dispose();
  }

  double? parse(String raw) =>
      double.tryParse(raw.trim().replaceAll('.', '').replaceAll(',', '.'));
  bool invalid(String raw) {
    final value = parse(raw);
    return raw.trim().isNotEmpty &&
        (value == null || !value.isFinite || value < 0);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Configure a curva anual contratada ou informe o saldo atual real (útil para Previdência e Renda Fixa).',
          style: t.micro.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final ct in YieldCurveType.values)
              CntPressable(
                borderRadius: CntRadius.panels,
                onTap: () => setState(() => selectedCurve = ct),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selectedCurve == ct ? c.primarySoft : c.surface,
                    borderRadius: CntRadius.panels,
                    border: Border.all(
                      color: selectedCurve == ct ? c.primary : c.borderSubtle,
                    ),
                  ),
                  child: Text(
                    ct.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: selectedCurve == ct ? c.primary : c.textSecondary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        CntFieldWell(
          label: 'Taxa da curva',
          suffixText: selectedCurve == YieldCurveType.pctCdi
              ? '% CDI'
              : '% a.a.',
          helperText: selectedCurve == YieldCurveType.pctCdi
              ? 'Digite 100 para acompanhar 100% do CDI.'
              : 'Use vírgula para separar os decimais.',
          errorText: attempted && invalid(rateCtrl.text)
              ? 'Informe uma taxa igual ou maior que zero.'
              : null,
          child: TextField(
            controller: rateCtrl,
            focusNode: rateFocus,
            textInputAction: TextInputAction.next,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: t.tableValue,
            onChanged: (_) {
              if (attempted) setState(() {});
            },
            decoration: CntFieldWell.innerDecoration(
              context,
              hintText: selectedCurve == YieldCurveType.pctCdi ? '100' : '12,5',
            ),
          ),
        ),
        const SizedBox(height: 14),
        CntFieldWell(
          label: 'Saldo atual manual',
          prefixText: r'R$',
          hint: 'Opcional',
          errorText: attempted && invalid(balanceCtrl.text)
              ? 'Informe um saldo igual ou maior que zero.'
              : null,
          child: TextField(
            controller: balanceCtrl,
            focusNode: balanceFocus,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) {
              if (attempted) setState(() {});
            },
            style: t.tableValue,
            decoration: CntFieldWell.innerDecoration(context, hintText: '0,00'),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            if (invalid(rateCtrl.text) || invalid(balanceCtrl.text)) {
              setState(() => attempted = true);
              focusInvalidField(
                invalid(rateCtrl.text) ? rateFocus : balanceFocus,
              );
              return;
            }
            final parsedRate = parse(rateCtrl.text);
            final parsedBal = parse(balanceCtrl.text);
            widget.onSave(selectedCurve, parsedRate, parsedBal);
            Navigator.of(context).pop();
          },
          icon: const Icon(LucideIcons.check, size: 16),
          label: const Text('Salvar e recalcular'),
        ),
      ],
    );
  }
}
