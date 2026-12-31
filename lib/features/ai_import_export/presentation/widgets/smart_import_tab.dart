part of 'smart_import_export_sheet.dart';

class _SmartImportTab extends StatefulWidget {
  const _SmartImportTab({required this.inset});
  final EdgeInsets inset;

  @override
  State<_SmartImportTab> createState() => _SmartImportTabState();
}

class _SmartImportTabState extends State<_SmartImportTab>
    with AutomaticKeepAliveClientMixin {
  static const _extensions = ['.csv', '.xlsx', '.json'];

  bool _sample = false;

  /// A pessoa mudou a ação de alguma linha.
  bool _edited = false;
  bool _asking = false;

  /// A onda do ponto de chegada, na conclusão que acabou de acontecer.
  bool _celebrate = false;
  String? _dropError;

  @override
  bool get wantKeepAlive => true;

  SmartImportBloc get _bloc => context.read<SmartImportBloc>();

  void _reset() => _bloc.add(const SmartImportReset());

  void _pick([DroppedFile? file]) {
    if (file != null && !_extensions.any(file.name.toLowerCase().endsWith)) {
      setState(
        () => _dropError =
            'Este formato não é aceito. Use um arquivo CSV, XLSX ou JSON.',
      );
      return;
    }
    setState(() {
      _sample = false;
      _dropError = null;
    });
    // Nem todo navegador avisa que o seletor foi fechado. Um novo pedido
    // substitui o anterior.
    if (_bloc.state is SmartImportSelecting) _reset();
    final origin = context.read<PortfolioFeed>().state;
    _bloc.add(
      SmartImportPickRequested(
        origin.ownerId,
        origin.snapshot,
        dropped: file == null
            ? null
            : ImportSource(file.name, () => Stream.fromFuture(file.read())),
      ),
    );
  }

  /// Um fluxo por vez: o extrato abre no lugar desta janela.
  void _openPlanStatement() {
    final navigator = Navigator.of(context);
    _reset();
    navigator.pop();
    PlanStatementSheet.show(navigator.context);
  }

  Future<void> _askToDiscard() async {
    if (_asking) return;
    _asking = true;
    final discard = await showCntDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const CntActionDialog(
        title: 'Descartar a revisão?',
        icon: CntIcons.warning,
        destructive: true,
        content: Text('As escolhas feitas nas linhas não serão guardadas.'),
        action: 'Descartar',
        cancelLabel: 'Continuar revisando',
      ),
    );
    _asking = false;
    if (discard == true &&
        mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final origin = context.read<PortfolioFeed>().state;
    return BlocConsumer<SmartImportBloc, SmartImportState>(
      listener: (context, state) {
        if (state is! SmartImportReviewingProposal && _edited) {
          setState(() => _edited = false);
        }
        if (state is SmartImportCompleted) {
          _celebrate = _firstTime(state, origin.ownerId);
          if (state.batch != null) CntHaptics.medium();
        }
        if (state is SmartImportError) CntHaptics.heavy();
        if (state is SmartImportCompleted ||
            (state is SmartImportError && state.refresh)) {
          context.read<PortfolioRefresh>().reloadAfterImport(origin);
        }
      },
      builder: (context, state) => PopScope(
        canPop: state is! SmartImportApplyingBatch && !_edited,
        onPopInvokedWithResult: (popped, _) {
          if (!popped && state is SmartImportReviewingProposal) {
            _askToDiscard();
          }
        },
        child: state is SmartImportReviewingProposal && state.rows.isNotEmpty
            ? _ImportReview(
                inset: widget.inset,
                state: state,
                sample: _sample,
                onReset: _reset,
                onEdited: () {
                  if (!_edited) setState(() => _edited = true);
                },
              )
            : SingleChildScrollView(
                padding: widget.inset,
                child: _stage(state),
              ),
      ),
    );
  }

  /// Um dos quatro momentos: uma vez por arquivo enviado neste aparelho.
  bool _firstTime(SmartImportCompleted state, String owner) {
    final preferences = ScreenFactory.devicePreferences();
    if (preferences == null ||
        state.batch == null ||
        state.importedCount == 0) {
      return false;
    }
    final event = 'importacao/$owner/${state.batch}';
    if (preferences.momentSeen(event)) return false;
    unawaited(preferences.markMomentSeen(event));
    return true;
  }

  Widget _stage(SmartImportState state) {
    final cancel = CntButton.ghost(
      label: 'Cancelar importação',
      onPressed: _reset,
    );
    Widget column(int step, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [TransferSteps(_steps, step), ...children],
    );
    return switch (state) {
      SmartImportIdle() || SmartImportSelecting() => column(0, [
        _choose(selecting: state is SmartImportSelecting, cancel: cancel),
      ]),
      SmartImportReadingFile(:final fileName) => column(1, [
        _Reading(fileName, 'Lendo o arquivo neste aparelho', cancel),
      ]),
      SmartImportAnalyzingWithAi(:final fileName) => column(1, [
        _Reading(fileName, 'Identificando as colunas com IA', cancel),
      ]),
      SmartImportApplyingBatch() => column(3, [_writing(state)]),
      SmartImportReviewingProposal() => CntEmptyState(
        kind: CntEmptyKind.unavailable,
        title: 'Nenhuma movimentação encontrada',
        message: 'Confira as colunas do arquivo ou escolha outro.',
        actionLabel: 'Escolher outro arquivo',
        onAction: _reset,
      ),
      SmartImportCompleted(:final importedCount, :final ignoredCount) => Column(
        children: [
          CntStateLayout(
            size: CntStateSize.section,
            icon: CntIcons.success,
            art: CntMomentArt(size: CntPinArtSize.inline, play: _celebrate),
            title: 'Importação concluída',
            message: '$importedCount importados · $ignoredCount ignorados',
          ),
          CntButton.secondary(
            label: 'Fechar',
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      SmartImportAiFailed() when !context.settings.aiEnabled => Column(
        children: [
          CntEmptyState(
            kind: CntEmptyKind.unavailable,
            title: PlatformCopy.aiOff,
            message: 'O app ainda pode ler as colunas neste aparelho.',
            actionLabel: 'Importar sem IA',
            onAction: _readLocally,
          ),
          cancel,
        ],
      ),
      SmartImportAiFailed(:final errorMessage) => Column(
        children: [
          CntLoadFailure(
            subject: 'o arquivo',
            title: 'Não foi possível ler o arquivo com IA',
            cause: errorMessage,
            onRetry: () => _bloc.add(
              SmartImportRetryAiRequested(
                existingSnapshot: context.read<PortfolioFeed>().state.snapshot,
              ),
            ),
            secondary: CntButton(
              label: 'Importar sem IA',
              onPressed: _readLocally,
            ),
          ),
          cancel,
        ],
      ),
      SmartImportError(:final message) => CntLoadFailure(
        subject: 'o arquivo',
        title: 'A importação não foi concluída',
        cause: message,
        onRetry: _reset,
      ),
    };
  }

  void _readLocally() => _bloc.add(
    SmartImportFallbackLocalRequested(
      existingSnapshot: context.read<PortfolioFeed>().state.snapshot,
    ),
  );

  Widget _choose({required bool selecting, required Widget cancel}) {
    final pause = context.importPause;
    final quiet = context.cntText.body.copyWith(
      color: context.cnt.textSecondary,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Text(
          'Você revisa as movimentações antes de confirmar. Nada é gravado ao escolher o arquivo.',
          style: quiet,
        ),
        if (pause != null) CntNotice(type: CntNoticeType.info, message: pause),
        CntFileDrop(
          formats: 'CSV, XLSX ou JSON',
          status: _dropError == null
              ? const CntFileIdle()
              : CntFileFailed(_dropError!),
          onPick: pause == null ? _pick : null,
          onDrop: _pick,
        ),
        if (selecting)
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x3,
            children: [
              Semantics(
                liveRegion: true,
                child: Text('Abrindo o seletor…', style: quiet),
              ),
              cancel,
            ],
          ),
        CntReadingWidth(
          child: Text(
            context.settings.aiEnabled
                ? 'Backups do app e extratos reconhecidos são lidos neste aparelho. Nos demais, a IA recebe até 40 cabeçalhos e a contagem de linhas de até 8 abas. Os valores não saem do aparelho.'
                : 'Os arquivos são lidos neste aparelho. Os valores não saem dele.',
            style: context.cntText.caption,
          ),
        ),
        if (!TransferExamples.enabled && pause == null)
          CntLinkCard(
            key: const Key('open_plan_statement'),
            icon: LucideIcons.fileText,
            title: 'Extrato da previdência',
            subtitle: 'PDF do portal do plano, com cotas oficiais',
            onTap: _openPlanStatement,
          ),
        if (TransferExamples.enabled)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: CntSpace.x2,
            children: [
              Text('Simulação local · sem gravação', style: quiet),
              for (final name in TransferExamples.names)
                CntButton.ghost(
                  label: name,
                  onPressed: () {
                    setState(() => _sample = true);
                    _bloc.add(
                      SmartImportFileSelected(
                        fileName: name,
                        bytes: TransferExamples.bytes(name),
                        existingSnapshot: const PortfolioSnapshot(),
                      ),
                    );
                  },
                ),
            ],
          ),
      ],
    );
  }

  Widget _writing(SmartImportApplyingBatch state) {
    final SmartImportApplyingBatch(:currentChunk, :totalChunks) = state;
    final label = totalChunks > 1
        ? 'Gravando parte $currentChunk de $totalChunks'
        : 'Gravando';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [
        Semantics(
          liveRegion: true,
          child: CntProgress(
            totalChunks > 1 ? (currentChunk - 1) / totalChunks : null,
            label: label,
            detail: Text('${state.totalRows} registros'),
          ),
        ),
        if (currentChunk < totalChunks)
          Align(
            alignment: Alignment.centerLeft,
            child: CntButton.secondary(
              label: 'Parar após esta parte',
              onPressed: () => _bloc.add(const SmartImportStopRequested()),
            ),
          ),
      ],
    );
  }
}

