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
    return BlocConsumer<DividendReconciliationCubit, DividendReconciliationState>(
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
          subtitle:
              'Diagnóstico somente leitura, prévia da janela e confirmação explícita no cache compartilhado',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: CntFieldWell(
                      label: 'Ticker',
                      child: TextField(
                        key: const Key('admin_dividend_ticker_field'),
                        controller: _tickerController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: CntFieldWell.innerDecoration(
                          context,
                          hintText: 'PETR4',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  CntPressable(
                    key: const Key('admin_dividend_consult_button'),
                    onTap: state.status == DividendReconciliationStatus.loading
                        ? null
                        : () => context
                              .read<DividendReconciliationCubit>()
                              .diagnose(_tickerController.text),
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
                        'Consultar fontes',
                        style: t.labelSemiBold.copyWith(
                          color: c.primaryButtonFg,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (state.errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  state.errorMessage!,
                  style: t.body.copyWith(color: c.negative),
                ),
              ],
              if (state.diagnosis != null) ...[
                const SizedBox(height: 16),
                _SourceTable(diagnosis: state.diagnosis!),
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
                        onTap: source.canWin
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
                  onTap: state.selectedSource == null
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
              if (state.preview != null) ...[
                const SizedBox(height: 16),
                _PreviewBlock(preview: state.preview!),
                const SizedBox(height: 12),
                CntPressable(
                  key: const Key('admin_dividend_confirm_button'),
                  onTap:
                      state.status == DividendReconciliationStatus.confirming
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
                      'Confirmar gravação da janela',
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

  final AdminDividendDiagnosis diagnosis;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final rows = [...diagnosis.sources, diagnosis.dump];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Fontes, dump e cache', style: t.labelSemiBold),
        const SizedBox(height: 8),
        for (final source in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              key: Key('admin_dividend_source_${source.source}'),
              '${source.source.toUpperCase()} · ${source.status} · ${source.elapsedMs} ms · ${source.eventCount} eventos · paymentDate ${source.paymentDateCoveragePct.toStringAsFixed(0)}% · último exDate ${source.lastExDate ?? '—'}',
              style: t.body,
            ),
          ),
        if (diagnosis.cache != null)
          Text(
            key: const Key('admin_dividend_cache_row'),
            'CACHE · ${diagnosis.cache!.events.length} eventos · updatedAt ${diagnosis.cache!.updatedAt ?? '—'} · escolha ${diagnosis.cache!.chosenSource ?? '—'}',
            style: t.body,
          ),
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
          'Prévia ${preview.chosenSource.toUpperCase()} · janela ${preview.windowStart} até ${preview.windowEnd} · ${preview.proposedCount} eventos',
          style: t.labelSemiBold,
        ),
        if (preview.exceedsEventCap)
          Text(
            'Aviso: o merge proposto ultrapassa 250 eventos.',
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
