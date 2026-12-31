import 'package:comprei_no_topo_app/core/copy/plan_statement_copy.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_disclosure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/transfer_files.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_revert_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_statement_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'transfer_frame.dart';

part 'plan_revert_card.dart';
part 'plan_statement_review.dart';

/// O extrato da previdência em PDF: prévia, gravação, migração e reversão.
class PlanStatementSheet extends StatelessWidget {
  const PlanStatementSheet({
    super.key,
    this.statementFactory = ScreenFactory.planStatementBloc,
    this.revertFactory = ScreenFactory.planRevertBloc,
    this.exportFactory = ScreenFactory.fileExportBloc,
    this.framed = false,
  });

  static const title = 'Extrato da previdência';

  final PlanStatementBloc Function() statementFactory;
  final PlanRevertBloc Function() revertFactory;
  final FileExportBloc Function() exportFactory;

  /// A camada em volta já traz o título e o botão de fechar.
  final bool framed;

  static Future<void> show(BuildContext context) => showTransferPanel(
    context,
    title: title,
    builder: (framed) => PlanStatementSheet(framed: framed),
  );

  @override
  Widget build(BuildContext context) {
    final account = context.select<PortfolioFeed, (String, bool)>(
      (feed) => (feed.state.ownerId, feed.state.isAuthenticated),
    );
    // Outra conta começa do zero: arquivo, prévia e chave não passam adiante.
    return MultiBlocProvider(
      key: ValueKey(account),
      providers: [
        BlocProvider(create: (_) => statementFactory()),
        BlocProvider(
          create: (_) =>
              revertFactory()..add(PlanMigrationsRequested(account.$1)),
        ),
        BlocProvider(create: (_) => exportFactory()),
      ],
      child: _PlanPanel(framed: framed),
    );
  }
}

const _steps = ['Arquivo', 'Leitura', 'Prévia', 'Gravação'];

/// O livro à vista serve de base para a prévia e para a gravação.
({bool ready, bool reading}) _book(PortfolioView view) => (
  ready:
      view.isAuthenticated &&
      view.snapshot.revision != null &&
      !view.readInProgress &&
      !view.readFailed &&
      view.transactionStatus != PortfolioTransactionStatus.pending &&
      view.transactionStatus != PortfolioTransactionStatus.uncertain,
  reading: view.readInProgress,
);

void _reload(BuildContext context) => context
    .read<PortfolioRefresh>()
    .reloadAfterImport(context.read<PortfolioFeed>().state);

