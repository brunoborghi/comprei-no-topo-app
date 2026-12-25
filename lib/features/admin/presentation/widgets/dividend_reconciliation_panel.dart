import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/cubit/dividend_reconciliation_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class DividendReconciliationPanel extends StatefulWidget {
  const DividendReconciliationPanel({super.key});

  @override
  State<DividendReconciliationPanel> createState() =>
      _DividendReconciliationPanelState();
}

class _DividendReconciliationPanelState
    extends State<DividendReconciliationPanel> {
  final TextEditingController _tickerController = TextEditingController(
    text: 'PETR4',
  );

  @override
  void dispose() {
    _tickerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return BlocConsumer<
      DividendReconciliationCubit,
      DividendReconciliationState
    >(
      listenWhen: (previous, current) =>
          current.reconcileRequested && !previous.reconcileRequested,
      listener: (context, state) {
        context.read<PortfolioBloc>().add(const PortfolioReconcileRequested());
        context.read<DividendReconciliationCubit>().markReconcileHandled();
      },
      builder: (context, state) {
        return CntSectionCard(
          embedded: true,
          key: const Key('admin_dividend_reconciliation_card'),
          title: 'Conciliação de proventos por fonte',
          subtitle: 'Consulte as diferenças entre fontes e revise a prévia antes de confirmar a atualização dos dados compartilhados.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact =
                      constraints.maxWidth < 500 ||
                      MediaQuery.textScalerOf(context).scale(14) > 20;
                  return Flex(
                    direction: compact ? Axis.vertical : Axis.horizontal,
                    crossAxisAlignment: compact
                        ? CrossAxisAlignment.stretch
                        : CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        flex: compact ? 0 : 1,
                        child: CntFieldWell(
                          label: 'Ticker',
                          enabled: !state.busy,
                          child: TextField(
                            key: const Key('admin_dividend_ticker_field'),
                            controller: _tickerController,
                            enabled: !state.busy,
                            onChanged: context
                                .read<DividendReconciliationCubit>()
                                .editTicker,
                            textCapitalization: TextCapitalization.characters,
                            decoration: CntFieldWell.innerDecoration(
                              context,
                              hintText: 'PETR4',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12, height: 12),
                      FilledButton.icon(
                        key: const Key('admin_dividend_consult_button'),
                        style: state.diagnosis == null
                            ? null
                            : CntActionStyles.of(
                                context,
                                CntActionKind.secondary,
                              ),
                        onPressed: state.busy
                            ? null
                            : () {
                                CntHaptics.light();
                                context
                                    .read<DividendReconciliationCubit>()
                                    .diagnose(_tickerController.text);
                              },
                        icon: const Icon(LucideIcons.search),
                        label: Text(
                          state.status == DividendReconciliationStatus.loading
                              ? 'Consultando…'
                              : state.status ==
                                    DividendReconciliationStatus.failure
                              ? 'Consultar novamente'
                              : 'Consultar fontes',
                        ),
                      ),
                    ],
                  );
                },
              ),
              if (state.status == DividendReconciliationStatus.loading)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: context
                        .read<DividendReconciliationCubit>()
                        .cancelDiagnosis,
                    child: const Text('Cancelar consulta'),
                  ),
                ),
              if (state.status == DividendReconciliationStatus.confirming)
                const CntRefreshMark(
                  label: 'Gravando a janela compartilhada',
                  child: Text('Gravando a janela compartilhada…'),
                ),
              if (state.status == DividendReconciliationStatus.confirmed)
                Text(
                  'Janela gravada. Recálculo da carteira solicitado.',
                  style: t.labelSemiBold.copyWith(color: c.positive),
                ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  state.errorMessage!,
                  style: t.body.copyWith(color: c.negative),
                ),
              ],
              if (state.diagnosis != null ||
                  state.status == DividendReconciliationStatus.loading) ...[
                const SizedBox(height: 16),
                _SourceTable(diagnosis: state.diagnosis),
              ],
              if (state.diagnosis != null) ...[
                const SizedBox(height: 16),
                _EventColumns(diagnosis: state.diagnosis!),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final source in state.diagnosis!.sources)
                      Semantics(
                        selected: state.selectedSource == source.source,
                        child: OutlinedButton.icon(
                          key: Key('admin_dividend_choose_${source.source}'),
                          onPressed:
                              source.canWin &&
                                  state.diagnosis!.cacheAvailable &&
                                  !state.busy
                              ? () {
                                  CntHaptics.light();
                                  context
                                      .read<DividendReconciliationCubit>()
                                      .selectSource(source.source);
                                }
                              : null,
                          icon: Icon(
                            state.selectedSource == source.source
                                ? LucideIcons.circleCheck
                                : LucideIcons.circle,
                          ),
                          label: Text(
                            source.canWin
                                ? 'Escolher ${source.source.toUpperCase()}'
                                : '${source.source.toUpperCase()} indisponível',
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('admin_dividend_preview_button'),
                  style: state.preview == null
                      ? null
                      : CntActionStyles.of(context, CntActionKind.secondary),
                  onPressed: state.busy || state.selectedSource == null
                      ? null
                      : () {
                          CntHaptics.light();
                          context
                              .read<DividendReconciliationCubit>()
                              .previewSelected();
                        },
                  icon: const Icon(LucideIcons.eye),
                  label: const Text('Pré-visualizar janela'),
                ),
              ],
              if (state.status == DividendReconciliationStatus.previewing)
                const CntAreaSkeleton.custom(
                  label: 'Carregando prévia',
                  child: Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CntBone(.78, 16),
                        SizedBox(height: 8),
                        CntBone(.52, 12),
                        SizedBox(height: 16),
                        CntBone(.34, 14),
                        SizedBox(height: 8),
                        CntBone(.68, 12),
                      ],
                    ),
                  ),
                ),
              if (state.preview != null) ...[
                const SizedBox(height: 16),
                _PreviewBlock(preview: state.preview!),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const Key('admin_dividend_confirm_button'),
                  onPressed: state.busy || !state.preview!.canConfirm
                      ? null
                      : () {
                          CntHaptics.light();
                          context
                              .read<DividendReconciliationCubit>()
                              .confirmSelected();
                        },
                  icon: Icon(
                    !state.preview!.canConfirm
                        ? LucideIcons.lock
                        : LucideIcons.check,
                  ),
                  label: Text(
                    !state.preview!.canConfirm
                        ? 'Confirmação bloqueada'
                        : 'Confirmar gravação da janela',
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

class _SourceTable extends StatelessWidget {
  const _SourceTable({required this.diagnosis});

  final AdminDividendDiagnosis? diagnosis;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final diagnosis = this.diagnosis;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Fontes, dump e cache', style: t.labelSemiBold),
        const SizedBox(height: 8),
        if (diagnosis == null)
          const CntAreaSkeleton.custom(
            label: 'Consultando fontes',
            child: _SourcesLoading(),
          )
        else ...[
          for (final source in [...diagnosis.sources, diagnosis.dump])
            CntDataRow(
              child: Text(
                key: Key('admin_dividend_source_${source.source}'),
                '${source.source.toUpperCase()} · ${source.status} · ${source.elapsedMs} ms · ${source.truncated
                    ? 'Cobertura parcial · ${source.events.length} de ${source.eventCount} eventos. Gravação bloqueada.'
                    : source.status == 'ok'
                    ? '${source.eventCount} eventos · pagamento informado em ${source.paymentDateCoveragePct.toStringAsFixed(0)}% · última data ex ${source.lastExDate ?? '—'}'
                    : source.status == 'empty'
                    ? 'Sem eventos na consulta'
                    : source.status == 'not_applicable'
                    ? 'Não se aplica'
                    : 'Consulta inconclusiva'}',
                style: t.body,
              ),
            ),
          Text(
            'Cache · ${diagnosis.cacheStatus} · ${diagnosis.cacheElapsedMs} ms',
            style: t.body,
          ),
          if (!diagnosis.cacheAvailable)
            Text(
              'Cache indisponível. A comparação e a gravação estão bloqueadas.',
              style: t.body,
            ),
          if (diagnosis.cache != null)
            Text(
              key: const Key('admin_dividend_cache_row'),
              'CACHE · ${diagnosis.cache!.events.length} eventos · updatedAt ${diagnosis.cache!.updatedAt ?? '—'} · escolha ${diagnosis.cache!.chosenSource ?? '—'}',
              style: t.body,
            ),
        ],
      ],
    );
  }
}

