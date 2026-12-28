part of 'smart_import_export_sheet.dart';

class _MultiFormatExportTab extends StatefulWidget {
  const _MultiFormatExportTab({required this.inset});
  final EdgeInsets inset;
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
    final t = context.cntText;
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
    final (CntNoticeType, String)? result = switch (export.status) {
      FileExportStatus.failed => (
        CntNoticeType.error,
        export.failure?.message ?? 'Não foi possível exportar o arquivo.',
      ),
      FileExportStatus.cancelled => (
        CntNoticeType.info,
        'Exportação cancelada.',
      ),
      FileExportStatus.delivered => (
        CntNoticeType.success,
        'Arquivo preparado. Confira ${export.name} no destino escolhido.',
      ),
      FileExportStatus.unconfirmed => (
        CntNoticeType.info,
        'Arquivo preparado. Confira os downloads ou o destino escolhido.',
      ),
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
      padding: widget.inset,
      children: [
        if (TransferExamples.enabled)
          const Text('Simulação local · exportação apenas de dados sintéticos'),
        Text('Escolha o formato', style: t.sectionTitle),
        const SizedBox(height: CntSpace.x1),
        Text(
          'Os arquivos incluem valores pessoais mesmo quando ocultos na tela. CSV em português, separado por ponto e vírgula.',
          style: t.body.copyWith(color: context.cnt.textSecondary),
        ),
        if (portfolio.readFailed || portfolio.readInProgress)
          Padding(
            padding: const EdgeInsets.only(top: CntSpace.x3),
            child: CntNotice(
              type: portfolio.readFailed
                  ? CntNoticeType.warning
                  : CntNoticeType.info,
              size: CntNoticeSize.sm,
              message: portfolio.readFailed
                  ? 'Atualize a carteira antes de exportar.'
                  : 'Carregando carteira para exportação…',
            ),
          ),
        const SizedBox(height: CntSpace.x4),
        for (final format in ExportFormat.values) ...[
          CntLinkCard(
            icon: switch (format) {
              ExportFormat.xlsxMultiSheet => LucideIcons.fileSpreadsheet,
              ExportFormat.jsonBackup => LucideIcons.fileJson,
              _ => LucideIcons.fileText,
            },
            title: format.label,
            subtitle: descriptions[format],
            value: export.busy && export.format == format
                ? const Text('Preparando…')
                : null,
            enabled: !disabled,
            onTap: () => bloc.add(
              PortfolioFileRequested(
                TransferExamples.enabled
                    ? TransferExamples.snapshot
                    : portfolio.snapshot,
                format,
              ),
            ),
          ),
          if (export.format == format &&
              export.status == FileExportStatus.preparing)
            Align(
              alignment: Alignment.centerLeft,
              child: CntButton.ghost(
                label: 'Cancelar exportação',
                onPressed: () => bloc.add(const FileExportCancelled()),
              ),
            ),
          if (export.format == format && result != null)
            Padding(
              padding: const EdgeInsets.only(top: CntSpace.x2),
              child: CntNotice(
                type: result.$1,
                size: CntNoticeSize.sm,
                message: result.$2,
              ),
            ),
          const SizedBox(height: CntSpace.x2),
        ],
        const SizedBox(height: CntSpace.x4),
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
