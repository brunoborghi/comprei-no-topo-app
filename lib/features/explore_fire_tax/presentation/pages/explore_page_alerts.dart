part of 'explore_page.dart';

/// O campo quando os três dividiam uma linha de 840.
const _fieldMin = (840 - CntSpace.x4 * 2) / 3;

extension _Alerts on _ExploreViewState {
  bool get _invalidPrice => _alertRuleType.hasTarget && (_alertPrice ?? 0) <= 0;

  void _focusTarget() {
    if (_alertRuleType.hasTarget) _alertPriceFocus.requestFocus();
  }

  /// Preço e variação têm unidades diferentes: o valor digitado não passa de
  /// uma para a outra.
  void _changeRule(AlertRuleType rule) => _updateView(() {
    if (rule.isDayChange != _alertRuleType.isDayChange || !rule.hasTarget) {
      _alertPrice = null;
    }
    _alertRuleType = rule;
    _showAlertErrors = false;
  });

  void _saveAlert(PriceAlertsState alerts) {
    if (alerts.full) return;
    if (_invalidTicker || _invalidPrice) {
      _updateView(() => _showAlertErrors = true);
      focusInvalidField(_invalidTicker ? _alertTickerFocus : _alertPriceFocus);
      return;
    }
    _updateView(() => _showAlertErrors = false);
    final now = DateTime.now();
    _pendingAlert = 'alert-${now.microsecondsSinceEpoch}';
    context.read<PriceAlertsBloc>().add(
      PriceAlertSaved(
        PriceAlertEntity(
          id: _pendingAlert!,
          ownerId: alerts.ownerId,
          ticker: _alertTickerCtrl.text.trim().toUpperCase(),
          ruleType: _alertRuleType,
          targetValue: _alertRuleType.hasTarget ? _alertPrice! : 0,
          note: '',
          active: true,
          createdAt: now,
          updatedAt: now,
        ),
      ),
    );
  }

