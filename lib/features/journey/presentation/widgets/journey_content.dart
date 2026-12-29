import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_chart_parts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_entrance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_timeline.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_header.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_index.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_slides.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_year_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// O resumo da jornada e a retrospectiva do ano escolhido. Recebe tudo pronto.
class JourneyContent extends StatefulWidget {
  const JourneyContent({
    super.key,
    required this.view,
    required this.year,
    required this.onYearChanged,
    required this.onShare,
    this.sharing = false,
    this.notice,
  });

  final JourneyView view;
  final int year;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<JourneyYearView> onShare;
  final bool sharing;

  /// Aviso acima do título.
  final Widget? notice;

  @override
  State<JourneyContent> createState() => _JourneyContentState();
}

class _JourneyContentState extends State<JourneyContent> {
  var _slide = 0;

  @override
  void didUpdateWidget(JourneyContent old) {
    super.didUpdateWidget(old);
    if (widget.year != old.year) _slide = 0;
  }

  void _pickSlide(int slide) => setState(() => _slide = slide);

  @override
  Widget build(BuildContext context) {
    final JourneyView(:years, :months, :pinCount) = widget.view;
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
    final share = CntButton(
      label: 'Compartilhar',
      icon: LucideIcons.share2,
      loading: widget.sharing,
      onPressed: () => widget.onShare(year),
    );
    final beside = MediaQuery.sizeOf(context).width >= CntBreakpoint.medium.min;
    return CntPageScaffold(
      body: [
        // Juntos, para o aviso não deslocar o resto e refazer a entrada.
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.cntDensity.sectionGap,
          children: [
            ?widget.notice,
            JourneyHeader(months: months, pinCount: pinCount),
          ],
        ),
        CntEntrance.rise(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x4,
            children: [
              if (beside)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: CntSpace.x6,
                  children: [
                    Expanded(child: picker),
                    share,
                  ],
                )
              else ...[
                picker,
                Align(alignment: Alignment.centerLeft, child: share),
              ],
              if (slides.isNotEmpty) ...[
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
            ],
          ),
        ),
      ],
      slivers: [
        CntJourneyTimeline([
          (
            year: year.year,
            title: 'Marcos de ${year.year}',
            entries: [
              for (final mark in year.marks)
                CntJourneyEntry(
                  group: mark.group,
                  title: mark.title(voice),
                  date:
                      '${'${mark.date.day}'.padLeft(2, '0')} '
                      '${monthNames[mark.date.month - 1].substring(0, 3)}',
                  amount: mark.amountBrl,
                  detail: mark.detail,
                ),
            ],
          ),
        ], empty: voice.quietYear),
      ],
    );
  }
}
