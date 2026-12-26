part of 'dados_de_mercado_widgets.dart';

/// Sub-aba `Central de Dumps` (8 datasets `.jsonl.zip` + upload + Cloud Sync).
class DumpsHubTab extends StatelessWidget {
  const DumpsHubTab({super.key});

  Future<bool> _confirm(BuildContext context, String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => CntActionDialog(
            icon: LucideIcons.database,
            title: 'Alterar dados compartilhados?',
            content: Text(message),
            primary: FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, true),
              icon: const Icon(LucideIcons.check),
              label: const Text('Confirmar atualização'),
            ),
          ),
        ) ??
        false;
  }

  Future<void> _refresh(BuildContext context) async {
    if (await _confirm(
          context,
          'Os snapshots de mercado serão atualizados para todos os investidores.',
        ) &&
        context.mounted &&
        context.read<AuthBloc>().state.isAdmin) {
      await context.read<MarketIntelligenceCubit>().refreshAdminSnapshots();
    }
  }

  Future<void> _pickAndUpload(
    BuildContext context, {
    String? datasetType,
  }) async {
    final cubit = context.read<MarketIntelligenceCubit>();
    final owner = context.read<AuthBloc>().state.session.profile.ownerId;
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['zip', 'jsonl'],
      );
      if (files.isEmpty) return;
      final file = files.first;
      if (!context.mounted ||
          !await _confirm(
            context,
            'O arquivo ${file.name} será enviado para a base compartilhada. Confira o conjunto de dados antes de prosseguir.',
          )) {
        return;
      }
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw const FormatException();
      }
      if (!context.mounted ||
          context.read<AuthBloc>().state.session.profile.ownerId != owner ||
          !context.read<AuthBloc>().state.isAdmin ||
          cubit.isClosed) {
        return;
      }

      await cubit.uploadDump(
        fileName: file.name,
        bytes: bytes,
        datasetType: datasetType,
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          cntSnackBar(
            "Falha ao abrir o arquivo. Confira o formato e tente novamente.",
            type: CntNoticeType.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final isAdmin = context.select<AuthBloc, bool>((b) => b.state.isAdmin);

    return BlocBuilder<MarketIntelligenceCubit, MarketIntelligenceState>(
      builder: (context, state) {
        final status = state.dumpStatus;
        final waiting = state.waitingFor(MarketSection.dumps);
        final busy = waiting || state.uploading || state.syncingCloud;

        return CntSectionCard(
          embedded: true,
          title: isAdmin
              ? 'Central de Dumps · ADMIN (.jsonl.zip)'
              : 'Central de Dumps (.jsonl.zip)',
          subtitle: status != null
              ? '${status.loadedCount} de ${status.totalSupported} datasets carregados · ${status.totalRecordsIndexed} registros indexados'
              : 'Dados compartilhados de mercado gerenciados pela API',
          action: isAdmin
              ? Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('admin_refresh_snapshots_button'),
                      onPressed: busy ? null : () => _refresh(context),
                      icon: const Icon(LucideIcons.cloudUpload, size: 15),
                      label: const Text('Atualizar Snapshots Globais'),
                    ),
                    FilledButton.icon(
                      key: const Key('admin_upload_dump_button'),
                      onPressed: busy ? null : () => _pickAndUpload(context),
                      icon: const Icon(LucideIcons.upload, size: 15),
                      label: Text(
                        state.uploading ? 'Enviando...' : 'Enviar Dump (.zip)',
                      ),
                    ),
                  ],
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isAdmin) ...[
                Container(
                  key: const Key('admin_restricted_notice'),
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: c.highContrast
                        ? Border.all(color: c.borderStrong)
                        : null,
                  ),
                  child: Text(
                    'A ingestão de dumps e atualização de snapshots globais é restrita a administradores.',
                    style: t.micro.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
              if (state.feedbackMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.positiveSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: c.highContrast
                        ? Border.all(color: c.positive)
                        : null,
                  ),
                  child: Text(
                    state.feedbackMessage!,
                    style: t.micro.copyWith(color: c.positive),
                  ),
                ),
              ],
              if (state.error != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: c.negativeSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: c.highContrast
                        ? Border.all(color: c.negative)
                        : null,
                  ),
                  child: Text(
                    state.error!,
                    style: t.micro.copyWith(color: c.negative),
                  ),
                ),
              ],
              if (busy && (!waiting || status != null)) const CntRefreshMark(),
              if (state.dumpsFailed && !waiting)
                CntLoadFailure(
                  subject: 'os arquivos de mercado',
                  stale: status != null,
                  onRetry: context.read<MarketIntelligenceCubit>().loadDumps,
                ),
              if (waiting && status == null)
                CntAreaSkeleton.custom(
                  label: 'Carregando dumps',
                  child: Column(
                    children: [
                      for (var i = 0; i < 4; i++) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            children: [
                              const SizedBox(width: 8, child: CntBone(1, 8)),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CntBone(.45, 18),
                                    SizedBox(height: 2),
                                    CntBone(.8, 14),
                                  ],
                                ),
                              ),
                              if (isAdmin)
                                const SizedBox(
                                  width: 88,
                                  child: CntBone(1, 40),
                                ),
                            ],
                          ),
                        ),
                        Divider(height: 1, color: c.borderSubtle),
                      ],
                    ],
                  ),
                )
              else if (status == null && state.dumpsFailed)
                const SizedBox.shrink()
              else if (status == null || status.datasets.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'Nenhum status de dump retornado pelo servidor.',
                    style: t.label.copyWith(color: c.textSecondary),
                  ),
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < status.datasets.length; i++) ...[
                      _DumpDatasetRow(
                        meta: status.datasets[i],
                        uploading: busy,
                        onUpload: isAdmin
                            ? () => _pickAndUpload(
                                context,
                                datasetType: status.datasets[i].key,
                              )
                            : null,
                      ),
                      if (i < status.datasets.length - 1)
                        Divider(height: 1, color: c.borderSubtle),
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DumpDatasetRow extends StatelessWidget {
  const _DumpDatasetRow({
    required this.meta,
    required this.uploading,
    required this.onUpload,
  });

  final DumpDatasetMetaEntity meta;
  final bool uploading;
  final VoidCallback? onUpload;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return CntDataRow(
      divider: false,
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: meta.loaded ? c.positive : c.borderStrong,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meta.label, style: t.bodySemiBold),
                const SizedBox(height: 2),
                Text(
                  meta.loaded
                      ? '${meta.recordCount} registros · ${meta.tickersIndexed} tickers · ${meta.fileName ?? meta.expectedFilePrefix}'
                      : meta.description.isNotEmpty
                      ? meta.description
                      : 'Aguardando ${meta.expectedFilePrefix}.jsonl.zip',
                  style: t.micro.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          if (onUpload != null) ...[
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: uploading ? null : onUpload,
              child: Text(meta.loaded ? 'Atualizar' : 'Importar'),
            ),
          ],
        ],
      ),
    );
  }
}
