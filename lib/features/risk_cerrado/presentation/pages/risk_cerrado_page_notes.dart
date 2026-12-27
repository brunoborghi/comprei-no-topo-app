part of 'risk_cerrado_page.dart';

class _CerradoNotes extends StatefulWidget {
  const _CerradoNotes({
    required this.available,
    required this.enabled,
    required this.contribution,
    required this.tickerFilter,
  });

  final double available;
  final bool enabled;
  // The page retains the input across tab changes.
  final TextEditingController contribution, tickerFilter;

  @override
  State<_CerradoNotes> createState() => _CerradoNotesState();
}

class _CerradoNotesState extends State<_CerradoNotes> {
  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final bloc = context.read<RiskCerradoBloc>();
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
    final isDesktopTable = widget.available >= 900;
    final query = widget.tickerFilter.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? rows
        : rows
              .where(
                (item) =>
                    '${item.ticker} ${item.name}'.toLowerCase().contains(query),
              )
              .toList();

    return CntSectionCard(
      embedded: true,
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
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (state.notesStatus == CerradoNotesStatus.unavailable)
            TextButton(
              onPressed: () => bloc.add(const CerradoReloadRequested()),
              child: const Text('Recarregar notas'),
            ),
          if (state.notesStatus == CerradoNotesStatus.legacy)
            TextButton(
              onPressed: state.canImport && widget.enabled
                  ? () => bloc.add(const CerradoSaveRequested.importLocal())
                  : null,
              child: const Text('Importar notas locais'),
            ),
          if (rows.any((row) => row.score != 5))
            TextButton(
              onPressed: () => bloc.add(const CerradoNotesReset()),
              child: const Text('Redefinir notas para 5'),
            ),
          if (dirty)
            CntCancelButton(
              onPressed: () => bloc.add(const CerradoEditCancelled()),
              label: 'Cancelar edição',
            ),
          if (dirty || state.saving)
            FilledButton.icon(
              icon: Icon(state.saving ? LucideIcons.clock : LucideIcons.check),
              onPressed: state.canSave && widget.enabled
                  ? () => bloc.add(const CerradoSaveRequested())
                  : null,
              label: Text(state.saving ? 'Salvando…' : 'Salvar notas'),
            ),
          if (state.failure case final failure?)
            Text(failure.message, style: t.label.copyWith(color: c.negative)),
          if (state.writeStatus == CerradoWriteStatus.saved && !dirty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(LucideIcons.check, size: 14, color: c.positive),
                const SizedBox(width: 4),
                Text(
                  'Salvo',
                  style: t.labelSemiBold.copyWith(color: c.positive),
                ),
              ],
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 230,
                child: CntFieldWell(
                  label: 'Aporte simulado',
                  prefixText: r'R$',
                  errorText: parseContribution(widget.contribution.text) == null
                      ? 'Use 1.000,00 ou 0.'
                      : null,
                  child: TextField(
                    controller: widget.contribution,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    onChanged: (raw) {
                      bloc.add(
                        CerradoContributionChanged(parseContribution(raw) ?? 0),
                      );
                      setState(() {});
                    },
                    style: t.tableValue,
                    decoration: CntFieldWell.innerDecoration(
                      context,
                      hintText: "0,00",
                    ),
                  ),
                ),
              ),
              if (rows.length > 1)
                SizedBox(
                  width: widget.available < 550 ? double.infinity : 290,
                  child: TextField(
                    controller: widget.tickerFilter,
                    onChanged: (_) => setState(() {}),
                    style: t.body,
                    decoration: cntSearchDecoration(
                      context,
                      hintText: 'Buscar ativo ou empresa',
                      suffixIcon: widget.tickerFilter.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpar busca',
                              icon: const Icon(LucideIcons.x, size: 16),
                              onPressed: () =>
                                  setState(widget.tickerFilter.clear),
                            ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'O aporte é distribuído entre os ativos abaixo do peso ideal, sem simular vendas. A busca só filtra a lista.',
            style: t.label,
          ),
          const SizedBox(height: 16),
          if (state.empty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Adicione ativos à carteira para calcular o Diagrama do Cerrado.',
                textAlign: TextAlign.center,
                style: t.label,
              ),
            )
          else if (filtered.isEmpty)
            const Text('Nenhum ativo encontrado.')
          else if (isDesktopTable) ...[
            CntTableHeader(
              inset: 12,
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Text('ATIVO', style: CntTableHeader.style(context)),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'NOTA (1–10)',
                      style: CntTableHeader.style(context),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'PESO ATUAL',
                      textAlign: TextAlign.right,
                      style: CntTableHeader.style(context),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'PESO IDEAL',
                      textAlign: TextAlign.right,
                      style: CntTableHeader.style(context),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'DESVIO',
                      textAlign: TextAlign.right,
                      style: CntTableHeader.style(context),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'APORTE SUGERIDO',
                      textAlign: TextAlign.right,
                      style: CntTableHeader.style(context),
                    ),
                  ),
                  const SizedBox(width: 56),
                ],
              ),
            ),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 1, color: c.borderSubtle),
              itemBuilder: (_, idx) {
                final row = filtered[idx];
                final key = row.ticker.toUpperCase();
                final note = row.score;
                return _CerradoDesktopRow(
                  item: row,
                  note: note,
                  onNoteChanged: (n) => bloc.add(CerradoNoteEdited(key, n)),
                );
              },
            ),
          ] else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (_, _) =>
                  Divider(height: 16, color: c.borderSubtle),
              itemBuilder: (_, idx) {
                final row = filtered[idx];
                final key = row.ticker.toUpperCase();
                final note = row.score;
                return _CerradoMobileCard(
                  item: row,
                  note: note,
                  onNoteChanged: (n) => bloc.add(CerradoNoteEdited(key, n)),
                );
              },
            ),
        ],
      ),
    );
  }
}
