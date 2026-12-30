import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/news_focus_bloc.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// A frase que abre Notícias e o Boletim Focus, com o intervalo até o conteúdo.
/// Nas demais seções não ocupa espaço.
class PanoramaLead extends StatelessWidget {
  const PanoramaLead(this.section, {super.key, required this.briefingHeadline});

  final PanoramaSection section;

  /// A manchete do resumo do dia, ou nulo sem resumo.
  final ValueListenable<String?> briefingHeadline;

  @override
  Widget build(BuildContext context) => switch (section) {
    PanoramaSection.noticias => ValueListenableBuilder(
      valueListenable: briefingHeadline,
      builder: (context, headline, _) {
        final fromAi = newsHeadlineLead(headline);
        return fromAi.isEmpty
            ? _select(
                _newsCount,
                waiting: (state) =>
                    state.allNews.isEmpty &&
                    (state.status == NewsFocusStatus.initial ||
                        state.status == NewsFocusStatus.loading),
              )
            : _line(context, fromAi, label: aiLeadLabel);
      },
    ),
    PanoramaSection.focus => _select(
      _focus,
      waiting: (state) =>
          state.focusIndicators.isEmpty &&
          (state.focusPending || state.status == NewsFocusStatus.initial),
    ),
    _ => const SizedBox.shrink(),
  };

  Widget _select(
    CntReadout Function(NewsFocusState) selector, {
    required bool Function(NewsFocusState) waiting,
  }) =>
      BlocSelector<
        NewsFocusBloc,
        NewsFocusState,
        ({CntReadout lead, bool waiting})
      >(
        selector: (state) => (lead: selector(state), waiting: waiting(state)),
        builder: (context, state) =>
            _line(context, state.lead, waiting: state.waiting),
      );

  Widget _line(
    BuildContext context,
    CntReadout lead, {
    String? label,
    bool waiting = false,
  }) => switch (waiting
      ? CntLeadLine.waiting()
      : CntLeadLine.optional(lead, label: label)) {
    final line? => Padding(
      padding: EdgeInsets.only(bottom: context.cntDensity.sectionGap),
      child: line,
    ),
    null => const SizedBox.shrink(),
  };
}

CntReadout _newsCount(NewsFocusState state) => newsCountLead(
  total: state.allNews.length,
  aboutPortfolio: state.portfolioNewsCount,
);

/// As projeções para o ano da consulta. A série ilustrativa não é do Focus e
/// fica sem frase.
CntReadout _focus(NewsFocusState state) {
  if (state.focusSource == 'reference') return CntReadout.none;
  final year =
      (DateTime.tryParse(state.focusUpdatedAt)?.toLocal() ?? clock.now()).year;
  double? projected(String name) {
    for (final indicator in state.focusIndicators) {
      if (indicator.name.trim().toLowerCase() != name) continue;
      for (final entry in indicator.visibleHorizons) {
        if (entry.year == '$year') return entry.value;
      }
    }
    return null;
  }

  return focusLead(
    year: year,
    selicPct: projected('selic'),
    ipcaPct: projected('ipca'),
  );
}
