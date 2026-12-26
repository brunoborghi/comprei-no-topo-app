import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';

import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';

import 'transfer_examples.dart';

import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/theme/app_semantic_colors.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/app_typography.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/repositories/ai_import_export_repository.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/cubit/portfolio_export_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Central de Importação Inteligente (JSON/CSV/XLSX com revisão Novo/Duplicado/Conflito)
/// e Exportação Multi-Formato (XLSX 5 abas, CSV PT-BR, Backup JSON).
class SmartImportExportSheet extends StatelessWidget {
  const SmartImportExportSheet({super.key, this.importFactory});

  final SmartImportBloc Function()? importFactory;

  static Future<void> show(BuildContext context) {
    final isMobile =
        MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;

    final content = CntModalEscape(
      child: SmartImportExportSheet(
        importFactory: () => getIt<SmartImportBloc>(),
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
    final account = context.select<PortfolioBloc, (String, bool)>(
      (b) => (b.state.ownerId, b.state.isAuthenticated),
    );
    return DefaultTabController(
      key: ValueKey(account),
      length: 2,
      child: _TransferPanel(factory: importFactory),
    );
  }
}

class _TransferPanel extends StatefulWidget {
  const _TransferPanel({required this.factory});
  final SmartImportBloc Function()? factory;
  @override
  State<_TransferPanel> createState() => _TransferPanelState();
}

class _TransferPanelState extends State<_TransferPanel> {
  SmartImportBloc? _owned;
  bool _exporting = false;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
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

  @override
  void dispose() {
    _owned?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = DefaultTabController.of(context);
    final bloc = widget.factory == null
        ? context.read<SmartImportBloc>()
        : _owned;
    return Column(
      children: [
        _TransferProgress(bloc: bloc, exporting: _exporting, picking: _picking),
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
                  child: _SmartImportTab(
                    onPicking: (busy) => setState(() => _picking = busy),
                  ),
                )
              else
                _failure(context),
              _MultiFormatExportTab(
                onBusy: (busy) => setState(() => _exporting = busy),
              ),
            ],
          ),
        ),
      ],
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
  const _TransferProgress({
    required this.bloc,
    required this.exporting,
    required this.picking,
  });
  final SmartImportBloc? bloc;
  final bool exporting, picking;

