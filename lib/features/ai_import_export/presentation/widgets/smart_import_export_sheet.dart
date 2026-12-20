import 'package:comprei_no_topo_app/core/di/injection.dart';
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
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Central de Importação Inteligente (JSON/CSV/XLSX com revisão Novo/Duplicado/Conflito)
/// e Exportação Multi-Formato (XLSX 5 abas, CSV PT-BR, Backup JSON).
class SmartImportExportSheet extends StatelessWidget {
  const SmartImportExportSheet({super.key});

  static Future<void> show(BuildContext context) {
    final isMobile =
        MediaQuery.sizeOf(context).width < AppLayoutTokens.tabletMinWidth;

    final content = BlocProvider<SmartImportBloc>(
      create: (_) => getIt<SmartImportBloc>(),
      child: const SmartImportExportSheet(),
    );

    if (isMobile) {
      return showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        useRootNavigator: true,
        builder: (_) => CntBottomSheetContainer(
          minBottomPadding: 8,
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.86,
            child: content,
          ),
        ),
      );
    }

    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: context.cnt.card,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: context.cnt.borderStrong, width: 1),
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

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Importação Inteligente & Exportação',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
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
              Tab(text: 'Importar (XLSX / CSV / JSON)'),
              Tab(text: 'Exportar Carteira'),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [
                _SmartImportTab(),
                _MultiFormatExportTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmartImportTab extends StatelessWidget {
  const _SmartImportTab();

  Future<void> _pickFile(BuildContext context) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx', 'xls', 'csv', 'json'],
    );
    if (files.isEmpty) return;
    final file = files.first;
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty || !context.mounted) return;

    final snapshot = context.read<PortfolioBloc>().state.snapshot;
    context.read<SmartImportBloc>().add(
          SmartImportFileSelected(
            fileName: file.name,
            bytes: bytes,
            existingSnapshot: snapshot,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return BlocBuilder<SmartImportBloc, SmartImportState>(
      builder: (context, state) {
        return switch (state) {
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
                      'Importe planilhas Excel, CSV ou Backup JSON',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Backups nativos do Comprei no Topo são restaurados sem IA. Planilhas externas são mapeadas com prévia editável anti-duplicidade.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => _pickFile(context),
                      icon: const Icon(Icons.folder_open_rounded),
                      label: const Text('Selecionar arquivo'),
                    ),
                  ],
                ),
              ),
            ),
          SmartImportReadingFile(:final fileName) ||
          SmartImportAnalyzingWithAi(:final fileName) =>
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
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
                            final snap =
                                context.read<PortfolioBloc>().state.snapshot;
                            context.read<SmartImportBloc>().add(
                                  SmartImportRetryAiRequested(
                                    existingSnapshot: snap,
                                  ),
                                );
                          },
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Tentar novamente com IA'),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            final snap =
                                context.read<PortfolioBloc>().state.snapshot;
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
                  const CircularProgressIndicator(),
                  const SizedBox(height: 14),
                  Text(
                    totalChunks > 1
                        ? 'Gravando $totalRows registros (Lote $currentChunk/$totalChunks)...'
                        : 'Gravando $totalRows registros em lote...',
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
                      '$importedCount itens importados • $ignoredCount ignorados (anti-duplicidade).',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        final pState = context.read<PortfolioBloc>().state;
                        context.read<PortfolioBloc>().add(
                              PortfolioSubscriptionRequested(
                                ownerId: pState.ownerId,
                                isAuthenticated: pState.isAuthenticated,
                              ),
                            );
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
                      onPressed: () => context
                          .read<SmartImportBloc>()
                          .add(const SmartImportReset()),
                      child: const Text('Escolher outro arquivo'),
                    ),
                  ],
                ),
              ),
            ),
        };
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

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Wrap(
            spacing: 16,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                state.sourceLabel,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                'Novos: ${state.newCount} • Duplicados: ${state.duplicateCount} • Conflitos: ${state.conflictCount}',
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
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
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
                                  row.matchStatus.label,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: sColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                Text(
                                  '${row.date} • ${row.type.label}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${AppFormatters.brl(row.totalBrl)} • ${row.reason}',
                              style: Theme.of(context).textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<ImportRowAction>(
                        value: row.action,
                        underline: const SizedBox.shrink(),
                        items: ImportRowAction.values
                            .map(
                              (a) => DropdownMenuItem(
                                value: a,
                                child: Text(a.label),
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
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => context
                    .read<SmartImportBloc>()
                    .add(const SmartImportReset()),
                child: const Text('Cancelar'),
              ),
              FilledButton.icon(
                onPressed: state.actionableCount == 0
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
                label: Text('Confirmar (${state.actionableCount} itens)'),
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
  bool _exporting = false;
  String? _statusMessage;

  Future<void> _export(ExportFormat format) async {
    setState(() {
      _exporting = true;
      _statusMessage = null;
    });

    final snapshot = context.read<PortfolioBloc>().state.snapshot;
    final repo = getIt<AiImportExportRepository>();
    final result = await repo.exportPortfolio(
      snapshot: snapshot,
      format: format,
    );

    if (!mounted) return;
    setState(() {
      _exporting = false;
      _statusMessage = result.fold(
        onSuccess: (fileName) => 'Arquivo "$fileName" exportado com sucesso.',
        onFailure: (f) => f.message,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Escolha o formato de exportação local',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          'Compatível com Microsoft Excel brasileiro (UTF-8 BOM + ponto e vírgula) e restauração 1-clique em JSON.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        for (final format in ExportFormat.values) ...[
          Card(
            child: ListTile(
              onTap: _exporting ? null : () => _export(format),
              leading: Icon(
                format == ExportFormat.xlsxMultiSheet
                    ? Icons.table_chart_outlined
                    : (format == ExportFormat.jsonBackup
                        ? Icons.data_object_rounded
                        : Icons.description_outlined),
                color: semantic.primary,
              ),
              title: Text(
                format.label,
                style: context.cntText.bodySemiBold,
              ),
              trailing: OutlinedButton(
                onPressed: _exporting ? null : () => _export(format),
                child: const Text('Exportar'),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (_statusMessage != null) ...[
          const SizedBox(height: 10),
          Text(
            _statusMessage!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: semantic.positive,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
        const SizedBox(height: 24),
        const PortfolioResetDangerCard(),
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
  bool _canConfirm = false;

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final valid = value.trim() == 'ZERAR';
    if (valid != _canConfirm) {
      setState(() => _canConfirm = valid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;

    return BlocBuilder<PortfolioBloc, PortfolioState>(
      builder: (context, state) {
        final busy = state.status == PortfolioLoadStatus.refreshing;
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
                  Icon(LucideIcons.trash2, size: 16, color: c.negative),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Zerar Carteira (Modo Dados Reais)',
                      style: t.bodySemiBold.copyWith(color: c.negative),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Remove todos os ativos, transações e produtos customizados da sua carteira na nuvem após gerar um backup JSON automático. Digite ZERAR para liberar.',
                style: t.micro.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('portfolio_reset_confirm_field'),
                      controller: _confirmController,
                      onChanged: _onChanged,
                      decoration: InputDecoration(
                        hintText: 'Digite ZERAR',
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
                    onPressed: (_canConfirm && !busy)
                        ? () {
                            context.read<PortfolioBloc>().add(
                                  PortfolioResetRequested(
                                    confirmPhrase: _confirmController.text.trim(),
                                  ),
                                );
                            _confirmController.clear();
                            setState(() => _canConfirm = false);
                          }
                        : null,
                    child: Text(busy ? 'Limpando...' : 'Zerar Carteira'),
                  ),
                ],
              ),
              if (state.lastResetBackupJson != null) ...[
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: state.lastResetBackupJson!),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Backup JSON copiado para a área de transferência.'),
                      ),
                    );
                  },
                  icon: const Icon(LucideIcons.copy, size: 14),
                  label: const Text('Copiar Backup JSON Gerado'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
