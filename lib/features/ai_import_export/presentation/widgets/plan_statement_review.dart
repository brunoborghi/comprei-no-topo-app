part of 'plan_statement_sheet.dart';

/// A prévia conferida pela pessoa. Com aviso, a gravação não é oferecida.
class _PlanReview extends StatelessWidget {
  const _PlanReview({required this.state, required this.inset});
  final PlanReviewing state;
  final EdgeInsets inset;

  @override
  Widget build(BuildContext context) {
    final preview = state.preview;
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: inset,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x4,
                children: [
                  const TransferSteps(_steps, 2),
                  Text(
                    state.fileName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.cntText.label,
                  ),
                  if (preview.issues.isNotEmpty)
                    _Issues(preview.issues)
                  else if (!preview.writable)
                    const CntNotice(
                      type: CntNoticeType.warning,
                      message: 'Este extrato não pode ser gravado agora. Escolha outro arquivo ou tente mais tarde.',
                    ),
                  _summary(context, preview),
                  if (state.migrating)
                    if (preview.swap case final swap?) _Swap(swap),
                  if (preview.months.isNotEmpty) ...[
                    _additions(preview),
                    _rows(preview),
                    _months(preview),
                  ],
                  if (state.migrating && preview.canImport) const _BackupCard(),
                ],
              ),
            ),
          ),
          const CntDivider(),
          ConstrainedBox(
            // Com o texto ampliado, o rodapé rola e a prévia continua à vista.
            constraints: BoxConstraints(maxHeight: box.maxHeight * .5),
            child: SingleChildScrollView(
              primary: false,
              padding: inset,
              child: _Footer(state),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _unavailable() => const Text('Indisponível');

  Widget _summary(BuildContext context, PlanStatementPreview preview) {
    final last = preview.last, units = preview.units;
    return CntStatStrip(
      minItemWidth: 150,
      children: [
        CntMetric(
          label: 'Última competência',
          value: last == null
              ? _unavailable()
              : Text(CntFormat.monthKey(last.month)),
        ),
        CntMetric(
          label: 'Perfil',
          value: last == null ? _unavailable() : Text(last.profile),
        ),
        CntMetric(
          label: 'Cotas',
          value: units == null
              ? _unavailable()
              : CntMaskedValue(_unitsText(units), placeholder: '•••••'),
        ),
        CntMetric(
          label: 'Saldo oficial',
          value: preview.balanceBrl == null
              ? _unavailable()
              : CntAmount(preview.balanceBrl),
        ),
      ],
    );
  }

  Widget _additions(PlanStatementPreview preview) {
    final recorded = preview.count(PlanRowStatus.recorded);
    final conflicts = preview.count(PlanRowStatus.conflict);
    return CntSectionCard(
      title: preview.canImport ? 'O que será criado' : 'O que o extrato traz',
      child: CntKeyValueList(
        children: [
          CntKeyValue(
            label: 'Movimentações novas',
            value: Text('${preview.newRows.length}'),
          ),
          CntKeyValue(
            label: 'Aportes novos',
            value: CntAmount(preview.newRowsBrl),
          ),
          if (recorded > 0)
            CntKeyValue(label: 'Já gravadas', value: Text('$recorded')),
          if (conflicts > 0)
            CntKeyValue(label: 'Em conflito', value: Text('$conflicts')),
          CntKeyValue(
            label: 'Cotas mensais no extrato',
            value: Text('${preview.quoteCount}'),
          ),
        ],
      ),
    );
  }

  Widget _rows(PlanStatementPreview preview) => CntDisclosure(
    title: 'Movimentações',
    count: preview.rows.length,
    child: CntPagedList<PlanStatementRow>(
      // Do mais novo para o mais antigo, como no extrato da carteira.
      items: preview.rows.reversed.toList(),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      emptyMessage: 'Nenhuma movimentação neste extrato',
      itemBuilder: (_, row, _) => _PlanRow(row),
    ),
  );

  Widget _months(PlanStatementPreview preview) => CntDisclosure(
    title: 'Competências',
    count: preview.months.length,
    child: CntPagedList<PlanStatementMonth>(
      items: preview.months.reversed.toList(),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, month, _) => CntDataRow(
        child: CntRecord(
          title: Wrap(
            spacing: CntSpace.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(CntFormat.monthKey(month.month)),
              if (!month.reconciled)
                const CntBadge('Não conferido', tone: CntTone.warning),
            ],
          ),
          subtitle: Text('${month.profile} · Cota ${_quoteText(month.quote)}'),
          trailing: CntAmount(month.balanceBrl, size: CntAmountSize.body),
        ),
      ),
    ),
  );
}

/// O plano publica as cotas com quatro casas.
String _unitsText(double units) =>
    CntFormat.quantity((units * 10000).roundToDouble() / 10000);