  void _reactivate(PriceAlertEntity alert) {
    final bloc = context.read<PriceAlertsBloc>();
    if (bloc.state.saving || bloc.state.full) return;
    _pendingAlert = alert.id;
    _reactivating = true;
    bloc.add(
      PriceAlertSaved(alert.copyWith(active: true, updatedAt: DateTime.now())),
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
        content: const Text('Você deixará de acompanhar esta condição.'),
        action: 'Excluir alerta',
      ),
    );
    if (confirmed == true && mounted && bloc.state.ownerId == alert.ownerId) {
      _deletingAlert = alert.id;
      bloc.add(PriceAlertDeleted(alert.id));
    }
  }

  void _reloadAlerts() {
    final alerts = context.read<PriceAlertsBloc>();
    alerts.add(
      PriceAlertsSubscriptionRequested(
        ownerId: alerts.state.ownerId,
        isAuthenticated: alerts.state.isAuthenticated,
      ),
    );
  }

  /// O estado traz um erro só. O que a tela acabou de pedir diz de onde ele veio.
  void _traceAlertError(PriceAlertsState next) => _updateView(() {
    if (next.errorMessage == null) {
      _saveFailed = false;
      _rowFailure = null;
      if (!next.alerts.any((alert) => alert.id == _deletingAlert)) {
        _deletingAlert = null;
      }
    } else if (_deletingAlert != null) {
      _rowFailure = 'O alerta não foi excluído';
      _deletingAlert = null;
    }
  });

  Widget _alertForm(ExploreState catalog, PriceAlertsState alerts) {
    void refresh() {
      if (_showAlertErrors) _updateView(() {});
    }

    final ticker = _CatalogField(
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
        _focusTarget();
      },
      onSubmitted: (_) => _focusTarget(),
      emptyAction: 'Usar o código digitado',
      onEmptyAction: (_) => _focusTarget(),
    );
    final condition = CntSelectField<AlertRuleType>(
      label: 'Avisar quando',
      value: _alertRuleType,
      enabled: !alerts.saving,
      options: const {
        AlertRuleType.belowPrice: 'Preço cair para ou abaixo de',
        AlertRuleType.abovePrice: 'Preço subir para ou acima de',
        AlertRuleType.dayUpPct: 'Alta no dia maior que',
        AlertRuleType.dayDownPct: 'Queda no dia maior que',
        AlertRuleType.dividendAnnounced: 'Provento anunciado',
      },
      onChanged: _changeRule,
    );
    final change = _alertRuleType.isDayChange;
    final price = CntNumberField(
      key: ValueKey(change),
      label: change ? 'Variação no dia' : 'Preço-alvo',
      kind: change ? CntNumberKind.percent : CntNumberKind.money,
      hint: '0,00',
      value: _alertPrice,
      focusNode: _alertPriceFocus,
      enabled: !alerts.saving,
      error: _showAlertErrors && _invalidPrice
          ? change
                ? 'Informe uma variação maior que zero, como 5,0.'
                : 'Informe um preço maior que zero, como 30,50.'
          : null,
      onChanged: (value) {
        _alertPrice = value;
        refresh();
      },
      onSubmitted: () => _saveAlert(alerts),
    );
    return CntReadingWidth(
      child: LayoutBuilder(
        builder: (context, box) {
          // Só a condição e o preço formam um par.
          final target = _alertRuleType.hasTarget;
          final wide =
              CntFlowGrid.columnsFor(
                box.maxWidth,
                minItemWidth: MediaQuery.textScalerOf(context).scale(_fieldMin),
                gap: CntSpace.x4,
              ) >=
              2;
          final submit = CntButton(
            label: 'Criar alerta',
            loading: alerts.saving,
            loadingLabel: 'Salvando…',
            icon: LucideIcons.bellPlus,
            expand: !wide,
            onPressed: alerts.full ? null : () => _saveAlert(alerts),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1,
            children: [
              ticker,
              if (wide && target)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x4,
                  children: [
                    Expanded(child: condition),
                    Expanded(child: price),
                  ],
                )
              else ...[
                condition,
                if (target) price,
              ],
              Text(
                'As cotações são conferidas durante o pregão, com cerca de '
                '15 minutos de atraso.',
                style: context.cntText.caption,
              ),
              if (alerts.full)
                const CntNotice(
                  type: CntNoticeType.info,
                  title:
                      'Limite de ${PriceAlertEntity.maxActive} alertas ativos',
                  message:
                      'Exclua um alerta ativo para criar ou reativar outro.',
                ),
              if (_saveFailed && alerts.errorMessage != null)
                CntNotice(
                  type: CntNoticeType.error,
                  title: 'O alerta não foi salvo',
                  message: alerts.errorMessage!,
                ),
              wide
                  ? Align(alignment: Alignment.centerRight, child: submit)
                  : submit,
            ],
          );
        },
      ),
    );
  }

  Widget _buildAlertsTab(
    BuildContext context,
    ExploreState catalog,
    PriceAlertsState alerts,
  ) {
    final waiting = alerts.loading && alerts.alerts.isEmpty;
    final error = alerts.errorMessage;
    final loadError = _saveFailed || _rowFailure != null ? null : error;
    final securities = ExploreListings.unique(catalog.allCatalogItems);
    final form = CntSectionCard(
      title: 'Criar alerta de preço',
      subtitle: 'O alerta avisa e não executa operações.',
      child: _alertForm(catalog, alerts),
    );
    // O que fala da lista anda com ela.
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.cntDensity.sectionGap,
      children: [
        if (alerts.alerts.isNotEmpty) ?widget.alertsNotice,
        if (loadError != null)
          CntLoadFailure(
            subject: 'os alertas',
            // O erro pode ter vindo de uma visita anterior: vale o texto dele.
            title: loadError.replaceFirst(RegExp(r'\.$'), ''),
            stale: alerts.alerts.isNotEmpty,
            retrying: alerts.loading,
            onRetry: _reloadAlerts,
          ),
        if (alerts.loading && alerts.alerts.isNotEmpty) const CntRefreshMark(),
        if (alerts.loading || loadError == null || alerts.alerts.isNotEmpty)
          CntSectionCard(
            title: 'Seus alertas',
            count: waiting || alerts.alerts.isEmpty
                ? null
                : alerts.alerts.length,
            subtitle: waiting
                ? 'Consultando seus alertas…'
                : alerts.firedCount > 0
                ? CntFormat.plural(
                    alerts.firedCount,
                    'alerta disparado',
                    'alertas disparados',
                  )
                : alerts.alerts.isEmpty
                ? null
                : 'Nenhum alerta disparado',
            child: CntPending(
              loading: waiting,
              label: 'Carregando alertas',
              placeholder: const _AlertGrid(
                children: [_WaitingAlert(), _WaitingAlert(), _WaitingAlert()],
              ),
              child: alerts.alerts.isEmpty
                  ? const CntEmptyState(
                      title: 'Nenhum alerta criado',
                      message:
                          'Crie um alerta acima para acompanhar uma cotação.',
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CntSpace.x3,
                      children: [
                        if (_rowFailure case final title? when error != null)
                          CntNotice(
                            type: CntNoticeType.error,
                            title: title,
                            message: error,
                          ),
                        _AlertGrid(
                          children: [
                            for (final item in alerts.alerts)
                              _AlertRow(
                                key: ValueKey(item.id),
                                alert: item,
                                security: securities[item.ticker.toUpperCase()],
                                onOpen: () => _openTickerChart(item.ticker),
                                onDelete: () => _deleteAlert(item),
                                onReactivate: alerts.saving || alerts.full
                                    ? null
                                    : () => _reactivate(item),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntArrangeInert(
          child: OpeningLine(
            alertsLead(
              total: alerts.alerts.length,
              triggered: alerts.firedCount,
            ),
            loading: waiting,
          ),
        ),
        CntArrangeBlocks(
          surface: _ExploreSubTab.alertas.surface,
          blocks: {ExploreBlock.create: form, ExploreBlock.alerts: list},
        ),
      ],
    );
  }
}

/// Alertas em uma ou duas colunas, sem divisor na última linha.
class _AlertGrid extends StatelessWidget {
  const _AlertGrid({required this.children});
  final List<Widget> children;

  /// A mesma largura em que os cartões do comparador já ficavam em dupla.
  static const _itemMin = 520.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = CntFlowGrid.columnsFor(
        box.maxWidth,
        minItemWidth: MediaQuery.textScalerOf(context).scale(_itemMin),
        maxColumns: 2,
      );
      final last = (children.length - 1) ~/ columns;
      return CntFlowGrid(
        minItemWidth: _itemMin,
        maxColumns: 2,
        rowGap: 0,
        children: [
          for (final (i, child) in children.indexed)
            CntDataRow(
              key: child.key,
              divider: i ~/ columns < last,
              child: child,
            ),
        ],
      );
    },
  );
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
    super.key,
    required this.alert,
    required this.security,
    required this.onOpen,
    required this.onDelete,
    required this.onReactivate,
  });

  final PriceAlertEntity alert;

  /// O ativo no catálogo, com o preço e a faixa de 52 semanas quando chegaram.
  /// Só para leitura: quem confere a condição é o servidor.
  final Security? security;
  final VoidCallback onOpen, onDelete;
  final VoidCallback? onReactivate;

  @override
  Widget build(BuildContext context) {
    final rule = alert.ruleType;
    final multiple = rule == AlertRuleType.pvpBelow;
    final dollar = security?.inDollar ?? false;
    // A condição já diz se é alta ou queda.
    String text(double value) => rule.isDayChange
        ? CntFormat.percent(value.abs())
        : multiple
        ? CntFormat.multiple(value)
        : dollar
        ? CntFormat.usd(value)
        : CntFormat.brl(value);
    final current = security?.metric(
      multiple ? ScreenerMetric.pvp : ScreenerMetric.price,
    );
    final low = security?.low52, high = security?.high52;
    final fired = alert.isFired;
    final firedValue = alert.firedValue;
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
                icon: fired ? LucideIcons.bellRing : LucideIcons.bell,
                title: alert.ticker,
                subtitle: [
                  rule.hasTarget
                      ? '${rule.label} ${text(alert.targetValue)}'
                      : rule.label,
                  if (alert.lastFiredAt case final at?)
                    [
                      '${fired ? 'Disparou' : 'Último disparo'} em ${CntFormat.dateTimeBr(at)}',
                      if (firedValue != null) text(firedValue),
                    ].join(' · '),
                  if (current != null)
                    multiple
                        ? 'P/VP atual ${text(current)}'
                        : 'Preço atual ${dollar ? CntFormat.usd(current) : CntFormat.brl(current)}',
                ].join('\n'),
                value: fired
                    ? const CntBadge('Disparado', tone: CntTone.warning)
                    : CntBadge(
                        alert.active ? 'Monitorando' : 'Desligado',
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
        if (!alert.active)
          Align(
            alignment: Alignment.centerLeft,
            child: CntTooltip(
              message: 'Reativar alerta de ${alert.ticker}',
              child: CntButton.ghost(
                label: 'Reativar',
                icon: LucideIcons.bellPlus,
                size: CntControlSize.sm,
                onPressed: onReactivate,
              ),
            ),
          ),
        if (!multiple &&
            !rule.isDayChange &&
            rule.hasTarget &&
            current != null &&
            low != null &&
            high != null) ...[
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