class _PlanPanel extends StatelessWidget {
  const _PlanPanel({required this.framed});
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final inset = EdgeInsets.symmetric(
      vertical: CntSpace.x4,
      horizontal: framed ? 0 : CntSpace.x6,
    );
    final reverting = context.select<PlanRevertBloc, bool>(
      (bloc) => bloc.state is PlanReverting,
    );
    return MultiBlocListener(
      listeners: [
        BlocListener<PlanStatementBloc, PlanStatementState>(
          listener: (context, state) {
            switch (state) {
              case PlanImported():
                CntHaptics.medium();
                context.read<PlanRevertBloc>().add(
                  PlanMigrationsRequested(
                    context.read<PortfolioFeed>().state.ownerId,
                  ),
                );
                if (state.receipt.changed) _reload(context);
              case PlanOutdated():
                CntHaptics.heavy();
                _reload(context);
              case PlanFailed():
                CntHaptics.heavy();
              default:
            }
          },
        ),
        BlocListener<PlanRevertBloc, PlanRevertState>(
          listenWhen: (before, _) => before is PlanReverting,
          listener: (context, state) {
            final unconfirmed =
                state is PlanRevertAvailable && state.unconfirmed;
            // Uma leitura agora resolveria o envio antes da repetição.
            if (!unconfirmed) _reload(context);
          },
        ),
      ],
      child: BlocBuilder<PlanStatementBloc, PlanStatementState>(
        builder: (context, state) => PopScope(
          canPop: state is! PlanImporting && !reverting,
          onPopInvokedWithResult: (popped, _) {
            if (!popped) return;
            final revert = context.read<PlanRevertBloc>().state;
            // Saiu sem resposta: a leitura da carteira confirma ou cancela.
            if (state is PlanReviewing && state.unconfirmed ||
                revert is PlanRevertAvailable && revert.unconfirmed) {
              _reload(context);
            }
          },
          child: Column(
            children: [
              if (!framed) const TransferHeader(PlanStatementSheet.title),
              Expanded(
                child: state is PlanReviewing
                    ? _PlanReview(state: state, inset: inset)
                    : SingleChildScrollView(
                        padding: inset,
                        child: _PlanStage(state),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tudo que não é a prévia.
class _PlanStage extends StatefulWidget {
  const _PlanStage(this.state);
  final PlanStatementState state;

  @override
  State<_PlanStage> createState() => _PlanStageState();
}

class _PlanStageState extends State<_PlanStage> {
  String? _dropError;

  PlanStatementBloc get _bloc => context.read<PlanStatementBloc>();
  void _reset() => _bloc.add(const PlanStatementReset());

  void _pick([DroppedFile? file]) {
    final refused =
        file != null &&
        (!PlanStatementFile.hasPdfName(file.name) ||
            file.size > PlanStatementFile.maxBytes);
    setState(() => _dropError = refused ? PlanStatementCopy.invalidFile : null);
    final view = context.read<PortfolioFeed>().state;
    final revision = view.snapshot.revision;
    if (refused || !_book(view).ready || revision == null) return;
    // Nem todo navegador avisa que o seletor foi fechado.
    if (_bloc.state is PlanSelecting) _reset();
    _bloc.add(
      PlanFileRequested(
        ownerId: view.ownerId,
        revision: revision,
        dropped: file == null
            ? null
            : ImportSource(file.name, () => Stream.fromFuture(file.read())),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final book = context.select((PortfolioFeed feed) => _book(feed.state));
    Widget column(int step, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x4,
      children: [TransferSteps(_steps, step), ...children],
    );
    return switch (state) {
      PlanIdle() || PlanSelecting() => column(0, [
        ..._choose(book, selecting: state is PlanSelecting),
        const _RevertCard(),
      ]),
      PlanReadingFile(:final fileName) => column(1, [
        _progress('Lendo o arquivo neste aparelho', fileName, cancel: true),
      ]),
      PlanPreviewing(:final fileName, :final mode) => column(1, [
        _progress(
          mode == PlanStatementMode.migrate
              ? 'Comparando a carteira com o extrato'
              : 'Conferindo o extrato',
          fileName,
          cancel: true,
        ),
      ]),
      PlanImporting(:final review) => column(3, [
        _progress(
          review.migrating ? 'Migrando para cotas' : 'Gravando o extrato',
          review.fileName,
        ),
      ]),
      PlanReviewing() => const SizedBox.shrink(),
      PlanImported() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x4,
        children: [_done(state), if (state.migrated) const _RevertCard()],
      ),
      PlanOutdated(:final failure) => CntStateLayout(
        size: CntStateSize.section,
        icon: CntIcons.refresh,
        tone: CntTone.warning,
        title: 'É preciso uma nova prévia',
        message: failure.message,
        actions: [
          CntButton(
            label: 'Pedir nova prévia',
            loading: book.reading,
            onPressed: book.ready ? _again : null,
          ),
          if (!book.ready && !book.reading)
            CntButton.secondary(
              label: 'Atualizar carteira',
              onPressed: () => _reload(context),
            ),
          CntButton.quiet(label: 'Escolher outro arquivo', onPressed: _reset),
        ],
      ),
      PlanFailed(:final failure, :final canRetry) => CntLoadFailure(
        subject: 'o extrato',
        title: canRetry
            ? 'A prévia não foi concluída'
            : 'O extrato não foi enviado',
        cause: failure.message,
        onRetry: canRetry && book.ready ? _again : _reset,
        secondary: canRetry
            ? CntButton.quiet(
                label: 'Escolher outro arquivo',
                onPressed: _reset,
              )
            : null,
      ),
    };
  }

  void _again() {
    final revision = context.read<PortfolioFeed>().state.snapshot.revision;
    if (revision != null) _bloc.add(PlanPreviewRequested(revision: revision));
  }

  Widget _progress(String label, String fileName, {bool cancel = false}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x4,
        children: [
          Semantics(
            liveRegion: true,
            child: CntProgress(
              null,
              label: label,
              detail: Text(
                fileName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (cancel) CntButton.ghost(label: 'Cancelar', onPressed: _reset),
        ],
      );

  List<Widget> _choose(
    ({bool ready, bool reading}) book, {
    required bool selecting,
  }) {
    final quiet = context.cntText.body.copyWith(
      color: context.cnt.textSecondary,
    );
    final pause = context.importPause;
    return [
      CntReadingWidth(
        child: Text(
          'Baixe no portal do plano o Histórico de Movimentações em PDF. Você confere a prévia antes de gravar. Nada muda na carteira ao escolher o arquivo.',
          style: quiet,
        ),
      ),
      if (pause != null)
        CntNotice(
          type: CntNoticeType.info,
          size: CntNoticeSize.sm,
          message: pause,
        )
      else if (!book.ready)
        CntNotice(
          type: book.reading ? CntNoticeType.info : CntNoticeType.warning,
          size: CntNoticeSize.sm,
          message: book.reading
              ? 'Carregando a carteira…'
              : 'Atualize a carteira antes de enviar o extrato.',
          action: book.reading
              ? null
              : CntButton.ghost(
                  label: 'Atualizar carteira',
                  size: CntControlSize.sm,
                  onPressed: () => _reload(context),
                ),
        ),
      CntFileDrop(
        formats: 'PDF de até 5 MB',
        status: _dropError == null
            ? const CntFileIdle()
            : CntFileFailed(_dropError!),
        onPick: book.ready && pause == null ? _pick : null,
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
            CntButton.ghost(label: 'Cancelar', onPressed: _reset),
          ],
        ),
      CntReadingWidth(
        child: Text(
          'O PDF vai ao servidor só para a leitura. Ele não fica guardado lá nem neste aparelho. Hoje o app lê o extrato de um plano, o da IFM.',
          style: context.cntText.caption,
        ),
      ),
    ];
  }

  Widget _done(PlanImported state) {
    final receipt = state.receipt;
    final imported = receipt.imported, quotes = receipt.quotes;
    return CntStateLayout(
      size: CntStateSize.section,
      icon: CntIcons.success,
      tone: CntTone.positive,
      title: !receipt.changed
          ? 'Sua carteira já está em dia'
          : state.migrated
          ? 'Plano migrado para cotas'
          : 'Extrato gravado',
      message: !receipt.changed
          ? 'Todos os meses deste extrato já estavam gravados. Nada mudou.'
          : imported == null || quotes == null
          ? 'A gravação foi confirmada.'
          : [
              CntFormat.plural(
                imported,
                'movimentação gravada',
                'movimentações gravadas',
              ),
              CntFormat.plural(quotes, 'cota gravada', 'cotas gravadas'),
              if ((receipt.removed ?? 0) > 0)
                CntFormat.plural(
                  receipt.removed!,
                  'movimentação em reais retirada',
                  'movimentações em reais retiradas',
                ),
            ].join(' · '),
      actions: [
        CntButton(
          label: 'Fechar',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        CntButton.quiet(label: 'Enviar outro extrato', onPressed: _reset),
      ],
    );
  }
}