/// A cota tem quatro casas e é um preço público.
String _quoteText(double quote) => CntFormat.brl(quote, decimals: 4);

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.row);
  final PlanStatementRow row;

  @override
  Widget build(BuildContext context) {
    final quantity = row.quantity;
    return CntDataRow(
      child: CntRecord(
        title: Wrap(
          spacing: CntSpace.x2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(row.type),
            switch (row.status) {
              PlanRowStatus.fresh => CntBadge.status(CntStatus.fresh),
              PlanRowStatus.recorded => const CntBadge('Já gravada'),
              PlanRowStatus.conflict => const CntBadge(
                'Em conflito',
                tone: CntTone.warning,
              ),
            },
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                CntFormat.dateBr(row.date),
                if (row.notes.isNotEmpty) row.notes,
              ].join(' · '),
            ),
            if (quantity != null)
              CntMaskedValue(
                '${_unitsText(quantity)} cotas',
                placeholder: '••••• cotas',
              ),
          ],
        ),
        trailing: CntAmount(row.totalBrl, size: CntAmountSize.body),
      ),
    );
  }
}

/// Um motivo por linha, com o período e o que fazer. Todos bloqueiam.
class _Issues extends StatelessWidget {
  const _Issues(this.issues);
  final List<PlanStatementIssue> issues;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final quiet = t.body.copyWith(color: context.cnt.textSecondary);
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    Widget item(PlanStatementIssue issue) {
      final copy = PlanStatementCopy.issue(issue.code);
      // O texto da API pode citar valores.
      final step =
          copy?.step ??
          (masked || issue.detail.isEmpty
              ? 'O app ainda não conhece este aviso. Atualize o app ou tente com outro arquivo.'
              : issue.detail);
      return MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x1,
          children: [
            Text(
              [
                if (issue.period.isNotEmpty) CntFormat.monthKey(issue.period),
                copy?.title ?? 'Aviso do extrato',
              ].join(' · '),
              style: t.bodyStrong,
            ),
            CntReadingWidth(child: Text(step, style: quiet)),
          ],
        ),
      );
    }

    // Vários lançamentos do mesmo mês podem repetir o aviso.
    final seen = <(String, String)>{};
    final shown = [
      for (final issue in issues)
        if (seen.add((issue.code, issue.period))) issue,
    ];
    return CntCardSurface(
      key: const Key('plan_statement_issues'),
      tone: CntCardTone.inset,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          Row(
            spacing: CntSpace.x2,
            children: [
              const CntIcon(CntIcons.warning, tone: CntTone.warning),
              Expanded(
                child: Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text('O que impede a gravação', style: t.sectionTitle),
                ),
              ),
            ],
          ),
          for (final issue in shown.take(6)) item(issue),
          if (shown.length > 6)
            Text(
              'E mais ${CntFormat.plural(shown.length - 6, 'aviso', 'avisos')}.',
              style: quiet,
            ),
        ],
      ),
    );
  }
}

/// O antes e o depois da migração.
class _Swap extends StatelessWidget {
  const _Swap(this.swap);
  final PlanStatementSwap swap;

  @override
  Widget build(BuildContext context) => CntSectionCard(
    title: 'Antes e depois',
    subtitle: 'As movimentações em reais saem e as do extrato entram, em uma só gravação.',
    child: CntKeyValueList(
      children: [
        CntKeyValue(
          label: 'Movimentações em reais que saem',
          value: Text('${swap.removedCount}'),
        ),
        CntKeyValue(
          label: 'Aportes retirados, até a última competência',
          value: CntAmount(swap.removedBrl),
        ),
        CntKeyValue(
          label: 'Aportes criados pelo extrato',
          value: CntAmount(swap.contributedBrl),
        ),
        if (swap.pending.isNotEmpty) ...[
          CntKeyValue(
            label: 'Aportes que aguardam a cota',
            value: Text('${swap.pending.length}'),
          ),
          CntKeyValue(
            label: 'Mantidos em reais até o próximo extrato',
            value: CntAmount(swap.pendingBrl),
          ),
        ],
      ],
    ),
  );
}

/// A cópia da carteira antes de migrar. Recomendada, não obrigatória.
class _BackupCard extends StatelessWidget {
  const _BackupCard();

  @override
  Widget build(BuildContext context) {
    final export = context.watch<FileExportBloc>().state;
    final book = context.select((PortfolioFeed feed) => _book(feed.state));
    final result = switch (export.status) {
      FileExportStatus.delivered || FileExportStatus.unconfirmed => (
        CntNoticeType.success,
        'Cópia preparada. Confira o arquivo no destino escolhido.',
      ),
      FileExportStatus.failed => (
        CntNoticeType.error,
        export.failure?.message ?? 'Não foi possível exportar a carteira.',
      ),
      FileExportStatus.cancelled => (
        CntNoticeType.info,
        'Exportação cancelada.',
      ),
      _ => null,
    };
    return CntSectionCard(
      title: 'Guarde uma cópia antes',
      subtitle:
          'O arquivo inclui valores pessoais, mesmo quando ocultos na tela.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x3,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.secondary(
              label: 'Exportar carteira',
              icon: CntIcons.download,
              loading: export.busy,
              onPressed: book.ready && !export.busy
                  ? () => context.read<FileExportBloc>().add(
                      PortfolioFileRequested(
                        context.read<PortfolioFeed>().state.snapshot,
                        ExportFormat.jsonBackup,
                      ),
                    )
                  : null,
            ),
          ),
          if (result != null)
            CntNotice(
              type: result.$1,
              size: CntNoticeSize.sm,
              message: result.$2,
            ),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer(this.state);
  final PlanReviewing state;

