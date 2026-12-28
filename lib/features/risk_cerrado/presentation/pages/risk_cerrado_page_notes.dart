part of 'risk_cerrado_page.dart';

class _CerradoNotes extends StatefulWidget {
  const _CerradoNotes({
    required this.enabled,
    required this.contribution,
    required this.onContribution,
    required this.tickerFilter,
  });

  final bool enabled;

  /// A página guarda os dois ao trocar de aba.
  final double? contribution;
  final ValueChanged<double?> onContribution;
  final TextEditingController tickerFilter;

  @override
  State<_CerradoNotes> createState() => _CerradoNotesState();
}

class _CerradoNotesState extends State<_CerradoNotes> {
  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final bloc = context.read<RiskCerradoBloc>();
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    final state = context.select((RiskCerradoBloc bloc) {
      final notes = bloc.state;
      return (
        empty: notes.summary?.cerradoAllocations.isEmpty ?? true,
        rows: notes.rows,
        dirty: notes.dirty,
        saving: notes.saving,
        notesStatus: notes.notesStatus,
        writeStatus: notes.writeStatus,
        canSave: notes.canSave,
        canImport: notes.canImport,
        failure: notes.failure,
      );
    });
    final dirty = state.dirty;
    final rows = state.rows;
    final query = widget.tickerFilter.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? rows
        : rows
              .where(
                (item) =>
                    '${item.ticker} ${item.name}'.toLowerCase().contains(query),
              )
              .toList();

    final scale = rows.fold<double>(
      0,
      (most, row) =>
          math.max(most, math.max(row.currentWeightPct, row.idealWeightPct)),
    );

    return CntSectionCard(
      title: 'Diagrama do Cerrado',
      subtitle: switch (state.notesStatus) {
        CerradoNotesStatus.unavailable =>
          'Notas sem confirmação. Recarregue antes de salvar.',
        CerradoNotesStatus.loading => 'Consultando notas da conta…',
        CerradoNotesStatus.legacy =>
          'Notas locais encontradas. Confirme a importação para enviá-las.',
        CerradoNotesStatus.confirmed when dirty =>
          'Revise a prévia. As notas só serão alteradas após a confirmação.',
        CerradoNotesStatus.confirmed => 'Notas de 1 a 10 definem os pesos ideais. As metas por classe são independentes.',
        CerradoNotesStatus.local => 'Notas de 1 a 10 definem pesos proporcionais por ativo. A prévia não altera as metas por classe.',
      },
      action: Wrap(
        spacing: CntSpace.x2,
        runSpacing: CntSpace.x2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (state.notesStatus == CerradoNotesStatus.unavailable)
            CntButton.ghost(
              label: 'Recarregar notas',
              onPressed: () => bloc.add(const CerradoReloadRequested()),
            ),
          if (state.notesStatus == CerradoNotesStatus.legacy)
            CntButton.ghost(
              label: 'Importar notas locais',
              onPressed: state.canImport && widget.enabled
                  ? () => bloc.add(const CerradoSaveRequested.importLocal())
                  : null,
            ),
          if (rows.any((row) => row.score != 5))
            CntButton.ghost(
              label: 'Redefinir notas para 5',
              onPressed: () => bloc.add(const CerradoNotesReset()),
            ),
          if (dirty)
            CntCancelButton(
              onPressed: () => bloc.add(const CerradoEditCancelled()),
              label: 'Cancelar edição',
            ),
          if (dirty || state.saving)
            CntButton(
              label: state.saving ? 'Salvando…' : 'Salvar notas',
              icon: state.saving ? LucideIcons.clock : LucideIcons.check,
              onPressed: state.canSave && widget.enabled
                  ? () => bloc.add(const CerradoSaveRequested())
                  : null,
            ),
          if (state.writeStatus == CerradoWriteStatus.saved && !dirty)
            const CntBadge(
              'Salvo',
              tone: CntTone.positive,
              variant: CntBadgeVariant.dot,
            ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final width =
              box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
          final wide = width >= 860;
          // É dinheiro: com valores ocultos, o campo só diz que existe.
          final contribution = masked
              ? const CntFieldWell(
                  label: 'Aporte simulado',
                  readOnly: true,
                  child: CntMaskedValue('—'),
                )
              : CntNumberField(
                  label: 'Aporte simulado',
                  value: widget.contribution,
                  reserveMessage: false,
                  error: widget.contribution == null
                      ? 'Use 1.000,00 ou 0.'
                      : null,
                  onChanged: (value) {
                    bloc.add(CerradoContributionChanged(value ?? 0));
                    widget.onContribution(value);
                  },
                );
          final search = CntSearchField(
            controller: widget.tickerFilter,
            hint: 'Buscar ativo ou empresa',
            onChanged: (_) => setState(() {}),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x4,
            children: [
              if (state.failure case final failure?)
                CntNotice(type: CntNoticeType.error, message: failure.message),
              if (width < 520) ...[
                contribution,
                if (rows.length > 1) search,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: CntSpace.x4,
                  children: [
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 240),
                        child: contribution,
                      ),
                    ),
                    if (rows.length > 1)
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 320),
                          child: search,
                        ),
                      ),
                  ],
                ),
              Text(
                'O aporte é distribuído entre os ativos abaixo do peso ideal, sem simular vendas. A busca só filtra a lista.',
                style: t.label,
              ),
              if (state.empty)
                const CntEmptyState(
                  size: CntStateSize.inline,
                  title: 'Adicione ativos à carteira para calcular o Diagrama do Cerrado',
                )
              else if (filtered.isEmpty)
                CntEmptyState(
                  kind: CntEmptyKind.filtered,
                  size: CntStateSize.inline,
                  title: 'Nenhum ativo encontrado',
                  onAction: () => setState(widget.tickerFilter.clear),
                )
              else
                CntPagedList<CerradoAssetAllocation>(
                  items: filtered,
                  filterKey: query,
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  header: wide
                      ? CntTableHeader(
                          child: _noteColumns(
                            asset: const Text('Ativo'),
                            note: const Text('Nota de 1 a 10'),
                            weight: const Text('Peso atual e ideal'),
                            gap: const Text('Desvio'),
                            contribution: const Text('Aporte sugerido'),
                          ),
                        )
                      : null,
                  itemBuilder: (_, row, i) => CntDataRow(
                    divider: i < filtered.length - 1,
                    child: _CerradoRow(
                      key: ValueKey(row.ticker),
                      item: row,
                      wide: wide,
                      scale: scale,
                      onNoteChanged: (n) => bloc.add(
                        CerradoNoteEdited(row.ticker.toUpperCase(), n),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
