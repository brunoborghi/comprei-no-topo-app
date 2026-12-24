import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/admin/domain/entities/admin_dividend_entities.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/cubit/dividend_reconciliation_cubit.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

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
          key: const Key('admin_dividend_reconciliation_card'),
          title: 'Conciliação de proventos por fonte',
          subtitle: 'Diagnóstico somente leitura, prévia da janela e confirmação explícita no cache compartilhado',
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
                      CntPressable(
                        key: const Key('admin_dividend_consult_button'),
                        onTap: state.busy
                            ? null
                            : () => context
                                  .read<DividendReconciliationCubit>()
                                  .diagnose(_tickerController.text),
                        child: Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(minHeight: 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: state.busy
                                ? c.borderSubtle
                                : c.primaryButtonBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            state.status == DividendReconciliationStatus.loading
                                ? 'Consultando…'
                                : state.status ==
                                      DividendReconciliationStatus.failure
                                ? 'Consultar novamente'
                                : 'Consultar fontes',
                            style: t.labelSemiBold.copyWith(
                              color: state.busy
                                  ? c.textSecondary
                                  : c.primaryButtonFg,
                            ),
                          ),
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
                      CntPressable(
                        key: Key('admin_dividend_choose_${source.source}'),
                        onTap:
                            source.canWin &&
                                state.diagnosis!.cacheAvailable &&
                                !state.busy
                            ? () => context
                                  .read<DividendReconciliationCubit>()
                                  .selectSource(source.source)
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: state.selectedSource == source.source
                                ? c.primarySoft
                                : c.surface,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: c.borderSubtle),
                          ),
                          child: Text(
                            source.canWin
                                ? 'Escolher ${source.source.toUpperCase()}'
                                : '${source.source.toUpperCase()} indisponível',
                            style: t.micro.copyWith(
                              color: source.canWin
                                  ? c.textPrimary
                                  : c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                CntPressable(
                  key: const Key('admin_dividend_preview_button'),
                  onTap: state.busy || state.selectedSource == null
                      ? null
                      : () => context
                            .read<DividendReconciliationCubit>()
                            .previewSelected(),
                  child: Text(
                    'Pré-visualizar janela',
                    style: t.labelSemiBold.copyWith(color: c.primary),
                  ),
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
                CntPressable(
                  key: const Key('admin_dividend_confirm_button'),
                  onTap: state.busy || !state.preview!.canConfirm
                      ? null
                      : () => context
                            .read<DividendReconciliationCubit>()
                            .confirmSelected(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: c.primaryButtonBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      !state.preview!.canConfirm
                          ? 'Confirmação bloqueada'
                          : 'Confirmar gravação da janela',
                      style: t.labelSemiBold.copyWith(color: c.primaryButtonFg),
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
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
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
                  Text(entry.key.toUpperCase(), style: t.labelSemiBold),
                  const SizedBox(height: 6),
                  if (entry.value.isEmpty) Text('Sem eventos', style: t.micro),
                  if (entry.value.length > 8)
                    Text('8 de ${entry.value.length} eventos', style: t.micro),
                  for (final event in entry.value.take(8))
                    Text(
                      '${event.exDate} · ${event.amountPerShare?.toStringAsFixed(4) ?? '—'} · pg ${event.paymentDate ?? 'sem paymentDate'}',
                      style: t.micro,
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