  @override
  Widget build(BuildContext context) {
    final preview = state.preview;
    final book = context.select((PortfolioFeed feed) => _book(feed.state));
    final exporting = context.select<FileExportBloc, bool>((b) => b.state.busy);
    final bloc = context.read<PlanStatementBloc>();
    final pause = context.importPause;
    final Widget primary;
    if (state.unconfirmed) {
      // O envio anterior ocupa a carteira até se confirmar: não depende dela.
      primary = CntButton(
        label: 'Repetir envio',
        icon: CntIcons.refresh,
        onPressed: pause == null
            ? () => bloc.add(const PlanImportConfirmed())
            : null,
      );
    } else if (preview.canMigrate && !state.migrating) {
      primary = CntButton(
        label: 'Ver prévia da migração',
        onPressed: book.ready && pause == null
            ? () => bloc.add(
                PlanPreviewRequested(
                  revision: context
                      .read<PortfolioFeed>()
                      .state
                      .snapshot
                      .revision!,
                  mode: PlanStatementMode.migrate,
                ),
              )
            : null,
      );
    } else {
      primary = CntButton(
        label: state.migrating ? 'Migrar para cotas' : 'Gravar extrato',
        onPressed:
            preview.canImport && book.ready && !exporting && pause == null
            ? () => _confirm(context)
            : null,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x2,
      children: [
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
          )
        else if (!book.ready)
          CntNotice(
            type: CntNoticeType.warning,
            size: CntNoticeSize.sm,
            message: book.reading
                ? 'Aguarde a atualização da carteira.'
                : 'Atualize a carteira antes de gravar.',
            action: book.reading
                ? null
                : CntButton.ghost(
                    label: 'Atualizar carteira',
                    size: CntControlSize.sm,
                    onPressed: () => _reload(context),
                  ),
          ),
        CntActionBar(
          secondary: state.unconfirmed
              ? CntButton.quiet(
                  label: 'Fechar e conferir',
                  onPressed: () => Navigator.of(context).maybePop(),
                )
              : CntButton.quiet(
                  label: 'Escolher outro arquivo',
                  onPressed: () => bloc.add(const PlanStatementReset()),
                ),
          primary: primary,
        ),
      ],
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final bloc = context.read<PlanStatementBloc>();
    final copied = const {
      FileExportStatus.delivered,
      FileExportStatus.unconfirmed,
    }.contains(context.read<FileExportBloc>().state.status);
    final confirmed = await showCntDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => state.migrating
          ? CntActionDialog(
              title: 'Migrar o plano para cotas?',
              action: 'Migrar',
              cancelLabel: 'Continuar conferindo',
              content: _MigrationSummary(state.preview, copied: copied),
            )
          : CntActionDialog(
              title: 'Gravar o extrato?',
              action: 'Gravar',
              cancelLabel: 'Continuar conferindo',
              content: Text(
                '${CntFormat.plural(state.preview.newRows.length, 'movimentação nova entra', 'movimentações novas entram')} na carteira, com as cotas do plano. Os meses já gravados não mudam.',
              ),
            ),
    );
    // A prévia pode ter vencido com o diálogo aberto.
    if (confirmed == true && context.mounted && bloc.state == state) {
      bloc.add(const PlanImportConfirmed());
    }
  }
}

class _MigrationSummary extends StatelessWidget {
  const _MigrationSummary(this.preview, {required this.copied});
  final PlanStatementPreview preview;
  final bool copied;

  @override
  Widget build(BuildContext context) {
    final swap = preview.swap;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x3,
      children: [
        if (swap != null)
          CntKeyValueList(
            children: [
              CntKeyValue(
                label: 'Movimentações que saem',
                value: Text('${swap.removedCount}'),
              ),
              CntKeyValue(
                label: 'Total retirado',
                value: CntAmount(swap.removedBrl),
              ),
              CntKeyValue(
                label: 'Total criado',
                value: CntAmount(swap.contributedBrl),
              ),
            ],
          ),
        const Text('Você pode desfazer a migração depois, neste aparelho.'),
        if (!copied)
          const CntNotice(
            type: CntNoticeType.info,
            size: CntNoticeSize.sm,
            message: 'Você ainda não exportou a carteira.',
          ),
      ],
    );
  }
}
