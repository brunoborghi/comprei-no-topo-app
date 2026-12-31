part of 'security_raiox_pane.dart';

Future<void> _openValuationEditor(
  BuildContext context,
  PortfolioAssetEntity asset,
) async {
  final origin = context.read<PortfolioFeed>().state;
  final products = context.read<PortfolioProducts>();
  final treasury = asset.effectiveDisplayProfile.isTreasury;
  final draft = _ValuationDraft(asset, context.settingsNow);
  await showCntRightDrawer<void>(
    context: context,
    title: treasury ? 'Informar saldo' : 'Configurar curva',
    subtitle: asset.ticker,
    useRootNavigator: false,
    unsaved: draft.changed,
    body: _ValuationEditor(draft: draft, treasury: treasury),
    footer: Builder(
      builder: (context) {
        final pause = context.entryPause;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x3,
          children: [
            if (pause != null)
              CntNotice(type: CntNoticeType.info, message: pause),
            CntActionBar(
              secondary: CntButton.quiet(
                label: 'Cancelar',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              primary: CntButton(
                label: 'Salvar e recalcular',
                onPressed: pause != null
                    ? null
                    : () {
                        final rate = draft.rate, balance = draft.balance;
                        products.updateValuation(
                          origin,
                          ticker: asset.ticker,
                          manualBalanceBrl: balance,
                          clearManualBalance: balance == null,
                          yieldCurve: rate != null && !treasury
                              ? YieldCurveConfig(
                                  curveType: draft.curve,
                                  rateValue: rate,
                                  cdiReferencePct: draft.cdi,
                                  ipcaReferencePct: draft.ipca,
                                )
                              : null,
                        );
                        Navigator.of(context).pop();
                      },
              ),
            ),
          ],
        );
      },
    ),
  );
  draft.changed.dispose();
}

/// O que está sendo preenchido, à vista do corpo e do rodapé do painel.
class _ValuationDraft {
  _ValuationDraft(PortfolioAssetEntity asset, RemoteSettings settings)
    : cdi = asset.yieldCurve?.cdiReferencePct ?? settings.cdiFallbackPct,
      ipca = asset.yieldCurve?.ipcaReferencePct ?? settings.ipcaFallbackPct,
      curve = asset.yieldCurve?.curveType ?? YieldCurveType.pctCdi,
      rate = asset.yieldCurve?.rateValue,
      balance = asset.manualBalanceBrl {
    _saved = _values;
  }

  /// As referências da curva: as do ativo ou, sem curva, as da plataforma.
  final double cdi, ipca;
  YieldCurveType curve;
  double? rate, balance;
  late final Object _saved;
  final changed = ValueNotifier(false);

  Object get _values => (curve, rate, balance);
  void edited() => changed.value = _values != _saved;
}

class _ValuationEditor extends StatefulWidget {
  const _ValuationEditor({required this.draft, required this.treasury});

  final _ValuationDraft draft;

  /// O Tesouro é avaliado pelo PU: não tem curva própria.
  final bool treasury;

  @override
  State<_ValuationEditor> createState() => _ValuationEditorState();
}

class _ValuationEditorState extends State<_ValuationEditor> {
  void _edit(VoidCallback change) => setState(() {
    change();
    widget.draft.edited();
  });

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final cdi = draft.curve == YieldCurveType.pctCdi;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Text(
          widget.treasury ? 'Informe o saldo que a corretora mostra.' : 'Informe a taxa contratada ou o saldo que a instituição mostra.',
          style: context.cntText.body.copyWith(
            color: context.cnt.textSecondary,
          ),
        ),
        if (!widget.treasury) ...[
          CntChoiceChips<YieldCurveType>(
            label: 'Tipo de curva',
            options: {
              for (final type in YieldCurveType.values) type: type.label,
            },
            value: draft.curve,
            onChanged: (type) => _edit(() => draft.curve = type),
          ),
          CntNumberField(
            label: 'Taxa da curva',
            kind: CntNumberKind.percent,
            value: draft.rate,
            suffix: cdi ? '% do CDI' : '% ao ano',
            hint: cdi ? '100' : '12,5',
            helper: cdi ? 'Digite 100 para acompanhar todo o CDI.' : null,
            onChanged: (rate) => _edit(() => draft.rate = rate),
          ),
        ],
        CntNumberField(
          label: 'Saldo atual',
          value: draft.balance,
          hint: '0,00',
          optional: true,
          onChanged: (balance) => _edit(() => draft.balance = balance),
        ),
      ],
    );
  }
}
