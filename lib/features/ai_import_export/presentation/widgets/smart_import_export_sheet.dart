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
    final semantic = context.semanticColors;

    final account = context.select<PortfolioBloc, (String, bool)>(
      (b) => (b.state.ownerId, b.state.isAuthenticated),
    );
    return DefaultTabController(
      key: ValueKey(account),
      length: 2,
      child: Column(
        children: [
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
          TabBar(
            dividerColor: semantic.borderSubtle,
            indicatorColor: semantic.primary,
            labelColor: semantic.primary,
            unselectedLabelColor: semantic.textSecondary,
            tabs: const [
              Tab(text: 'Importar'),
              Tab(text: 'Exportar'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                if (importFactory == null)
                  const _SmartImportTab()
                else
                  _ImportInitializer(factory: importFactory!),
                const _MultiFormatExportTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Initialization belongs only to Import. A missing or failing dependency
// cannot prevent the independent export tab from building.
class _ImportInitializer extends StatefulWidget {
  const _ImportInitializer({required this.factory});
  final SmartImportBloc Function() factory;
  @override
  State<_ImportInitializer> createState() => _ImportInitializerState();
}

class _ImportInitializerState extends State<_ImportInitializer>
    with AutomaticKeepAliveClientMixin {
  SmartImportBloc? _bloc;
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() {
    try {
      _bloc = widget.factory();
    } catch (_) {
      _bloc = null;
    }
  }

  @override
  void dispose() {
    _bloc?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bloc = _bloc;
    if (bloc != null) {
      return BlocProvider.value(value: bloc, child: const _SmartImportTab());
    }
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

class _SmartImportTab extends StatefulWidget {
  const _SmartImportTab();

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
      if (mounted) setState(() => _picking = false);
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
                    icon: const Icon(Icons.folder_open_rounded),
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
          SmartImportAnalyzingWithAi(:final fileName) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: CntAreaSkeleton.compact(
                    label: 'Preparando prévia',
                    rows: 3,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  state is SmartImportReadingFile
                      ? 'Lendo $fileName localmente...'
                      : 'Mapeando colunas de $fileName com IA...',
                ),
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
                  LinearProgressIndicator(
                    value: totalChunks > 1
                        ? (currentChunk - 1) / totalChunks
                        : null,
                  ),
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

    Color statusColor(ImportMatchStatus s) => switch (s) {
      ImportMatchStatus.novo => semantic.positive,
      ImportMatchStatus.duplicado => semantic.textSecondary,
      ImportMatchStatus.conflito => semantic.warning,
    };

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
            itemBuilder: (context, index) {
              final row = state.rows[index];
              final sColor = statusColor(row.matchStatus);

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                row.ticker,
                                style: AppTypography.mono(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: semantic.textPrimary,
                                ),
                              ),
                              Text(
                                'Linha ${(state.checkpoint?.processed ?? 0) + index + 1} · ${row.matchStatus.label}',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: sColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              Text(
                                '${row.date.isEmpty ? 'Data inválida' : CntFormat.dateBr(row.date)} · ${row.type.label} · ${row.currency.code}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${row.currency.code == 'USD' ? AppFormatters.usd(row.totalBrl) : AppFormatters.brl(row.totalBrl)} · ${row.reason}',
                            style: Theme.of(context).textTheme.bodySmall,
                            softWrap: true,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      DropdownButton<ImportRowAction>(
                        isExpanded: true,
                        hint: const Text('Escolha uma ação'),
                        value: row.action == ImportRowAction.revisar
                            ? null
                            : row.action == ImportRowAction.mesclar
                            ? ImportRowAction.ignorar
                            : row.action,
                        underline: const SizedBox.shrink(),
                        items:
                            const [
                                  ImportRowAction.importar,
                                  ImportRowAction.ignorar,
                                ]
                                .map(
                                  (a) => DropdownMenuItem(
                                    value: a,
                                    child: Text(
                                      a == ImportRowAction.importar &&
                                              row.matchStatus !=
                                                  ImportMatchStatus.novo
                                          ? 'Importar como distinta'
                                          : a.label,
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged: (nextAction) {
                          if (nextAction != null) {
                            context.read<SmartImportBloc>().add(
                              SmartImportRowUpdated(
                                row.copyWith(action: nextAction),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Divider(color: semantic.borderSubtle, height: 1),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.end,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (_sample) const Text('Simulação local · sem gravação'),
              if (state.unresolved > 0)
                Text(
                  'Escolha importar ou ignorar em ${state.unresolved} linha(s).',
                ),
              if (blocked) const Text('Atualize a carteira antes de importar.'),
              TextButton(
                onPressed: () => context.read<SmartImportBloc>().add(
                  const SmartImportReset(),
                ),
                child: const Text('Cancelar'),
              ),
              FilledButton.icon(
                onPressed:
                    _sample ||
                        blocked ||
                        state.unresolved > 0 ||
                        (state.actionableCount == 0 && state.checkpoint == null)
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
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(
                  state.checkpoint == null
                      ? 'Importar (${state.actionableCount})'
                      : 'Retomar (${state.actionableCount})',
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

class _MultiFormatExportTabState extends State<_MultiFormatExportTab> {
  ExportFormat? _exporting;
  bool _error = false;
  ExportFormat? _lastFormat;
  String? _statusMessage;
  Future<void> _export(ExportFormat format) async {
    if (_exporting != null) return;
    final portfolio = context.read<PortfolioBloc>().state;
    if (portfolio.readInProgress || portfolio.readFailed) return;
    setState(() {
      _exporting = format;
      _lastFormat = format;
      _statusMessage = null;
      _error = false;
    });
    try {
      final result = await getIt<AiImportExportRepository>().exportPortfolio(
        snapshot: TransferExamples.enabled
            ? TransferExamples.snapshot
            : portfolio.snapshot,
        format: format,
      );
      if (!mounted) return;
      setState(() {
        _statusMessage = result.fold(
          onSuccess: (name) =>
              'Arquivo preparado: $name. Confira os downloads ou o destino escolhido.',
          onFailure: (failure) {
            _error = failure.message != 'Exportação cancelada.';
            return failure.message;
          },
        );
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = true;
          _statusMessage = 'Falha ao preparar o arquivo. Tente novamente.';
        });
      }
    } finally {
      if (mounted) setState(() => _exporting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    final portfolio = context.watch<PortfolioBloc>().state;
    final disabled =
        _exporting != null || portfolio.readInProgress || portfolio.readFailed;

    final descriptions = <ExportFormat, String>{
      ExportFormat.xlsxMultiSheet:
          'Cinco abas com posições, extrato, proventos, produtos e metas.',
      ExportFormat.jsonBackup: 'Dados da carteira em JSON. A importação exige revisão dos lançamentos.',
      ExportFormat.csvPosicoes: 'Posições e custo médio.',
      ExportFormat.csvExtrato: 'Lançamentos registrados, taxas e observações.',
      ExportFormat.csvProventos: 'Lançamentos de renda registrados.',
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
          const CntAreaSkeleton.compact(label: 'Carregando carteira', rows: 3)
        else ...[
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
                      _exporting == format ? 'Preparando…' : 'Exportar',
                    ),
                  ),
                  if (_lastFormat == format && _statusMessage != null) ...[
                    const SizedBox(height: 10),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _statusMessage!,
                        style: context.cntText.labelSemiBold.copyWith(
                          color: _error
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
        ],

        const SizedBox(height: 16),
        if (!TransferExamples.enabled && _exporting == null)
          Material(
            color: Colors.transparent,
            child: ExpansionTile(
              title: const Text('Gerenciar dados da carteira'),
              subtitle: const Text('Backup e exclusão de dados'),
              children: [
                PortfolioResetDangerCard(
                  key: ValueKey(context.watch<PortfolioBloc>().state.ownerId),
                ),
              ],
            ),
          ),
      ],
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
                    : 'A cópia privada será verificada antes de remover posições, lançamentos, produtos e ajustes. Metas, notas e alertas serão mantidos. Digite ZERAR.',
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
              Row(
                children: [
                  Expanded(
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
                      decoration: InputDecoration(
                        hintText: 'Digite $phrase',
                        isDense: true,
                        filled: true,
                        fillColor: c.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: c.borderStrong),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    key: const Key('portfolio_reset_confirm_button'),
                    style: FilledButton.styleFrom(
                      backgroundColor: c.negative,
                      foregroundColor: Colors.white,
                    ),
                    onPressed:
                        (_confirmedPreview == preview && !busy && !unavailable)
                        ? () {
                            context.read<PortfolioBloc>().add(
                              PortfolioResetRequested(
                                confirmPhrase: _confirmController.text.trim(),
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
                ],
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
                          SnackBar(
                            content: Text(
                              uri == null && !kIsWeb ? 'Salvamento cancelado' : 'Backup preparado. Confira o destino escolhido.',
                            ),
                          ),
                        );
                      }
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Não foi possível salvar o backup. Tente novamente.',
                            ),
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
