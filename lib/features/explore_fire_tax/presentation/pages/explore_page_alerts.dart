part of 'explore_page.dart';

extension _Alerts on _ExploreViewState {
  bool get _invalidPrice => (_alertPrice ?? 0) <= 0;

  void _saveAlert(PriceAlertsState alerts) {
    if (_invalidTicker || _invalidPrice) {
      _updateView(() => _showAlertErrors = true);
      focusInvalidField(_invalidTicker ? _alertTickerFocus : _alertPriceFocus);
      return;
    }
    _updateView(() => _showAlertErrors = false);
    CntHaptics.medium();
    final now = DateTime.now();
    _pendingAlert = 'alert-${now.microsecondsSinceEpoch}';
    context.read<PriceAlertsBloc>().add(
      PriceAlertSaved(
        PriceAlertEntity(
          id: _pendingAlert!,
          ownerId: alerts.ownerId,
          ticker: _alertTickerCtrl.text.trim().toUpperCase(),
          ruleType: _alertRuleType,
          targetValue: _alertPrice!,
          note: '',
          active: true,
          createdAt: now,
          updatedAt: now,
        ),
      ),
    );
  }

  Future<void> _deleteAlert(PriceAlertEntity alert) async {
    final bloc = context.read<PriceAlertsBloc>();
    final confirmed = await showCntDialog<bool>(
      context: context,
      builder: (_) => CntActionDialog(
        icon: LucideIcons.bellOff,
        destructive: true,
        title: 'Excluir alerta de ${alert.ticker}?',
        content: const Text(
          'Você deixará de acompanhar esta condição de preço.',
        ),
        action: 'Excluir alerta',
      ),
    );
    if (confirmed == true && mounted && bloc.state.ownerId == alert.ownerId) {
      bloc.add(PriceAlertDeleted(alert.id));
    }
  }

