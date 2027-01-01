import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_timeline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/journey_surfaces.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_blocks.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_index.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_slides.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_year_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A aba Retrospectiva: o ano escolhido no palco, o índice e os marcos dele. É
/// um sliver, para `CntPageScaffold.slivers`.
class JourneyRetrospectiveTab extends StatefulWidget {
  const JourneyRetrospectiveTab({
    super.key,
    required this.years,
    required this.year,
    required this.onYearChanged,
    required this.onShare,
    this.sharing = false,
  });

  /// Em ordem crescente. Nunca vazio.
  final List<JourneyYearView> years;
  final int year;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<JourneyYearView> onShare;
  final bool sharing;

  @override
  State<JourneyRetrospectiveTab> createState() =>
      _JourneyRetrospectiveTabState();
}

class _JourneyRetrospectiveTabState extends State<JourneyRetrospectiveTab> {
  var _slide = 0;

  @override
  void didUpdateWidget(JourneyRetrospectiveTab old) {
    super.didUpdateWidget(old);
    if (widget.year != old.year) _slide = 0;
  }

  void _pickSlide(int slide) => setState(() => _slide = slide);

  @override
  Widget build(BuildContext context) {
    final years = widget.years;
    final year = years.firstWhere(
      (y) => y.year == widget.year,
      orElse: () => years.last,
    );
    final voice = CntVoice.of(context);
    final slides = journeySlides(
      year,
      voice: voice,
      masked: context.select<PrivacyCubit, bool>((cubit) => cubit.state),
    );
    final slide = slides.isEmpty ? 0 : _slide.clamp(0, slides.length - 1);
    final picker = JourneyYearPicker(
      years: [for (final y in years) y.year],
      selected: year.year,
      onChanged: widget.onYearChanged,
    );
    final share = CntButton.secondary(
      label: 'Compartilhar',
      icon: LucideIcons.share2,
      loading: widget.sharing,
      onPressed: () => widget.onShare(year),
    );
    final beside = MediaQuery.sizeOf(context).width >= CntBreakpoint.medium.min;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(bottom: context.cntDensity.sectionGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x4,
              children: [
                // O ano vale também para a lista de marcos: fica fixo.
                CntArrangeInert(
                  child: beside
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: CntSpace.x6,
                          children: [
                            Expanded(child: picker),
                            share,
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: CntSpace.x4,
                          children: [
                            picker,
                            Align(
                              alignment: Alignment.centerLeft,
                              child: share,
                            ),
                          ],
                        ),
                ),
                if (slides.isNotEmpty)
                  JourneyBlocks(JourneyTab.retrospective, {
                    // O índice troca a tela do palco: os dois vão juntos.
                    JourneyBlock.stage: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: CntSpace.x4,
                      children: [
                        CntStoryStage(
                          slides: slides,
                          index: slide,
                          onChanged: _pickSlide,
                          watermark: '${year.year}',
                        ),
                        JourneyIndex(
                          slides: slides,
                          index: slide,
                          onChanged: _pickSlide,
                        ),
                      ],
                    ),
                  }),
              ],
            ),
          ),
        ),
        JourneyInertSliver(
          sliver: CntJourneyTimeline([
            (
              year: year.year,
              title: 'Marcos de ${year.year}',
              entries: [
                for (final mark in year.marks)
                  CntJourneyEntry(
                    group: mark.group,
                    title: mark.title(voice),
                    date: CntFormat.dateShort(mark.date),
                    amount: mark.amountBrl,
                    detail: mark.detail,
                  ),
              ],
            ),
          ], empty: voice.quietYear),
        ),
      ],
    );
  }
}
