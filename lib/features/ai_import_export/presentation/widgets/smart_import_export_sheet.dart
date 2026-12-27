import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/app_typography.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'transfer_examples.dart';

/// Central de Importação Inteligente (JSON/CSV/XLSX com revisão Novo/Duplicado/Conflito)
/// e Exportação Multi-Formato (XLSX 5 abas, CSV PT-BR, Backup JSON).
class SmartImportExportSheet extends StatelessWidget {
  const SmartImportExportSheet({
    super.key,
    this.importFactory,
    this.exportFactory,
  });
  final FileExportBloc Function()? exportFactory;

  final SmartImportBloc Function()? importFactory;

  static Future<void> show(BuildContext context) {
    final isMobile =
        MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;

    final content = CntModalEscape(
      child: SmartImportExportSheet(
        importFactory: ScreenFactory.smartImportBloc,
      ),
    );

    if (isMobile) {
      return showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        enableDrag: false,
        isDismissible: false,
        useSafeArea: true,
        useRootNavigator: true,
        builder: (sheetContext) => CntBottomSheetContainer(
          minBottomPadding: 8,
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.86,
            child: content,
          ),
        ),
      );
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: dialogContext.cnt.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: dialogContext.cnt.borderStrong, width: 1),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920, maxHeight: 740),
          child: content,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = context.select<PortfolioFeed, (String, bool)>(
      (b) => (b.state.ownerId, b.state.isAuthenticated),
    );
    return DefaultTabController(
      key: ValueKey(account),
      length: 2,
      child: _TransferPanel(
        factory: importFactory,
        exportFactory: exportFactory ?? ScreenFactory.fileExportBloc,
      ),
    );
  }
}

class _TransferPanel extends StatefulWidget {
  const _TransferPanel({required this.factory, required this.exportFactory});
  final FileExportBloc Function() exportFactory;
  final SmartImportBloc Function()? factory;
  @override
  State<_TransferPanel> createState() => _TransferPanelState();
}

class _TransferPanelState extends State<_TransferPanel> {
  SmartImportBloc? _owned;
  late final FileExportBloc _exports;
  bool _ended = false;

  @override
  void initState() {
    super.initState();
    _exports = widget.exportFactory();
    _initialize();
  }

  // A failed import dependency must not block the independent export tab.
  void _initialize() {
    try {
      _owned = widget.factory?.call();
    } catch (_) {
      _owned = null;
    }
  }

  void _end() {
    if (_ended) return;
    _ended = true;
    _owned?.close();
    _exports.close();
  }