const _steps = ['Arquivo', 'Leitura', 'Revisão', 'Gravação'];

class _Reading extends StatelessWidget {
  const _Reading(this.fileName, this.doing, this.cancel);
  final String fileName, doing;
  final Widget cancel;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x4,
    children: [
      Semantics(
        liveRegion: true,
        child: CntProgress(
          null,
          label: doing,
          detail: Text(fileName, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ),
      Align(alignment: Alignment.centerLeft, child: cancel),
      Column(children: [for (var i = 0; i < 3; i++) const ImportReviewRow()]),
    ],
  );
}

extension on ImportMatchStatus {
  /// No plural, para a contagem e o filtro.
  String get plural => switch (this) {
    ImportMatchStatus.novo => 'Novos',
    ImportMatchStatus.duplicado => 'Repetidos',
    ImportMatchStatus.conflito => 'Com problema',
  };

  CntBadge get badge => switch (this) {
    ImportMatchStatus.novo => CntBadge.status(CntStatus.fresh),
    ImportMatchStatus.duplicado => const CntBadge('Repetido'),
    ImportMatchStatus.conflito => const CntBadge(
      'Com problema',
      tone: CntTone.warning,
    ),
  };
}

enum _ReviewFilter {
  all,
  novo(ImportMatchStatus.novo),
  duplicado(ImportMatchStatus.duplicado),
  conflito(ImportMatchStatus.conflito);

