part of 'auth_account_button.dart';

extension on PortfolioView {
  bool get _waiting =>
      readInProgress ||
      status == PortfolioLoadStatus.loading ||
      status == PortfolioLoadStatus.refreshing;
  bool get _failed => readFailed || status == PortfolioLoadStatus.failure;
  bool _belongsTo(String? uid) =>
      uid != null && isAuthenticated && ownerId == uid;

  String _status(String? uid) {
    if (uid == null) return 'Conta desconectada';
    if (!_belongsTo(uid) || status == PortfolioLoadStatus.initial) {
      return 'Aguardando carteira';
    }
    if (_waiting) return 'Atualizando…';
    if (_failed) return 'Falha na leitura';
    return switch (transactionStatus) {
      PortfolioTransactionStatus.pending => 'Salvando…',
      PortfolioTransactionStatus.uncertain => 'Confirmação pendente',
      _ => 'Dados carregados',
    };
  }
}

class _ConnectionStatus extends StatelessWidget {
  const _ConnectionStatus({required this.ownerId, required this.alertsOnly});
  final String? ownerId;
  final bool alertsOnly;

  @override
  Widget build(BuildContext context) {
    final health = context.select((ApiHealthCubit cubit) => cubit.state.status);
    final offline = health == HealthLoadStatus.offline;
    final portfolio = context.select((PortfolioFeed bloc) {
      final state = bloc.state;
      final matches = state._belongsTo(ownerId);
      return (
        waiting: matches && state._waiting && state.summary == null,
        failed: matches && state._failed && !state._waiting,
        uncertain:
            matches &&
            state.transactionStatus == PortfolioTransactionStatus.uncertain,
        label: state._status(ownerId),
      );
    });
    final showWallet =
        !alertsOnly ||
        portfolio.failed ||
        portfolio.waiting ||
        portfolio.uncertain;
    final showPlatform =
        !alertsOnly || offline || health == HealthLoadStatus.loading;
    if (!showWallet && !showPlatform) return const SizedBox.shrink();
    final c = context.cnt;
    final t = context.cntText;
    final border = c.highContrast ? c.borderStrong : c.borderSubtle;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: CntRadius.panels,
          border: Border.all(color: border),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showPlatform) ...[
                _StatusLine(
                  label: 'Plataforma',
                  value: Text(
                    offline
                        ? 'Indisponível'
                        : health == HealthLoadStatus.online
                        ? 'Online'
                        : 'Verificando…',
                    style: t.labelSemiBold.copyWith(
                      color: offline
                          ? c.warning
                          : health == HealthLoadStatus.online
                          ? c.positive
                          : c.textSecondary,
                    ),
                  ),
                ),
                if (offline)
                  TextButton(
                    onPressed: context.read<ApiHealthCubit>().checkHealth,
                    child: const Text('Verificar conexão'),
                  ),
              ],
              if (showWallet && showPlatform)
                Divider(height: 22, color: border),
              if (showWallet) ...[
                _StatusLine(
                  label: 'Sua carteira',
                  value: CntPending(
                    loading: portfolio.waiting,
                    label: 'Carregando carteira',
                    placeholder: const CntSkeleton(
                      width: 96,
                      height: 14,
                      radius: 4,
                    ),
                    child: Text(
                      portfolio.label,
                      style: t.labelSemiBold.copyWith(
                        color: portfolio.failed || portfolio.uncertain
                            ? c.warning
                            : c.textPrimary,
                      ),
                    ),
                  ),
                ),
                if (portfolio.failed)
                  TextButton(
                    onPressed: () {
                      final origin = context.read<PortfolioFeed>().state;
                      if (origin._belongsTo(ownerId)) {
                        context.read<PortfolioRefresh>().retry(origin);
                      }
                    },
                    child: const Text('Tentar carregar novamente'),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label, required this.value});
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 4,
    children: [
      Text(label, style: context.cntText.label),
      value,
    ],
  );
}