  @override
  void dispose() {
    _end();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = DefaultTabController.of(context);
    final bloc = widget.factory == null
        ? context.read<SmartImportBloc>()
        : _owned;
    return BlocProvider.value(
      value: _exports,
      child: BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, after) =>
            before.ownerId != after.ownerId ||
            before.isAuthenticated != after.isAuthenticated,
        listener: (_, _) => _end(),
        child: PopScope(
          onPopInvokedWithResult: (popped, _) {
            if (popped) _end();
          },
          child: Column(
            children: [
              _TransferProgress(bloc: bloc),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Arquivos da carteira',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      autofocus: true,
                      tooltip: 'Fechar',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(
                        LucideIcons.x,
                        size: 18,
                        color: context.cnt.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              ListenableBuilder(
                listenable: tabs,
                builder: (context, _) => CntUnderlineTabs<int>.labels(
                  expand: true,
                  items: const [
                    (id: 0, label: 'Importar'),
                    (id: 1, label: 'Exportar'),
                  ],
                  selected: tabs.index,
                  onChanged: tabs.animateTo,
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    if (bloc != null)
                      BlocProvider.value(
                        value: bloc,
                        child: const _SmartImportTab(),
                      )
                    else
                      _failure(context),
                    const _MultiFormatExportTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _failure(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Text('Importação indisponível. Nenhum arquivo foi enviado.'),
          ),
          OutlinedButton(
            onPressed: () => setState(_initialize),
            child: const Text('Tentar novamente'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}

class _TransferProgress extends StatelessWidget {
  const _TransferProgress({required this.bloc});
  final SmartImportBloc? bloc;
  @override
  Widget build(BuildContext context) {
    final exporting = context.select<FileExportBloc, bool>((b) => b.state.busy);
    final tabs = DefaultTabController.of(context);
    final reading = context.select<PortfolioFeed, bool>(
      (b) => b.state.readInProgress,
    );
    Widget indicator(SmartImportState? state) => ListenableBuilder(
      listenable: tabs,
      builder: (context, _) {
        if (state is SmartImportApplyingBatch) {
          return CntTopProgress(
            label:
                'Enviando parte ${state.currentChunk} de ${state.totalChunks}',
            value: state.totalChunks > 1
                ? (state.currentChunk - 1) / state.totalChunks
                : null,
          );
        }
        if (tabs.index == 0 && state is SmartImportSelecting) {
          return const CntTopProgress(label: 'Abrindo arquivo');
        }
        if (exporting) {
          return const CntTopProgress(label: 'Preparando exportação');
        }
        if (tabs.index == 1 && reading) {
          return const CntTopProgress(label: 'Carregando carteira');
        }
        if (tabs.index == 0 &&
            (state is SmartImportReadingFile ||
                state is SmartImportAnalyzingWithAi)) {
          return const CntTopProgress(label: 'Preparando prévia');
        }
        return const SizedBox.shrink();
      },
    );
    if (bloc == null) return indicator(null);
    return BlocBuilder<SmartImportBloc, SmartImportState>(
      bloc: bloc,
      builder: (_, state) => indicator(state),
    );
  }
}

class _SmartImportTab extends StatefulWidget {
  const _SmartImportTab();
  @override
  State<_SmartImportTab> createState() => _SmartImportTabState();
}

class _SmartImportTabState extends State<_SmartImportTab>
    with AutomaticKeepAliveClientMixin {
  bool _sample = false;
  @override
  bool get wantKeepAlive => true;

  void _pickFile(BuildContext context) {
    final origin = context.read<PortfolioFeed>().state;
    _sample = false;
    context.read<SmartImportBloc>().add(
      SmartImportPickRequested(origin.ownerId, origin.snapshot),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final semantic = context.semanticColors;

    final origin = context.read<PortfolioFeed>().state;
    return BlocConsumer<SmartImportBloc, SmartImportState>(
      listener: (ctx, state) {
        if (state is SmartImportCompleted ||
            (state is SmartImportError && state.refresh)) {
          ctx.read<PortfolioRefresh>().reloadAfterImport(origin);
        }
      },
      builder: (context, state) {
        Widget cancel() => TextButton(
          onPressed: () =>
              context.read<SmartImportBloc>().add(const SmartImportReset()),
          child: const Text('Cancelar importação'),
        );
        final content = switch (state) {
          SmartImportSelecting() => Column(
            children: [const Text('Abrindo seletor…'), cancel()],
          ),
          SmartImportIdle() => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.fileUp, size: 44, color: semantic.primary),
                  const SizedBox(height: 12),
                  Text(
                    'Importar movimentações',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Selecione um arquivo XLSX, CSV ou JSON. Revise os registros antes de confirmar. Nada é gravado na seleção.',
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Backups nativos e layouts reconhecidos são lidos localmente. Nos demais, a IA recebe até 40 cabeçalhos e a contagem de linhas de até 8 abas. Os valores ficam no dispositivo.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => _pickFile(context),
                    icon: const Icon(LucideIcons.folderOpen),
                    label: const Text('Selecionar arquivo'),
                  ),
                  if (TransferExamples.enabled) ...[
                    const SizedBox(height: 12),
                    const Text('Simulação local · sem gravação'),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        for (final name in TransferExamples.names)
                          TextButton(
                            onPressed: () {
                              _sample = true;
                              context.read<SmartImportBloc>().add(
                                SmartImportFileSelected(
                                  fileName: name,
                                  bytes: TransferExamples.bytes(name),
                                  existingSnapshot: const PortfolioSnapshot(),
                                ),
                              );
                            },
                            child: Text(name),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          SmartImportReadingFile(:final fileName) ||
          SmartImportAnalyzingWithAi(:final fileName) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    state is SmartImportReadingFile
                        ? 'Lendo $fileName localmente...'
                        : 'Mapeando colunas de $fileName com IA...',
                  ),
                ),
                cancel(),
                const SizedBox(height: 14),
                for (var index = 0; index < 3; index++) ...[
                  const ImportReviewRow(),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          SmartImportAiFailed(:final errorMessage) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.triangleAlert,
                    size: 40,
                    color: semantic.warning,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      cancel(),
                      OutlinedButton.icon(
                        onPressed: () {
                          final snap = context
                              .read<PortfolioFeed>()
                              .state
                              .snapshot;
                          context.read<SmartImportBloc>().add(
                            SmartImportRetryAiRequested(existingSnapshot: snap),
                          );
                        },
                        icon: const Icon(LucideIcons.refreshCw, size: 18),
                        label: const Text('Tentar novamente com IA'),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          final snap = context
                              .read<PortfolioFeed>()
                              .state
                              .snapshot;
                          context.read<SmartImportBloc>().add(
                            SmartImportFallbackLocalRequested(
                              existingSnapshot: snap,
                            ),
                          );
                        },
                        icon: const Icon(LucideIcons.zap, size: 18),
                        label: const Text('Mapear localmente (offline)'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SmartImportReviewingProposal() => _buildReviewView(context, state),
          SmartImportApplyingBatch(
            :final totalRows,
            :final currentChunk,
            :final totalChunks,
          ) =>
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 14),
                  Text(
                    totalChunks > 1
                        ? 'Gravando $totalRows registros (parte $currentChunk de $totalChunks)...'
                        : 'Gravando $totalRows registros...',
                  ),
                  if (currentChunk < totalChunks)
                    TextButton(
                      onPressed: () => context.read<SmartImportBloc>().add(
                        const SmartImportStopRequested(),
                      ),
                      child: const Text('Parar após esta parte'),
                    ),
                ],
              ),
            ),
          SmartImportCompleted(:final importedCount, :final ignoredCount) =>
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.circleCheck,
                      size: 44,
                      color: semantic.positive,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Importação concluída!',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$importedCount importados · $ignoredCount ignorados.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('Fechar'),
                    ),
                  ],
                ),
              ),
            ),
          SmartImportError(:final message) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    message,
                    style: TextStyle(color: semantic.negative),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton(
                    onPressed: () => context.read<SmartImportBloc>().add(
                      const SmartImportReset(),
                    ),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          ),
        };
        return PopScope(
          canPop: state is! SmartImportApplyingBatch,
          child: state is SmartImportReviewingProposal
              ? content
              : SingleChildScrollView(child: content),
        );
      },
    );
  }

  Widget _buildReviewView(
    BuildContext context,
    SmartImportReviewingProposal state,
  ) {
    final semantic = context.semanticColors;

    final portfolio = context.select(
      (PortfolioFeed b) => (
        readInProgress: b.state.readInProgress,
        readFailed: b.state.readFailed,
        transactionStatus: b.state.transactionStatus,
      ),
    );
    final blocked =
        portfolio.readInProgress ||
        portfolio.readFailed ||
        portfolio.transactionStatus == PortfolioTransactionStatus.pending ||
        portfolio.transactionStatus == PortfolioTransactionStatus.uncertain;
    if (state.rows.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Não encontramos movimentações válidas. Confira as colunas e selecione outro arquivo.',
            ),
            TextButton(
              onPressed: () =>
                  context.read<SmartImportBloc>().add(const SmartImportReset()),
              child: const Text('Escolher outro arquivo'),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Wrap(
            spacing: 16,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (state.checkpoint case final progress?)
                Text(
                  '${progress.confirmed} confirmados · ${progress.ignored} ignorados · ${state.rows.length} pendentes',
                ),
              Text(
                '${state.fileName} · ${state.sourceLabel}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                'Novos: ${state.newCount} · Duplicados: ${state.duplicateCount} · Conflitos: ${state.conflictCount}',
                style: AppTypography.mono(
                  fontSize: 12,
                  color: semantic.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Divider(color: semantic.borderSubtle, height: 1),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: state.rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) => ImportReviewRow(
              row: state.rows[index],
              line: (state.checkpoint?.processed ?? 0) + index + 1,
            ),
          ),
        ),
        Divider(color: semantic.borderSubtle, height: 1),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (_sample) const Text('Simulação local · sem gravação'),
              if (state.unresolved > 0)
                Text(
                  'Escolha importar ou ignorar em ${state.unresolved} linha(s).',
                ),
              if (blocked) const Text('Atualize a carteira antes de importar.'),
              CntActionBar(
                secondary: CntCancelButton(
                  onPressed: () => context.read<SmartImportBloc>().add(
                    const SmartImportReset(),
                  ),
                ),
                primary: FilledButton.icon(
                  onPressed:
                      _sample ||
                          blocked ||
                          state.unresolved > 0 ||
                          (state.actionableCount == 0 &&
                              state.checkpoint == null)
                      ? null
                      : () {
                          final pState = context.read<PortfolioFeed>().state;
                          context.read<SmartImportBloc>().add(
                            SmartImportCommitRequested(
                              ownerId: pState.ownerId,
                              isAuthenticated: pState.isAuthenticated,
                              currentSnapshot: pState.snapshot,
                            ),
                          );
                        },
                  icon: const Icon(LucideIcons.check, size: 18),
                  label: Text(
                    state.checkpoint == null
                        ? 'Importar (${state.actionableCount})'
                        : 'Retomar (${state.actionableCount})',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MultiFormatExportTab extends StatefulWidget {
  const _MultiFormatExportTab();
  @override
  State<_MultiFormatExportTab> createState() => _MultiFormatExportTabState();
}

class _MultiFormatExportTabState extends State<_MultiFormatExportTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  @override
  Widget build(BuildContext context) {
    super.build(context);
    final semantic = context.semanticColors;
    final portfolio = context.select(
      (PortfolioFeed b) => (
        readInProgress: b.state.readInProgress,
        readFailed: b.state.readFailed,
        snapshot: b.state.snapshot,
        ownerId: b.state.ownerId,
      ),
    );
    final bloc = context.read<FileExportBloc>();
    final export = context.select((FileExportBloc b) => b.state);
    final disabled =
        export.busy || portfolio.readInProgress || portfolio.readFailed;
    final message = switch (export.status) {
      FileExportStatus.failed => export.failure?.message,
      FileExportStatus.cancelled => 'Exportação cancelada.',
      FileExportStatus.delivered =>
        'Arquivo preparado. Confira ${export.name} no destino escolhido.',
      FileExportStatus.unconfirmed =>
        'Arquivo preparado. Confira os downloads ou o destino escolhido.',
      _ => null,
    };

    final descriptions = <ExportFormat, String>{
      ExportFormat.xlsxMultiSheet:
          'Cinco abas com posições, extrato, proventos, produtos e metas.',
      ExportFormat.jsonBackup: 'Dados da carteira em JSON. A importação exige revisão das movimentações.',
      ExportFormat.csvPosicoes: 'Posições e custo médio.',
      ExportFormat.csvExtrato:
          'Movimentações registradas, taxas e observações.',
      ExportFormat.csvProventos: 'Proventos registrados.',
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (TransferExamples.enabled)
          const Text('Simulação local · exportação apenas de dados sintéticos'),
        Text(
          'Escolha o formato de exportação local',
          style: context.cntText.bodySemiBold,
        ),
        const SizedBox(height: 6),
        Text(
          'Os arquivos incluem valores pessoais mesmo quando ocultos na tela. CSV em português, separado por ponto e vírgula.',
          style: context.cntText.label,
        ),
        if (portfolio.readFailed)
          const Text('Atualize a carteira antes de exportar.'),
        if (portfolio.readInProgress)
          const Text('Carregando carteira para exportação…'),
        const SizedBox(height: 12),
        for (final format in ExportFormat.values) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: semantic.borderSubtle),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(format.label, style: context.cntText.bodySemiBold),
                const SizedBox(height: 4),
                Text(descriptions[format]!, style: context.cntText.label),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: disabled
                      ? null
                      : () => bloc.add(
                          PortfolioFileRequested(
                            TransferExamples.enabled
                                ? TransferExamples.snapshot
                                : portfolio.snapshot,
                            format,
                          ),
                        ),
                  icon: const Icon(LucideIcons.download, size: 16),
                  label: Text(
                    export.busy && export.format == format
                        ? 'Preparando…'
                        : 'Exportar',
                  ),
                ),
                if (export.format == format &&
                    export.status == FileExportStatus.preparing)
                  TextButton(
                    onPressed: () => bloc.add(const FileExportCancelled()),
                    child: const Text('Cancelar exportação'),
                  ),
                if (export.format == format && message != null) ...[
                  const SizedBox(height: 10),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: context.cntText.labelSemiBold.copyWith(
                        color: export.status == FileExportStatus.failed
                            ? semantic.negative
                            : semantic.textPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        const SizedBox(height: 16),
        if (!TransferExamples.enabled &&
            (!export.busy || export.format == null))
          BlocListener<FileExportBloc, FileExportState>(
            listenWhen: (_, next) => next.format == null && !next.busy,
            listener: (context, state) {
              final (text, type) = switch (state.status) {
                FileExportStatus.cancelled => (
                  'Salvamento cancelado',
                  CntNoticeType.info,
                ),
                FileExportStatus.failed => (
                  state.failure!.message,
                  CntNoticeType.error,
                ),
                FileExportStatus.delivered => (
                  'Backup preparado. Confira o destino escolhido.',
                  CntNoticeType.success,
                ),
                _ => (
                  'Backup preparado. Confira os downloads.',
                  CntNoticeType.info,
                ),
              };
              ScaffoldMessenger.of(context)
                  .showSnackBar(cntSnackBar(text, type: type));
            },
            child: PortfolioResetDangerCard(
              key: ValueKey(portfolio.ownerId),
              savingBackup: export.busy,
            ),
          ),
      ],
    );
  }
}

/// Seção segura para limpar toda a carteira e iniciar com dados reais (`POST /api/v1/portfolio/reset`).
class PortfolioResetDangerCard extends StatefulWidget {
  const PortfolioResetDangerCard({super.key, this.savingBackup = false});
  final bool savingBackup;

  @override
  State<PortfolioResetDangerCard> createState() =>
      _PortfolioResetDangerCardState();
}

class _PortfolioResetDangerCardState extends State<PortfolioResetDangerCard> {
  final TextEditingController _confirmController = TextEditingController();
  String? _confirmedPreview;

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return BlocBuilder<PortfolioFeed, PortfolioView>(
      builder: (context, state) {
        final busy =
            widget.savingBackup ||
            state.status == PortfolioLoadStatus.refreshing ||
            state.status == PortfolioLoadStatus.loading ||
            state.readInProgress ||
            state.transactionStatus == PortfolioTransactionStatus.pending ||
            state.savingTargets;
        final recovery = context.read<PortfolioRecovery>();
        final restore = state.snapshot.restoreId != null;
        final phrase = restore ? 'RESTAURAR' : 'ZERAR';
        final preview = state.snapshot.restoreId ?? state.snapshot.resetPreview;
        final unavailable =
            preview == null ||
            state.snapshot.revision == null ||
            !state.isAuthenticated ||
            state.readFailed ||
            state.status == PortfolioLoadStatus.failure ||
            state.transactionStatus == PortfolioTransactionStatus.uncertain;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: c.negativeSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.negative.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    restore ? LucideIcons.history : LucideIcons.trash2,
                    size: 16,
                    color: c.negative,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      restore ? 'Restaurar carteira' : 'Zerar carteira',
                      style: t.bodySemiBold.copyWith(color: c.negative),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                restore
                    ? 'A cópia privada só pode ser restaurada enquanto a carteira continuar vazia e dentro do prazo. Digite RESTAURAR.'
                    : 'Se quiser uma cópia local, exporte o backup JSON antes de continuar. A cópia privada será verificada antes de remover posições, movimentações, produtos e ajustes. Metas, notas e alertas serão mantidos. Digite ZERAR.',
                style: t.micro.copyWith(color: c.textSecondary),
              ),
              if (state.snapshot.revision != null)
                Text(
                  'Revisão ${state.snapshot.revision}',
                  style: t.bodySemiBold,
                ),
              if (state.errorMessage != null)
                Text(
                  state.errorMessage!,
                  style: t.micro.copyWith(color: c.negative),
                ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, box) {
                  final stack =
                      box.maxWidth <
                      MediaQuery.textScalerOf(context).scale(370);
                  return Flex(
                    direction: stack ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: stack
                        ? CrossAxisAlignment.stretch
                        : CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Expanded(
                        flex: stack ? 0 : 1,
                        child: CntFieldWell(
                          label: 'Confirmação',
                          enabled: !busy && !unavailable,
                          errorText:
                              !busy &&
                                  !unavailable &&
                                  _confirmController.text.trim().isNotEmpty &&
                                  !phrase.startsWith(
                                    _confirmController.text.trim(),
                                  )
                              ? 'Digite $phrase em letras maiúsculas.'
                              : null,
                          child: TextField(
                            key: const Key('portfolio_reset_confirm_field'),
                            controller: _confirmController,
                            enabled: !busy && !unavailable,
                            autocorrect: false,
                            onChanged: (value) => setState(
                              () => _confirmedPreview = value.trim() == phrase
                                  ? preview
                                  : null,
                            ),
                            decoration: CntFieldWell.innerDecoration(
                              context,
                              hintText: 'Digite $phrase',
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: stack
                              ? 0
                              : MediaQuery.textScalerOf(context).scale(26),
                        ),
                        child: FilledButton(
                          key: const Key('portfolio_reset_confirm_button'),
                          style: CntActionStyles.of(
                            context,
                            CntActionKind.danger,
                          ),
                          onPressed:
                              (_confirmedPreview == preview &&
                                  !busy &&
                                  !unavailable)
                              ? () {
                                  recovery.reset(
                                    state,
                                    confirmPhrase: _confirmController.text
                                        .trim(),
                                    preview: preview,
                                  );
                                  _confirmController.clear();
                                  setState(() => _confirmedPreview = null);
                                }
                              : null,
                          child: Text(
                            busy
                                ? 'Aguarde…'
                                : restore
                                ? 'Restaurar'
                                : 'Zerar carteira',
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (unavailable)
                Text(
                  preview == null
                      ? 'Sem prévia válida. Atualize a carteira. O reset exige uma cópia recuperável e retenção autorizada.'
                      : 'Aguarde a confirmação dos dados antes de zerar a carteira.',
                ),
              if (recovery.backupFor(state)?.isNotEmpty == true) ...[
                const SizedBox(height: 10),
                const Text(
                  'Backup da última exclusão disponível nesta sessão. Salve antes de sair.',
                ),
                OutlinedButton.icon(
                  onPressed: widget.savingBackup
                      ? null
                      : () {
                          final backup = recovery.backupFor(state);
                          if (backup == null || backup.isEmpty) return;
                          context.read<FileExportBloc>().add(
                            ResetBackupRequested(backup),
                          );
                        },
                  icon: const Icon(LucideIcons.download, size: 16),
                  label: const Text('Salvar backup JSON'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class ImportReviewRow extends StatelessWidget {
  const ImportReviewRow({super.key, this.row, this.line});
  final ImportPreviewRowEntity? row;
  final int? line;

  @override
  Widget build(BuildContext context) {
    final row = this.row;
    final semantic = context.semanticColors;
    Color statusColor(ImportMatchStatus s) => switch (s) {
      ImportMatchStatus.novo => semantic.positive,
      ImportMatchStatus.duplicado => semantic.textSecondary,
      ImportMatchStatus.conflito => semantic.warning,
    };

    return CntDataRow(
      index: line,
      inset: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CntPending(
            loading: row == null,
            label: 'Preparando prévia',
            placeholder: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(flex: 2, child: CntBone(.72, 15)),
                    Expanded(flex: 3, child: CntBone(.8, 12)),
                  ],
                ),
                SizedBox(height: 10),
                CntBone(.74, 12),
              ],
            ),
            child: row == null
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(row.ticker, style: context.cntText.tableValue),
                          Text(
                            'Linha $line · ${row.matchStatus.label}',
                            style: context.cntText.labelSemiBold.copyWith(
                              color: statusColor(row.matchStatus),
                            ),
                          ),
                          Text(
                            '${row.date.isEmpty ? 'Data inválida' : CntFormat.dateBr(row.date)} · ${row.type.label} · ${row.currency.code}',
                            style: context.cntText.micro,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${row.currency.code == 'USD' ? AppFormatters.usd(row.totalBrl) : AppFormatters.brl(row.totalBrl)} · ${row.reason}',
                        style: context.cntText.labelSemiBold,
                        softWrap: true,
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 8),
          CntFieldWell(
            label: 'Ação na importação',
            enabled: row != null,
            padding: EdgeInsets.zero,
            child: CntDropdown<ImportRowAction>(
              hint: const Text('Escolha uma ação'),
              value: row == null || row.action == ImportRowAction.revisar
                  ? null
                  : row.action == ImportRowAction.mesclar
                  ? ImportRowAction.ignorar
                  : row.action,
              items: const [ImportRowAction.importar, ImportRowAction.ignorar]
                  .map(
                    (a) => DropdownMenuItem(
                      value: a,
                      child: Text(
                        a == ImportRowAction.importar &&
                                row != null &&
                                row.matchStatus != ImportMatchStatus.novo
                            ? 'Importar como distinta'
                            : a.label,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: row == null
                  ? null
                  : (nextAction) {
                      if (nextAction != null) {
                        context.read<SmartImportBloc>().add(
                          SmartImportRowUpdated(
                            row.copyWith(action: nextAction),
                          ),
                        );
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }
}