  const _ReviewFilter([this.status]);
  final ImportMatchStatus? status;
}

class _ImportReview extends StatefulWidget {
  const _ImportReview({
    required this.inset,
    required this.state,
    required this.sample,
    required this.onReset,
    required this.onEdited,
  });
  final EdgeInsets inset;
  final SmartImportReviewingProposal state;
  final bool sample;
  final VoidCallback onReset, onEdited;

  @override
  State<_ImportReview> createState() => _ImportReviewState();
}

class _ImportReviewState extends State<_ImportReview> {
  _ReviewFilter _filter = _ReviewFilter.all;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final t = context.cntText;
    final portfolio = context.select(
      (PortfolioFeed b) => (
        readInProgress: b.state.readInProgress,
        readFailed: b.state.readFailed,
        transactionStatus: b.state.transactionStatus,
      ),
    );
    final pause = context.importPause;
    final blocked =
        portfolio.readInProgress ||
        portfolio.readFailed ||
        portfolio.transactionStatus == PortfolioTransactionStatus.pending ||
        portfolio.transactionStatus == PortfolioTransactionStatus.uncertain;
    final counts = {
      ImportMatchStatus.novo: state.newCount,
      ImportMatchStatus.duplicado: state.duplicateCount,
      ImportMatchStatus.conflito: state.conflictCount,
    };
    final offset = state.checkpoint?.processed ?? 0;
    final rows = [
      for (final (i, row) in state.rows.indexed)
        if (_filter.status == null || row.matchStatus == _filter.status)
          (row: row, line: offset + i + 1),
    ];

    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: widget.inset,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x4,
                children: [
                  const TransferSteps(_steps, 2),
                  Text(
                    '${state.fileName} · ${state.sourceLabel}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t.label,
                  ),
                  if (state.checkpoint case final progress?)
                    CntNotice(
                      type: CntNoticeType.info,
                      size: CntNoticeSize.sm,
                      message:
                          '${progress.confirmed} confirmados · ${progress.ignored} ignorados · ${state.rows.length} pendentes',
                    ),
                  CntStatStrip(
                    minItemWidth: 104,
                    children: [
                      for (final MapEntry(key: status, value: count)
                          in counts.entries)
                        CntMetric(
                          label: status.plural,
                          value: Text(CntFormat.quantity(count.toDouble())),
                        ),
                    ],
                  ),
                  CntChoiceChips<_ReviewFilter>(
                    label: 'Situação',
                    options: {
                      for (final filter in _ReviewFilter.values)
                        filter: filter.status?.plural ?? 'Todos',
                    },
                    value: _filter,
                    onChanged: (filter) => setState(() => _filter = filter),
                  ),
                  CntPagedList(
                    items: rows,
                    filterKey: _filter.name,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    emptyMessage: 'Nenhuma linha nesta situação',
                    itemBuilder: (_, item, _) => ImportReviewRow(
                      row: item.row,
                      line: item.line,
                      onEdited: widget.onEdited,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const CntDivider(),
          ConstrainedBox(
            // Com o texto ampliado, o rodapé rola e a lista continua à vista.
            constraints: BoxConstraints(maxHeight: box.maxHeight * .5),
            child: SingleChildScrollView(
              primary: false,
              padding: widget.inset,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CntSpace.x2,
                children: [
                  if (widget.sample)
                    Text('Simulação local · sem gravação', style: t.label),
                  if (state.unresolved > 0)
                    CntNotice(
                      type: CntNoticeType.warning,
                      size: CntNoticeSize.sm,
                      message: state.unresolved == 1
                          ? 'Escolha importar ou ignorar em 1 linha.'
                          : 'Escolha importar ou ignorar em ${state.unresolved} linhas.',
                    ),
                  if (pause != null)
                    CntNotice(
                      type: CntNoticeType.info,
                      size: CntNoticeSize.sm,
                      message: pause,
                    )
                  else if (blocked)
                    const CntNotice(
                      type: CntNoticeType.warning,
                      size: CntNoticeSize.sm,
                      message: 'Atualize a carteira antes de importar.',
                    ),
                  CntActionBar(
                    secondary: CntButton.quiet(
                      label: 'Cancelar',
                      onPressed: widget.onReset,
                    ),
                    primary: CntButton(
                      label: state.checkpoint == null
                          ? 'Importar (${state.actionableCount})'
                          : 'Retomar (${state.actionableCount})',
                      onPressed:
                          widget.sample ||
                              blocked ||
                              pause != null ||
                              state.unresolved > 0 ||
                              (state.actionableCount == 0 &&
                                  state.checkpoint == null)
                          ? null
                          : () {
                              final origin = context
                                  .read<PortfolioFeed>()
                                  .state;
                              context.read<SmartImportBloc>().add(
                                SmartImportCommitRequested(
                                  ownerId: origin.ownerId,
                                  isAuthenticated: origin.isAuthenticated,
                                  currentSnapshot: origin.snapshot,
                                ),
                              );
                            },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Uma linha da prévia. Sem [row], o esqueleto dela.
class ImportReviewRow extends StatelessWidget {
  const ImportReviewRow({super.key, this.row, this.line, this.onEdited});
  final ImportPreviewRowEntity? row;
  final int? line;

  /// A pessoa escolheu outra ação.
  final VoidCallback? onEdited;

  @override
  Widget build(BuildContext context) {
    final row = this.row;
    return CntDataRow(
      child: CntPending(
        loading: row == null,
        label: 'Preparando prévia',
        placeholder: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x2,
          children: [
            CntBone(.4, CntSpace.x4),
            CntBone(.7, CntSpace.x3),
            CntBone(.25, CntSpace.x8),
          ],
        ),
        child: row == null ? const SizedBox.shrink() : _content(context, row),
      ),
    );
  }

  Widget _content(BuildContext context, ImportPreviewRowEntity row) {
    final date = row.date.isEmpty
        ? 'Data inválida'
        : CntFormat.dateBr(row.date);
    final action = switch (row.action) {
      ImportRowAction.mesclar => ImportRowAction.ignorar,
      final action => action,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x1,
      children: [
        CntRecord(
          title: Wrap(
            spacing: CntSpace.x2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [Text(row.ticker), row.matchStatus.badge],
          ),
          subtitle: Text('Linha $line · $date · ${row.type.label}'),
          trailing: CntAmount(
            row.totalBrl,
            currency: row.currency.code == 'USD'
                ? CntCurrency.usd
                : CntCurrency.brl,
            size: CntAmountSize.body,
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x3,
          children: [
            Text(
              row.reason,
              style: context.cntText.caption.copyWith(
                color: context.cnt.textSecondary,
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: CntStatStrip.itemMax),
              child: CntSelectField<ImportRowAction>(
                label: 'Ação',
                placeholder: 'Escolher ação',
                options: {
                  ImportRowAction.importar:
                      row.matchStatus == ImportMatchStatus.novo
                      ? ImportRowAction.importar.label
                      : 'Importar como distinta',
                  ImportRowAction.ignorar: ImportRowAction.ignorar.label,
                },
                value: action == ImportRowAction.revisar ? null : action,
                onChanged: (next) {
                  if (next == row.action) return;
                  onEdited?.call();
                  context.read<SmartImportBloc>().add(
                    SmartImportRowUpdated(row.copyWith(action: next)),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
