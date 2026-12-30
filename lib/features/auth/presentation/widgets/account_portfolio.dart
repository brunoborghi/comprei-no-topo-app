part of 'auth_account_button.dart';

extension on PortfolioView {
  bool get _waiting =>
      readInProgress ||
      status == PortfolioLoadStatus.loading ||
      status == PortfolioLoadStatus.refreshing;
  bool get _failed => readFailed || status == PortfolioLoadStatus.failure;
  bool _belongsTo(String? uid) =>
      uid != null && isAuthenticated && ownerId == uid;

  /// Nulo quando os dados estão carregados.
  (CntNoticeType, String)? _notice(String? uid) {
    if (uid == null) return (CntNoticeType.info, 'Conta desconectada.');
    if (!_belongsTo(uid) || status == PortfolioLoadStatus.initial) {
      return (CntNoticeType.info, 'Aguardando a carteira.');
    }
    if (_waiting) {
      return (
        CntNoticeType.info,
        summary == null ? 'Carregando a carteira…' : 'Atualizando a carteira…',
      );
    }
    if (_failed) {
      return (CntNoticeType.warning, 'Não foi possível carregar a carteira.');
    }
    return switch (transactionStatus) {
      PortfolioTransactionStatus.pending => (CntNoticeType.info, 'Salvando…'),
      PortfolioTransactionStatus.uncertain => (
        CntNoticeType.warning,
        'A última gravação aguarda confirmação.',
      ),
      _ => null,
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
    final (:wallet, :failed, :urgent) = context.select((PortfolioFeed bloc) {
      final state = bloc.state;
      final matches = state._belongsTo(ownerId);
      final wallet = state._notice(ownerId);
      return (
        wallet: wallet,
        failed: matches && state._failed && !state._waiting,
        urgent:
            wallet?.$1 == CntNoticeType.warning ||
            (matches && state._waiting && state.summary == null),
      );
    });
    Widget notice(CntNoticeType type, String message, {Widget? action}) =>
        CntNotice(
          type: type,
          size: CntNoticeSize.sm,
          message: message,
          action: action,
        );
    final notices = [
      if (health == HealthLoadStatus.offline)
        notice(
          CntNoticeType.warning,
          'Plataforma indisponível.',
          action: CntButton.ghost(
            label: 'Verificar conexão',
            size: CntControlSize.sm,
            onPressed: context.read<ApiHealthCubit>().checkHealth,
          ),
        )
      else if (health == HealthLoadStatus.loading ||
          (!alertsOnly && health == HealthLoadStatus.initial))
        notice(CntNoticeType.info, 'Verificando a plataforma…'),
      if (wallet != null && (!alertsOnly || urgent))
        notice(
          wallet.$1,
          wallet.$2,
          action: !failed
              ? null
              : CntButton.ghost(
                  label: 'Tentar de novo',
                  size: CntControlSize.sm,
                  onPressed: () {
                    final origin = context.read<PortfolioFeed>().state;
                    if (origin._belongsTo(ownerId)) {
                      context.read<PortfolioRefresh>().retry(origin);
                    }
                  },
                ),
        ),
    ];
    if (notices.isEmpty) {
      if (alertsOnly) return const SizedBox.shrink();
      notices.add(
        notice(
          CntNoticeType.success,
          'Plataforma online e carteira carregada.',
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: CntSpace.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x2,
        children: notices,
      ),
    );
  }
}

class _PortfolioTools extends StatelessWidget {
  const _PortfolioTools({required this.auth});
  final AuthState auth;

  @override
  Widget build(BuildContext context) {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        CntLinkCard(
          icon: LucideIcons.fileSpreadsheet,
          title: 'Importar e exportar',
          subtitle: 'Planilhas, CSV e backups em JSON',
          enabled: !blocked,
          onTap: () => navigator.pop(AccountPanel.files),
        ),
        CntLinkCard(
          icon: LucideIcons.landmark,
          title: 'Outros ativos',
          subtitle: 'Previdência, renda fixa e produtos personalizados',
          enabled: !blocked,
          onTap: () => navigator.pop(AccountPanel.products),
        ),
        CntLinkCard(
          icon: CntIcons.refresh,
          title: 'Atualizar cotações',
          subtitle: quotes == null
              ? 'Buscar os preços mais recentes'
              : 'Última atualização · ${CntFormat.dateTimeBr(quotes)}',
          enabled: !blocked,
          onTap: () {
            context.read<PortfolioRefresh>().requestQuotes();
            navigator.pop();
          },
        ),
        CntLinkCard(
          key: const Key('account_recalculate_portfolio_button'),
          icon: LucideIcons.calculator,
          title: 'Recalcular carteira',
          subtitle: 'Revisar saldos pelo histórico e pelas curvas de renda fixa, sem criar movimentações.',
          enabled: !blocked,
          onTap: () {
            context.read<PortfolioMaintenance>().reconcile(origin);
            navigator.pop();
          },
        ),
        if (connected)
          CntDisclosure(
            title: 'Detalhes da sincronização',
            child: _SyncReadings(auth: auth),
          ),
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
    CntKeyValue line(String label, String value) =>
        CntKeyValue(label: label, value: Text(value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
        if (auth.preferenceStatus != 'failed')
          AccountPreferenceStatus(preferenceStatus: auth.preferenceStatus),
        CntKeyValueList(
          children: [
            if (auth.lastPreferenceSync != null)
              line(
                'Preferências gravadas',
                CntFormat.dateTimeBr(auth.lastPreferenceSync),
              ),
            if (state._belongsTo(auth.session.profile.ownerId)) ...[
              line(
                'Movimentações',
                data.revision == null
                    ? 'Ainda não sincronizado'
                    : 'Versão ${data.revision}',
              ),
              line(
                'Posições',
                data.projectionRevision == null
                    ? 'Ainda não sincronizado'
                    : 'Versão ${data.projectionRevision}',
              ),
              if (data.lastProjectionAt != null)
                line(
                  'Posições atualizadas',
                  CntFormat.dateTimeBr(data.lastProjectionAt),
                ),
              line(
                'Metas',
                'Versão ${data.targetRevision}${state.savingTargets
                    ? " · salvando"
                    : state.targetsError != null
                    ? " · falha"
                    : ""}',
              ),
            ],
          ],
        ),
      ],
    );
  }
}
