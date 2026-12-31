part of 'plan_statement_sheet.dart';

/// Desfazer uma migração. Só aparece quando o aparelho conhece uma.
class _RevertCard extends StatelessWidget {
  const _RevertCard();

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<PlanRevertBloc, PlanRevertState>(
    builder: (context, state) => switch (state) {
      PlanRevertUnavailable() => const SizedBox.shrink(),
      PlanReverting() => const _RevertFrame(
        children: [CntProgress(null, label: 'Desfazendo a migração')],
      ),
      PlanReverted(:final receipt) => CntNotice(
        type: CntNoticeType.success,
        title: 'Migração desfeita',
        message: receipt.restored == null || receipt.removed == null
            ? 'As movimentações em reais voltaram à carteira.'
            : '${CntFormat.plural(receipt.restored!, 'movimentação em reais voltou', 'movimentações em reais voltaram')} · ${CntFormat.plural(receipt.removed!, 'movimentação em cotas saiu', 'movimentações em cotas saíram')}',
      ),
      PlanRevertGone(:final failure) => CntNotice(
        type: CntNoticeType.info,
        message: failure.message,
      ),
      PlanRevertAvailable() => _available(context, state),
    },
  );

  Widget _available(BuildContext context, PlanRevertAvailable state) {
    final book = context.select((PortfolioFeed feed) => _book(feed.state));
    final pause = context.importPause;
    return _RevertFrame(
      children: [
        CntReadingWidth(
          child: Text(
            'As movimentações em reais voltam e as que vieram do extrato saem, inclusive os meses gravados depois da migração. As cotas do plano ficam guardadas.',
            style: context.cntText.body.copyWith(
              color: context.cnt.textSecondary,
            ),
          ),
        ),
        if (pause != null)
          CntNotice(
            type: CntNoticeType.info,
            size: CntNoticeSize.sm,
            message: pause,
          )
        else if (state.failure case final failure?)
          CntNotice(
            type: CntNoticeType.warning,
            size: CntNoticeSize.sm,
            message: failure.message,
          ),
        for (final migration in state.migrations)
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.secondary(
              label: state.unconfirmed
                  ? 'Repetir a reversão'
                  : state.migrations.length == 1
                  ? 'Desfazer migração'
                  : 'Desfazer ${migration.ticker}',
              icon: LucideIcons.history,
              // Uma reversão sem resposta se repete sem depender da carteira.
              onPressed: pause == null && (state.unconfirmed || book.ready)
                  ? () => state.unconfirmed
                        ? _send(context, migration)
                        : _confirm(context, migration)
                  : null,
            ),
          ),
      ],
    );
  }

  Future<void> _confirm(BuildContext context, PlanMigration migration) async {
    final confirmed = await showCntDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => CntActionDialog(
        title: 'Desfazer a migração?',
        icon: LucideIcons.history,
        destructive: true,
        content: Text(
          'O plano ${migration.ticker} volta a ser registrado em reais. Os meses gravados pelo extrato depois da migração também saem.',
        ),
        action: 'Desfazer',
        cancelLabel: 'Manter em cotas',
      ),
    );
    if (confirmed == true && context.mounted) _send(context, migration);
  }

  void _send(BuildContext context, PlanMigration migration) {
    final view = context.read<PortfolioFeed>().state;
    final revision = view.snapshot.revision;
    if (revision == null) return;
    context.read<PlanRevertBloc>().add(
      PlanRevertConfirmed(
        ownerId: view.ownerId,
        migration: migration,
        revision: revision,
      ),
    );
  }
}

class _RevertFrame extends StatelessWidget {
  const _RevertFrame({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CntCardSurface(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x3,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Migração para cotas',
            style: context.cntText.sectionTitle,
          ),
        ),
        ...children,
      ],
    ),
  );
}
