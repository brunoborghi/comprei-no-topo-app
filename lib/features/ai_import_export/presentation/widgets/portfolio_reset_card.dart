part of 'smart_import_export_sheet.dart';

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
        final typed = _confirmController.text.trim();
        final locked = busy || unavailable;
        final backup = recovery.backupFor(state);
        return CntCardSurface(
          tone: CntCardTone.danger,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x3,
            children: [
              Row(
                spacing: CntSpace.x2,
                children: [
                  CntIcon(
                    restore ? LucideIcons.history : CntIcons.delete,
                    tone: CntTone.negative,
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        restore ? 'Restaurar carteira' : 'Zerar carteira',
                        style: t.sectionTitle,
                      ),
                    ),
                  ),
                  if (state.snapshot.revision != null)
                    CntBadge('Revisão ${state.snapshot.revision}'),
                ],
              ),
              CntReadingWidth(
                child: Text(
                  restore
                      ? 'A cópia privada só pode ser restaurada enquanto a carteira continuar vazia e dentro do prazo.'
                      : 'Se quiser uma cópia local, exporte o backup JSON antes de continuar. A cópia privada será verificada antes de remover posições, movimentações, produtos e ajustes. Metas, notas e alertas serão mantidos.',
                  style: t.body.copyWith(color: c.textSecondary),
                ),
              ),
              if (state.errorMessage != null)
                CntNotice(
                  type: CntNoticeType.error,
                  size: CntNoticeSize.sm,
                  message: state.errorMessage!,
                ),
              if (unavailable)
                CntNotice(
                  type: CntNoticeType.warning,
                  size: CntNoticeSize.sm,
                  message: preview == null
                      ? 'A cópia de segurança que permite desfazer a exclusão ainda não está pronta. Atualize a carteira para continuar.'
                      : 'Aguarde a confirmação dos dados antes de zerar a carteira.',
                ),
              CntTextField(
                key: const Key('portfolio_reset_confirm_field'),
                label: 'Digite $phrase para confirmar',
                controller: _confirmController,
                enabled: !locked,
                error: !locked && typed.isNotEmpty && !phrase.startsWith(typed)
                    ? 'Digite $phrase em letras maiúsculas.'
                    : null,
                onChanged: (value) => setState(
                  () => _confirmedPreview = value.trim() == phrase
                      ? preview
                      : null,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: CntButton.danger(
                  key: const Key('portfolio_reset_confirm_button'),
                  label: restore ? 'Restaurar' : 'Zerar carteira',
                  onPressed: _confirmedPreview != preview || locked
                      ? null
                      : () {
                          recovery.reset(
                            state,
                            confirmPhrase: typed,
                            preview: preview,
                          );
                          _confirmController.clear();
                          setState(() => _confirmedPreview = null);
                        },
                ),
              ),
              if (backup?.isNotEmpty == true) ...[
                const CntDivider(),
                Text(
                  'Backup da última exclusão disponível nesta sessão. Salve antes de sair.',
                  style: t.body.copyWith(color: c.textSecondary),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: CntButton.secondary(
                    label: 'Salvar backup JSON',
                    icon: CntIcons.download,
                    onPressed: widget.savingBackup
                        ? null
                        : () => context.read<FileExportBloc>().add(
                            ResetBackupRequested(backup!),
                          ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