class _EventColumns extends StatelessWidget {
  const _EventColumns({required this.diagnosis});

  final AdminDividendDiagnosis diagnosis;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final columns = <String, List<AdminCorporateEvent>>{
      for (final source in diagnosis.sources) source.source: source.events,
      'dump': diagnosis.dump.events,
      'cache': diagnosis.cache?.events ?? const [],
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final entry in columns.entries)
            Container(
              width: 220,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CntTableHeader(
                    inset: 8,
                    child: Text(entry.key.toUpperCase()),
                  ),
                  const SizedBox(height: 6),
                  if (entry.value.isEmpty) Text('Sem eventos', style: t.micro),
                  if (entry.value.length > 8)
                    Text('8 de ${entry.value.length} eventos', style: t.micro),
                  for (final (i, event) in entry.value.take(8).indexed)
                    CntDataRow(
                      index: i,
                      inset: 8,
                      child: Text(
                        '${event.exDate} · ${event.amountPerShare?.toStringAsFixed(4) ?? '—'} · pg ${event.paymentDate ?? 'sem paymentDate'}',
                        style: t.micro,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PreviewBlock extends StatelessWidget {
  const _PreviewBlock({required this.preview});

  final AdminDividendPreview preview;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final c = context.cnt;
    return Column(
      key: const Key('admin_dividend_preview_block'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Prévia ${preview.ticker} · ${preview.chosenSource.toUpperCase()} · janela ${preview.windowStart} até ${preview.windowEnd} · ${preview.proposedCount} eventos',
          style: t.labelSemiBold,
        ),
        if (preview.expiresAt != null)
          Text(
            'Válida até ${preview.expiresAt!.toLocal().toString().substring(0, 19)}',
            style: t.body,
          ),
        if (!preview.canConfirm && !preview.exceedsEventCap)
          Text(
            'Prévia sem versão válida ou com saídas sem reposição. Consulte novamente.',
            style: t.body,
          ),
        if (preview.exceedsEventCap)
          Text(
            'A consolidação ultrapassa 250 eventos. O histórico foi preservado.',
            style: t.body.copyWith(color: c.warning),
          ),
        const SizedBox(height: 8),
        Text('Saídas sem reposição', style: t.label),
        for (final event in preview.unreplacedExits)
          Text(
            '${event.exDate} · ${event.source} · ${event.label}',
            style: t.micro,
          ),
      ],
    );
  }
}

class _SourcesLoading extends StatelessWidget {
  const _SourcesLoading();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < 4; i++)
        const Padding(
          padding: EdgeInsets.only(top: 10),
          child: Row(
            children: [
              Expanded(flex: 2, child: CntBone(.8, 12)),
              Expanded(flex: 3, child: CntBone(.8, 12)),
              Expanded(flex: 5, child: CntBone(1, 12)),
            ],
          ),
        ),
      const SizedBox(height: 16),
      const CntBone(.42, 14),
    ],
  );
}
