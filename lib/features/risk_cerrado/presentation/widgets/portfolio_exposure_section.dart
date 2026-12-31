import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/portfolio_exposure_bloc.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/exposure_view.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/widgets/exposure_bars.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// O encaixe da exposição real na aba de risco, na grade das maiores exposições.
/// Nulo, não ocupa espaço nem conta como bloco da grade.
///
/// [ownerId] é nulo sem sessão. [waiting] guarda o lugar enquanto o resumo da
/// carteira carrega. O bloco da leitura vem da página, acima da grade.
Widget? portfolioExposureSlot(String? ownerId, {bool waiting = false}) =>
    ownerId == null || ScreenFactory.loadPortfolioExposure() == null
    ? null
    : PortfolioExposureSection(ownerId: ownerId, waiting: waiting);

/// Peso da carteira por empresa, setor e país, com os fundos abertos. Só há
/// percentuais: nada some com os valores ocultos.
class PortfolioExposureSection extends StatefulWidget {
  const PortfolioExposureSection({
    super.key,
    required this.ownerId,
    this.waiting = false,
  });

  final String ownerId;
  final bool waiting;

  @override
  State<PortfolioExposureSection> createState() =>
      _PortfolioExposureSectionState();
}

class _PortfolioExposureSectionState extends State<PortfolioExposureSection> {
  /// A revisão que a API publicou. Cotação nova não a muda.
  static int? _revision(PortfolioView view) => view.snapshot.wealthRevision;

  @override
  void initState() {
    super.initState();
    _request();
  }

  @override
  void didUpdateWidget(PortfolioExposureSection old) {
    super.didUpdateWidget(old);
    if (old.waiting != widget.waiting || old.ownerId != widget.ownerId) {
      _request();
    }
  }

  void _request({bool retry = false}) {
    if (widget.waiting) return;
    context.read<PortfolioExposureBloc>().add(
      PortfolioExposureRequested(
        widget.ownerId,
        revision: _revision(context.read<PortfolioFeed>().state),
        retry: retry,
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<PortfolioFeed, PortfolioView>(
        listenWhen: (before, now) => _revision(before) != _revision(now),
        listener: (_, _) => _request(),
        child:
            BlocSelector<
              PortfolioExposureBloc,
              PortfolioExposureState,
              ({
                bool waiting,
                bool loading,
                bool missing,
                bool failed,
                ExposureView? view,
              })
            >(
              selector: (state) => (
                waiting: state.waiting,
                loading: state.loading,
                missing: state.missing,
                failed: state.failure != null,
                view: state.data == null ? null : ExposureView.of(state.data!),
              ),
              builder: (context, state) {
                final view = state.view;
                final failure = state.failed
                    ? CntLoadFailure(
                        subject: 'a exposição',
                        stale: view != null,
                        retrying: state.loading,
                        cause: ConnectionScope.offlineOf(context)
                            ? 'Você está sem conexão.'
                            : null,
                        onRetry: () => _request(retry: true),
                      )
                    : null;
                return CntSectionCard(
                  title: CntTerm.exposicao.label,
                  subtitle: view?.subtitle,
                  // O botão cabe ao lado do título em qualquer largura.
                  minInlineWidth: 0,
                  action: CntIconButton(
                    tooltip: 'Entenda ${CntTerm.exposicao.label}',
                    icon: LucideIcons.circleQuestionMark,
                    size: CntControlSize.sm,
                    onPressed: () =>
                        showCntTermsHelp(context, CntTerm.exposicao.label, [
                          CntTerm.exposicao,
                          if (view?.hasFunds ?? false) CntTerm.cobertura,
                        ]),
                  ),
                  loadingPlaceholder: widget.waiting || state.waiting
                      ? const CntShapedSkeleton.table(
                          columns: [4, 2],
                          rows: ExposureView.maxCompanies,
                        )
                      : null,
                  footer: view == null ? null : _footer(context, view),
                  child: view != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: CntSpace.x4,
                          children: [?failure, ExposureBars(view)],
                        )
                      : failure ??
                            CntEmptyState(
                              kind: CntEmptyKind.unavailable,
                              size: CntStateSize.inline,
                              title: readingReasonLabel('not_available'),
                            ),
                );
              },
            ),
      );

  Widget? _footer(BuildContext context, ExposureView view) {
    final lines = [
      if (view.uncovered.isNotEmpty)
        'Sem composição: ${view.uncovered.join(', ')}.',
      if (view.references.isNotEmpty)
        'Referência: ${view.references.join(' · ')}.',
      for (final note in view.notes) '$note.',
    ];
    if (lines.isEmpty) return null;
    return CntReadingWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x1,
        children: [
          for (final line in lines) Text(line, style: context.cntText.caption),
        ],
      ),
    );
  }
}
