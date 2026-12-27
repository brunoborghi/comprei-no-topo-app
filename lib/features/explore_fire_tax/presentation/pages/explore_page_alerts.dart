part of 'explore_page.dart';

extension _Alerts on _ExploreViewState {
  Widget _buildAlertsTab(BuildContext context, PriceAlertsState alertsState) {
    final c = context.cnt;
    final t = context.cntText;
    final bloc = context.read<PriceAlertsBloc>();
    final waitingForAlerts = alertsState.loading && alertsState.alerts.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CntSectionCard(
          embedded: true,
          title: 'Criar alerta de preço',
          subtitle: 'Informe o ticker, a condição e o preço-alvo. O alerta não executa operações.',
          child: LayoutBuilder(
            builder: (ctx, box) {
              final isCompact =
                  box.maxWidth < MediaQuery.textScalerOf(context).scale(810);
              final tickerField = SizedBox(
                width: isCompact ? double.infinity : 170,
                child: CntFieldWell(
                  label: 'Ticker',
                  enabled: !alertsState.saving,
                  errorText: _showAlertErrors && _invalidTicker
                      ? 'Informe um ticker sem espaços.'
                      : null,
                  child: TextField(
                    focusNode: _alertTickerFocus,
                    textInputAction: TextInputAction.next,
                    controller: _alertTickerCtrl,
                    onChanged: (_) {
                      if (_showAlertErrors) _updateView(() {});
                    },
                    enabled: !alertsState.saving,
                    textCapitalization: TextCapitalization.characters,
                    style: t.bodySemiBold,
                    decoration: CntFieldWell.innerDecoration(
                      context,
                      hintText: 'Ex.: ITUB4',
                    ),
                  ),
                ),
              );
              final ruleField = SizedBox(
                width: isCompact ? double.infinity : 250,
                child: CntFieldWell(
                  label: 'Condição do gatilho',
                  padding: EdgeInsets.zero,
                  child: CntDropdown<AlertRuleType>(
                    value: _alertRuleType,
                    items: const [
                      DropdownMenuItem(
                        value: AlertRuleType.belowPrice,
                        child: Text('Preço cair para ou abaixo de'),
                      ),
                      DropdownMenuItem(
                        value: AlertRuleType.abovePrice,
                        child: Text('Preço subir para ou acima de'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        CntHaptics.selection();
                        _updateView(() => _alertRuleType = v);
                      }
                    },
                  ),
                ),
              );
              final priceField = SizedBox(
                width: isCompact ? double.infinity : 200,
                child: CntFieldWell(
                  label: 'Preço-alvo',
                  enabled: !alertsState.saving,
                  errorText:
                      _showAlertErrors &&
                          (parseContribution(_alertPriceCtrl.text.trim()) ??
                                  0) <=
                              0
                      ? 'Informe um preço maior que zero, como 30,50.'
                      : null,
                  prefixText: 'R\$',
                  child: TextField(
                    controller: _alertPriceCtrl,
                    focusNode: _alertPriceFocus,
                    onChanged: (_) {
                      if (_showAlertErrors) _updateView(() {});
                    },
                    enabled: !alertsState.saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    style: t.tableValue,
                    decoration: CntFieldWell.innerDecoration(
                      context,
                      hintText: '30,00',
                    ),
                  ),
                ),
              );
              final submitBtn = FilledButton.icon(
                onPressed: alertsState.saving
                    ? null
                    : () {
                        final ticker = _alertTickerCtrl.text
                            .trim()
                            .toUpperCase();
                        final target = parseContribution(
                          _alertPriceCtrl.text.trim(),
                        );
                        if (_invalidTicker || target == null || target <= 0) {
                          _updateView(() => _showAlertErrors = true);
                          focusInvalidField(
                            _invalidTicker
                                ? _alertTickerFocus
                                : _alertPriceFocus,
                          );
                          return;
                        }
                        _updateView(() => _showAlertErrors = false);
                        CntHaptics.medium();
                        final now = DateTime.now();
                        _pendingAlert = 'alert-${now.microsecondsSinceEpoch}';
                        bloc.add(
                          PriceAlertSaved(
                            PriceAlertEntity(
                              id: _pendingAlert!,
                              ownerId: alertsState.ownerId,
                              ticker: ticker,
                              ruleType: _alertRuleType,
                              targetValue: target,
                              note: '',
                              active: true,
                              createdAt: now,
                              updatedAt: now,
                            ),
                          ),
                        );
                      },
                icon: const Icon(LucideIcons.bellPlus, size: 15),
                label: Text(alertsState.saving ? 'Salvando…' : 'Criar alerta'),
              );
              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    tickerField,
                    const SizedBox(height: 12),
                    ruleField,
                    const SizedBox(height: 12),
                    priceField,
                    const SizedBox(height: 14),
                    submitBtn,
                  ],
                );
              }
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  tickerField,
                  ruleField,
                  priceField,
                  Padding(
                    padding: EdgeInsets.only(
                      top: MediaQuery.textScalerOf(context).scale(26),
                    ),
                    child: submitBtn,
                  ),
                ],
              );
            },
          ),
        ),
        if (alertsState.errorMessage != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(alertsState.errorMessage!),
              TextButton(
                onPressed: () => bloc.add(
                  PriceAlertsSubscriptionRequested(
                    ownerId: alertsState.ownerId,
                    isAuthenticated: alertsState.isAuthenticated,
                  ),
                ),
                child: const Text('Recarregar alertas'),
              ),
            ],
          ),
        const SizedBox(height: 16),
        if (alertsState.loading && alertsState.alerts.isNotEmpty)
          const CntRefreshMark(),
        if (alertsState.loading ||
            alertsState.errorMessage == null ||
            alertsState.alerts.isNotEmpty)
          CntSectionCard(
            embedded: true,
            title: waitingForAlerts
                ? 'Alertas Monitorados'
                : 'Alertas Monitorados (${alertsState.evaluated.length})',
            subtitle: waitingForAlerts
                ? 'Consultando condições de preço…'
                : alertsState.triggeredCount > 0
                ? '${CntFormat.plural(alertsState.triggeredCount, 'gatilho atingido', 'gatilhos atingidos')} agora'
                : 'Nenhum gatilho disparado no momento',
            child: waitingForAlerts
                ? CntAreaSkeleton.custom(
                    label: 'Carregando alertas',
                    child: Column(
                      children: [
                        for (var i = 0; i < 3; i++)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                SizedBox(width: 34, child: CntBone(1, 34)),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CntBone(.3, 14),
                                      SizedBox(height: 6),
                                      CntBone(.7, 12),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 64, child: CntBone(1, 32)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  )
                : alertsState.evaluated.isEmpty
                ? Text(
                    'Crie um alerta acima para acompanhar uma cotação.',
                    style: t.label,
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: alertsState.evaluated.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 16, color: c.borderSubtle),
                    itemBuilder: (_, i) {
                      final ev = alertsState.evaluated[i];
                      final alert = ev.alert;
                      return Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: ev.isTriggered
                                  ? c.positiveSoft
                                  : c.elevated,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              LucideIcons.bellRing,
                              size: 16,
                              color: ev.isTriggered
                                  ? c.positive
                                  : c.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${alert.ticker} · ${alert.ruleType.label} ${AppFormatters.brl(alert.targetValue)}',
                                  style: t.bodySemiBold,
                                ),
                                Text(
                                  ev.isTriggered
                                      ? 'Gatilho atingido!'
                                      : 'Monitorando ativamente',
                                  style: t.micro.copyWith(
                                    color: ev.isTriggered
                                        ? c.positive
                                        : c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Excluir alerta',
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => CntActionDialog(
                                  icon: LucideIcons.bellOff,
                                  destructive: true,
                                  title: 'Excluir alerta de ${alert.ticker}?',
                                  content: const Text(
                                    'Você deixará de acompanhar esta condição de preço.',
                                  ),
                                  primary: FilledButton.icon(
                                    style: CntActionStyles.of(
                                      ctx,
                                      CntActionKind.danger,
                                    ),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    icon: const Icon(LucideIcons.trash2),
                                    label: const Text('Excluir alerta'),
                                  ),
                                ),
                              );
                              if (confirmed == true &&
                                  mounted &&
                                  bloc.state.ownerId == alert.ownerId) {
                                bloc.add(PriceAlertDeleted(alert.id));
                              }
                            },
                            icon: Icon(
                              LucideIcons.trash2,
                              size: 16,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
      ],
    );
  }
}