  Widget _alertForm(ExploreState catalog, PriceAlertsState alerts) {
    void refresh() {
      if (_showAlertErrors) _updateView(() {});
    }

    final fields = [
      _CatalogField(
        label: 'Ativo',
        hint: 'Código ou nome, como ITUB4',
        pool: catalog.allCatalogItems,
        controller: _alertTickerCtrl,
        focusNode: _alertTickerFocus,
        enabled: !alerts.saving,
        error: _showAlertErrors && _invalidTicker
            ? 'Informe um código sem espaços.'
            : null,
        onSelected: (_) {
          refresh();
          _alertPriceFocus.requestFocus();
        },
        onSubmitted: (_) => _alertPriceFocus.requestFocus(),
        emptyAction: 'Usar o código digitado',
        onEmptyAction: (_) => _alertPriceFocus.requestFocus(),
      ),
      CntSelectField<AlertRuleType>(
        label: 'Avisar quando',
        value: _alertRuleType,
        enabled: !alerts.saving,
        options: const {
          AlertRuleType.belowPrice: 'Preço cair para ou abaixo de',
          AlertRuleType.abovePrice: 'Preço subir para ou acima de',
        },
        onChanged: (rule) => _updateView(() => _alertRuleType = rule),
      ),
      CntNumberField(
        label: 'Preço-alvo',
        hint: '30,00',
        value: _alertPrice,
        focusNode: _alertPriceFocus,
        enabled: !alerts.saving,
        error: _showAlertErrors && _invalidPrice
            ? 'Informe um preço maior que zero, como 30,50.'
            : null,
        onChanged: (price) {
          _alertPrice = price;
          refresh();
        },
        onSubmitted: () => _saveAlert(alerts),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final wide =
            box.maxWidth >= MediaQuery.textScalerOf(context).scale(840);
        final submit = CntButton(
          label: 'Criar alerta',
          loading: alerts.saving,
          loadingLabel: 'Salvando…',
          icon: LucideIcons.bellPlus,
          expand: !wide,
          onPressed: () => _saveAlert(alerts),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x4,
                children: [for (final field in fields) Expanded(child: field)],
              )
            else
              for (final field in fields) ...[
                field,
                const SizedBox(height: CntSpace.x1),
              ],
            wide
                ? Align(alignment: Alignment.centerRight, child: submit)
                : submit,
          ],
        );
      },
    );
  }

  Widget _buildAlertsTab(
    BuildContext context,
    ExploreState catalog,
    PriceAlertsState alerts,
  ) {
    final waiting = alerts.loading && alerts.alerts.isEmpty;
    final securities = ExploreListings.unique(catalog.allCatalogItems);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.sectionGap,
      children: [
        CntSectionCard(
          title: 'Criar alerta de preço',
          subtitle: 'O alerta avisa e não executa operações.',
          child: _alertForm(catalog, alerts),
        ),
        // Serve também à falha de salvar e de excluir, com o texto de cada uma.
        if (alerts.errorMessage case final error?)
          CntNotice(
            type: CntNoticeType.error,
            message: error,
            action: CntButton.ghost(
              label: 'Recarregar alertas',
              size: CntControlSize.sm,
              onPressed: () => context.read<PriceAlertsBloc>().add(
                PriceAlertsSubscriptionRequested(
                  ownerId: alerts.ownerId,
                  isAuthenticated: alerts.isAuthenticated,
                ),
              ),
            ),
          ),
        if (alerts.loading && alerts.alerts.isNotEmpty) const CntRefreshMark(),
        if (alerts.loading ||
            alerts.errorMessage == null ||
            alerts.alerts.isNotEmpty)
          CntSectionCard(
            title: 'Seus alertas',
            count: waiting || alerts.evaluated.isEmpty
                ? null
                : alerts.evaluated.length,
            subtitle: waiting
                ? 'Consultando condições de preço…'
                : alerts.triggeredCount > 0
                ? '${CntFormat.plural(alerts.triggeredCount, 'preço atingido', 'preços atingidos')} agora'
                : alerts.evaluated.isEmpty
                ? null
                : 'Nenhum preço atingido no momento',
            child: CntPending(
              loading: waiting,
              label: 'Carregando alertas',
              placeholder: Column(
                children: [
                  for (var i = 0; i < 3; i++)
                    CntDataRow(child: _WaitingAlert()),
                ],
              ),
              child: alerts.evaluated.isEmpty
                  ? const CntEmptyState(
                      kind: CntEmptyKind.unavailable,
                      title: 'Nenhum alerta criado',
                      message:
                          'Crie um alerta acima para acompanhar uma cotação.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, item) in alerts.evaluated.indexed)
                          CntDataRow(
                            key: ValueKey(item.alert.id),
                            divider: i < alerts.evaluated.length - 1,
                            child: _AlertRow(
                              item: item,
                              security:
                                  securities[item.alert.ticker.toUpperCase()],
                              onOpen: () => _openTickerChart(item.alert.ticker),
                              onDelete: () => _deleteAlert(item.alert),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
      ],
    );
  }
}

class _WaitingAlert extends StatelessWidget {
  const _WaitingAlert();

  @override
  Widget build(BuildContext context) => const Row(
    spacing: CntSpace.x3,
    children: [
      SizedBox(width: CntSize.controlSm, child: CntBone(1, CntSize.controlSm)),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x1_5,
          children: [CntBone(.3, CntSpace.x4), CntBone(.7, CntSpace.x3)],
        ),
      ),
      SizedBox(width: CntSpace.x16, child: CntBone(1, CntSpace.x5)),
    ],
  );
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.item,
    required this.security,
    required this.onOpen,
    required this.onDelete,
  });

  final EvaluatedPriceAlert item;

  /// O ativo no catálogo, com a faixa de 52 semanas quando ela já chegou.
  final Security? security;
  final VoidCallback onOpen, onDelete;

  @override
  Widget build(BuildContext context) {
    final alert = item.alert;
    final multiple = alert.ruleType == AlertRuleType.pvpBelow;
    final dollar = security?.assetClass == AssetClass.stocksEua;
    String text(double value) => multiple
        ? CntFormat.multiple(value)
        : dollar
        ? AppFormatters.usd(value)
        : AppFormatters.brl(value);
    final current = item.currentMetricValue;
    final low = security?.low52, high = security?.high52;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        Row(
          spacing: CntSpace.x1,
          children: [
            Expanded(
              child: CntLinkCard(
                flat: true,
                icon: item.isTriggered
                    ? LucideIcons.bellRing
                    : LucideIcons.bell,
                title: alert.ticker,
                subtitle: [
                  '${alert.ruleType.label} ${text(alert.targetValue)}',
                  if (current != null)
                    multiple
                        ? 'P/VP atual ${text(current)}'
                        : 'Preço atual ${text(current)}',
                ].join('\n'),
                value: item.isTriggered
                    ? const CntBadge('Preço atingido', tone: CntTone.positive)
                    : CntBadge(
                        !alert.active
                            ? 'Desligado'
                            : current == null
                            ? 'Sem cotação'
                            : 'Monitorando',
                        variant: CntBadgeVariant.dot,
                      ),
                onTap: onOpen,
              ),
            ),
            CntIconButton(
              icon: LucideIcons.trash2,
              tooltip: 'Excluir alerta de ${alert.ticker}',
              onPressed: onDelete,
            ),
          ],
        ),
        if (!multiple && current != null && low != null && high != null) ...[
          Text('Faixa de 52 semanas', style: context.cntText.caption),
          CntRangeBar(
            value: current,
            min: low,
            max: high,
            minName: 'mínimo de 52 semanas',
            maxName: 'máximo de 52 semanas',
            currency: dollar ? CntCurrency.usd : CntCurrency.brl,
            marks: [CntRangeMark('Alvo', alert.targetValue)],
          ),
        ],
      ],
    );
  }
}