class _PortfolioTools extends StatelessWidget {
  const _PortfolioTools({required this.auth});
  final AuthState auth;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final profile = auth.session.profile;
    final connected = auth.isAuthenticated && !auth.isForbidden;
    final (blocked, quotes) = context.select((PortfolioFeed bloc) {
      final state = bloc.state;
      final matches = connected && state._belongsTo(profile.ownerId);
      return (
        auth.isBusy ||
            auth.isForbidden ||
            state._waiting ||
            (connected && !matches),
        matches ? state.lastQuotesUpdatedAt : null,
      );
    });
    final origin = context.read<PortfolioFeed>().state;
    final navigator = Navigator.of(context);
    final divider = Divider(
      height: 1,
      indent: 52,
      color: c.highContrast ? c.borderStrong : c.borderSubtle,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        _ToolRow(
          icon: LucideIcons.fileSpreadsheet,
          label: 'Importar e exportar',
          hint: 'Planilhas, CSV e backups em JSON',
          onTap: blocked ? null : () => navigator.pop(_AccountPanel.files),
          opensPanel: true,
        ),
        divider,
        _ToolRow(
          icon: LucideIcons.landmark,
          label: 'Outros ativos',
          hint: 'Previdência, renda fixa e produtos personalizados',
          onTap: blocked ? null : () => navigator.pop(_AccountPanel.products),
          opensPanel: true,
        ),
        divider,
        _ToolRow(
          icon: LucideIcons.refreshCw,
          label: 'Atualizar cotações',
          hint: quotes == null
              ? 'Buscar os preços mais recentes'
              : 'Última atualização · ${CntFormat.dateTimeBr(quotes)}',
          onTap: blocked
              ? null
              : () {
                  context.read<PortfolioRefresh>().requestQuotes();
                  navigator.pop();
                },
        ),
        divider,
        _ToolRow(
          key: const Key('account_recalculate_portfolio_button'),
          icon: LucideIcons.calculator,
          label: 'Recalcular carteira',
          hint: 'Revisar saldos pelo histórico e pelas curvas de renda fixa, sem criar lançamentos.',
          onTap: blocked
              ? null
              : () {
                  context.read<PortfolioMaintenance>().reconcile(origin);
                  navigator.pop();
                },
        ),
        if (connected) ...[
          const SizedBox(height: 14),
          _SyncDetails(auth: auth),
        ],
      ],
    );
  }
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({
    super.key,
    required this.icon,
    required this.label,
    required this.hint,
    required this.onTap,
    this.opensPanel = false,
  });
  final IconData icon;
  final String label, hint;
  final VoidCallback? onTap;
  final bool opensPanel;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Semantics(
      button: true,
      child: CntPressable(
        onTap: onTap,
        pressedScale: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 8,
            vertical: context.cntDensity.compact ? 10 : 14,
          ),
          child: Row(
            spacing: 12,
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  borderRadius: CntRadius.controls,
                  color: onTap == null ? c.elevated : c.primarySoft,
                ),
                child: Icon(
                  icon,
                  size: 17,
                  color: onTap == null ? c.textSecondary : c.primary,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(
                      label,
                      style: t.bodySemiBold.copyWith(
                        color: onTap == null ? c.textSecondary : c.textPrimary,
                      ),
                    ),
                    Text(hint, style: t.label),
                  ],
                ),
              ),
              if (opensPanel)
                Icon(
                  LucideIcons.chevronRight,
                  size: 16,
                  color: c.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SyncDetails extends StatefulWidget {
  const _SyncDetails({required this.auth});
  final AuthState auth;
  @override
  State<_SyncDetails> createState() => _SyncDetailsState();
}

class _SyncDetailsState extends State<_SyncDetails> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final c = context.cnt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: CntPressable(
            onTap: () => setState(() => _open = !_open),
            pressedScale: 1,
            child: Container(
              constraints: const BoxConstraints(minHeight: 46),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: CntRadius.panels,
              ),
              child: Row(
                spacing: 10,
                children: [
                  Icon(LucideIcons.cloud, size: 17, color: c.textSecondary),
                  Expanded(
                    child: Text(
                      'Detalhes da sincronização',
                      style: t.labelSemiBold,
                    ),
                  ),
                  Icon(
                    _open ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 16,
                    color: c.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open) _SyncReadings(auth: widget.auth),
      ],
    );
  }
}

class _SyncReadings extends StatelessWidget {
  const _SyncReadings({required this.auth});
  final AuthState auth;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<PortfolioFeed>().state;
    final data = state.snapshot;
    final t = context.cntText;
    Widget line(String label, String value) => _StatusLine(
      label: label,
      value: Text(value, style: t.labelSemiBold),
    );
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          if (auth.preferenceStatus != 'failed')
            AccountPreferenceStatus(preferenceStatus: auth.preferenceStatus),
          if (auth.lastPreferenceSync != null)
            line(
              'Preferências gravadas',
              CntFormat.dateTimeBr(auth.lastPreferenceSync),
            ),
          if (state._belongsTo(auth.session.profile.ownerId)) ...[
            line('Livro', data.revision?.toString() ?? 'Sem versão'),
            line('Projeção', data.projectionRevision?.toString() ?? 'Pendente'),
            if (data.lastProjectionAt != null)
              line(
                'Projeção atualizada',
                CntFormat.dateTimeBr(data.lastProjectionAt),
              ),
            line(
              'Metas',
              'Revisão ${data.targetRevision}${state.savingTargets
                  ? " · salvando"
                  : state.targetsError != null
                  ? " · falha"
                  : ""}',
            ),
          ],
        ],
      ),
    );
  }
}