  @override
  Widget build(BuildContext context) {
    final tabs = DefaultTabController.of(context);
    final reading = context.select<PortfolioBloc, bool>(
      (b) => b.state.readInProgress,
    );
    Widget indicator(SmartImportState? state) => ListenableBuilder(
      listenable: tabs,
      builder: (context, _) {
        if (state is SmartImportApplyingBatch) {
          return CntTopProgress(
            label:
                'Gravando lote ${state.currentChunk} de ${state.totalChunks}',
            value: state.totalChunks > 1
                ? (state.currentChunk - 1) / state.totalChunks
                : null,
          );
        }
        if (tabs.index == 0 && picking) {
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
  const _SmartImportTab({required this.onPicking});
  final ValueChanged<bool> onPicking;

  @override
  State<_SmartImportTab> createState() => _SmartImportTabState();
}

class _SmartImportTabState extends State<_SmartImportTab>
    with AutomaticKeepAliveClientMixin {
  bool _sample = false;
  bool _picking = false;
  String? _pickerError;
  @override
  bool get wantKeepAlive => true;

  Future<void> _pickFile(BuildContext context) async {
    if (_picking) return;
    widget.onPicking(true);
    final portfolio = context.read<PortfolioBloc>();
    final origin = portfolio.state.ownerId;
    final authenticated = portfolio.state.isAuthenticated;
    setState(() {
      _sample = false;
      _picking = true;
      _pickerError = null;
    });
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['xlsx', 'csv', 'json'],
      );
      if (files.isEmpty) return;
      final file = files.first;
      final bytes = await file.readAsBytes();
      if (!context.mounted ||
          portfolio.state.ownerId != origin ||
          portfolio.state.isAuthenticated != authenticated) {
        return;
      }
      if (bytes.isEmpty) {
        setState(
          () => _pickerError = 'O arquivo está vazio. Selecione outro arquivo.',
        );
        return;
      }

      final snapshot = context.read<PortfolioBloc>().state.snapshot;
      context.read<SmartImportBloc>().add(
        SmartImportFileSelected(
          ownerId: context.read<PortfolioBloc>().state.ownerId,
          fileName: file.name,
          bytes: bytes,
          existingSnapshot: snapshot,
        ),
      );
    } catch (_) {
      if (mounted) {
        setState(
          () => _pickerError =
              'Não foi possível abrir o arquivo. Nenhum arquivo foi enviado.',
        );
      }
    } finally {
      if (mounted) {
        widget.onPicking(false);
        setState(() => _picking = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final semantic = context.semanticColors;

    return BlocConsumer<SmartImportBloc, SmartImportState>(
      listener: (ctx, state) {
        if (state is SmartImportCompleted ||
            (state is SmartImportError && state.refresh)) {
          final bloc = ctx.read<PortfolioBloc>();
          final current = bloc.state;
          bloc.add(
            PortfolioSubscriptionRequested(
              ownerId: current.ownerId,
              isAuthenticated: current.isAuthenticated,
            ),
          );
        }
      },
      builder: (context, state) {
        final content = switch (state) {
          SmartImportIdle() => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.upload_file_rounded,
                    size: 44,
                    color: semantic.primary,
                  ),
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
                  if (_pickerError != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _pickerError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: semantic.negative),
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _picking ? null : () => _pickFile(context),
                    icon: const Icon(LucideIcons.folderOpen),
                    label: Text(
                      _picking
                          ? 'Abrindo seletor…'
                          : _pickerError == null
                          ? 'Selecionar arquivo'
                          : 'Tentar novamente',
                    ),
                  ),
                  if (TransferExamples.enabled) ...[
                    const SizedBox(height: 12),
                    const Text('Simulação local · sem gravação'),
                    Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        for (final name in TransferExamples.names)
                          TextButton(
                            onPressed: _picking
                                ? null
                                : () {
                                    _sample = true;
                                    context.read<SmartImportBloc>().add(
                                      SmartImportFileSelected(
                                        fileName: name,
                                        bytes: TransferExamples.bytes(name),
                                        existingSnapshot:
                                            const PortfolioSnapshot(),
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
                    Icons.warning_amber_rounded,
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
                      OutlinedButton.icon(
                        onPressed: () {
                          final snap = context
                              .read<PortfolioBloc>()
                              .state
                              .snapshot;
                          context.read<SmartImportBloc>().add(
                            SmartImportRetryAiRequested(existingSnapshot: snap),
                          );
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Tentar novamente com IA'),
                      ),
                      FilledButton.icon(
                        onPressed: () {
                          final snap = context
                              .read<PortfolioBloc>()
                              .state
                              .snapshot;
                          context.read<SmartImportBloc>().add(
                            SmartImportFallbackLocalRequested(
                              existingSnapshot: snap,
                            ),
                          );
                        },
                        icon: const Icon(Icons.offline_bolt_outlined, size: 18),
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
                        ? 'Gravando $totalRows registros (Lote $currentChunk/$totalChunks)...'
                        : 'Gravando $totalRows registros em lote...',
                  ),
                  if (currentChunk < totalChunks)
                    TextButton(
                      onPressed: () => context.read<SmartImportBloc>().add(
                        const SmartImportStopRequested(),
                      ),
                      child: const Text('Parar após este lote'),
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
                      Icons.check_circle_outline_rounded,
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

    final portfolio = context.watch<PortfolioBloc>().state;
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
                          final pState = context.read<PortfolioBloc>().state;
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
  const _MultiFormatExportTab({required this.onBusy});
  final ValueChanged<bool> onBusy;

  @override
  State<_MultiFormatExportTab> createState() => _MultiFormatExportTabState();
}

class _MultiFormatExportTabState extends State<_MultiFormatExportTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late final PortfolioExportCubit _exportCubit;

  @override
  void initState() {
    super.initState();
    _exportCubit = getIt.isRegistered<PortfolioExportCubit>()
        ? getIt<PortfolioExportCubit>()
        : PortfolioExportCubit(getIt<AiImportExportRepository>());
  }

  @override
  void dispose() {
    _exportCubit.close();
    super.dispose();
  }

  Future<void> _export(ExportFormat format) async {
    final portfolio = context.read<PortfolioBloc>().state;
    if (portfolio.readInProgress || portfolio.readFailed) return;
    await _exportCubit.export(
      snapshot: TransferExamples.enabled
          ? TransferExamples.snapshot
          : portfolio.snapshot,
      format: format,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final semantic = context.semanticColors;
    final portfolio = context.watch<PortfolioBloc>().state;

    final descriptions = <ExportFormat, String>{
      ExportFormat.xlsxMultiSheet:
          'Cinco abas com posições, extrato, proventos, produtos e metas.',
      ExportFormat.jsonBackup:
          'Dados da carteira em JSON. A importação exige revisão dos lançamentos.',
      ExportFormat.csvPosicoes: 'Posições e custo médio.',
      ExportFormat.csvExtrato: 'Lançamentos registrados, taxas e observações.',
      ExportFormat.csvProventos: 'Lançamentos de renda registrados.',
    };

    return BlocConsumer<PortfolioExportCubit, PortfolioExportState>(
      bloc: _exportCubit,
      listenWhen: (prev, next) =>
          (prev.exporting != null) != (next.exporting != null),
      listener: (_, state) => widget.onBusy(state.exporting != null),
      builder: (context, exportState) {
        final disabled =
            exportState.exporting != null ||
            portfolio.readInProgress ||
            portfolio.readFailed;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (TransferExamples.enabled)
              const Text(
                'Simulação local · exportação apenas de dados sintéticos',
              ),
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
                      onPressed: disabled ? null : () => _export(format),
                      icon: const Icon(LucideIcons.download, size: 16),
                      label: Text(
                        exportState.exporting == format
                            ? 'Preparando…'
                            : 'Exportar',
                      ),
                    ),
                    if (exportState.lastFormat == format &&
                        exportState.statusMessage != null) ...[
                      const SizedBox(height: 10),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          exportState.statusMessage!,
                          style: context.cntText.labelSemiBold.copyWith(
                            color: exportState.isError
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
            if (!TransferExamples.enabled && exportState.exporting == null)
              PortfolioResetDangerCard(
                key: ValueKey(context.watch<PortfolioBloc>().state.ownerId),
              ),
          ],
        );
      },
    );
  }
}

/// Seção segura para limpar toda a carteira e iniciar com dados reais (`POST /api/v1/portfolio/reset`).
class PortfolioResetDangerCard extends StatefulWidget {
  const PortfolioResetDangerCard({super.key});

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

    return BlocBuilder<PortfolioBloc, PortfolioState>(
      builder: (context, state) {
        final busy =
            state.status == PortfolioLoadStatus.refreshing ||
            state.status == PortfolioLoadStatus.loading ||
            state.readInProgress ||
            state.transactionStatus == PortfolioTransactionStatus.pending ||
            state.savingTargets;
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
                    : 'Se quiser uma cópia local, exporte o backup JSON antes de continuar. A cópia privada será verificada antes de remover posições, lançamentos, produtos e ajustes. Metas, notas e alertas serão mantidos. Digite ZERAR.',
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
                                  context.read<PortfolioBloc>().add(
                                    PortfolioResetRequested(
                                      confirmPhrase: _confirmController.text
                                          .trim(),
                                      preview: preview,
                                    ),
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
                                : 'Zerar Carteira',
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
              if (state.lastResetBackupJson?.isNotEmpty == true) ...[
                const SizedBox(height: 10),
                const Text(
                  'Backup da última exclusão disponível nesta sessão. Salve antes de sair.',
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      final uri = await FilePicker.saveFile(
                        fileName:
                            'backup-carteira-${DateTime.now().millisecondsSinceEpoch}.json',
                        bytes: utf8.encode(state.lastResetBackupJson!),
                        mimeType: 'application/json',
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          cntSnackBar(
                            uri == null && !kIsWeb ? 'Salvamento cancelado' : 'Backup preparado. Confira o destino escolhido.',
                            type: uri == null && !kIsWeb
                                ? CntNoticeType.info
                                : CntNoticeType.success,
                          ),
                        );
                      }
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          cntSnackBar(
                            'Não foi possível salvar o backup. Tente novamente.',
                            type: CntNoticeType.error,
                          ),
                        );
                      }
                    }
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
