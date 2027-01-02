import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_card.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_habitos_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_habitos_prototype.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_prototype_fixture.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_renda_fixture.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_topos_fixture.dart';
import 'package:material_ui/material_ui.dart';

/// A página inteira com os números fictícios do protótipo. Sem [onShare], a ação
/// abre o cartão. A aba, o ano e o fechamento são só estado local.
class CatalogJourneyPage extends StatefulWidget {
  const CatalogJourneyPage({
    super.key,
    this.tab = JourneyTab.line,
    this.onShare,
  });

  final JourneyTab tab;
  final ValueChanged<JourneyYearView>? onShare;

  @override
  State<CatalogJourneyPage> createState() => _CatalogJourneyPageState();
}

class _CatalogJourneyPageState extends State<CatalogJourneyPage> {
  late var _tab = widget.tab;
  var _year = journeyPrototype.years.last.year;
  var _closed = false;

  /// O protótipo da retrospectiva conta só os marcos dela.
  static final _view = JourneyView(
    months: journeyPrototype.months,
    pinCount: journeyLinePrototype.marks.length,
    years: journeyPrototype.years,
  );

  void _pick(JourneyTab tab) => setState(() => _tab = tab);

  void _say(BuildContext context, String message) =>
      ScaffoldMessenger.of(context).showSnackBar(cntSnackBar(message));

  void _close(BuildContext context) => openCatalogClosing(
    context,
    journeyHabitsPrototype().closings!.latest!,
    () => setState(() => _closed = true),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: JourneyContent(
      view: _view,
      year: _year,
      onYearChanged: (year) => setState(() => _year = year),
      onShare:
          widget.onShare ??
          (year) => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => CatalogJourneyShareCard(year: year),
            ),
          ),
      tab: _tab,
      onTabChanged: _pick,
      onOpenAsset: (ticker) => _say(context, 'No app, abre $ticker.'),
      sources: JourneySources(
        line: (_) => JourneyTabReady(journeyLinePrototype),
        tops: (_) => JourneyTabReady(journeyTopsPrototype),
        income: (_) => JourneyTabReady(journeyIncome),
        habits: (_) => JourneyTabReady(journeyHabitsPrototype(closed: _closed)),
        note: (context) => (
          text: journeyNotePrototype(playful: CntVoice.of(context).playful),
          generatedAt: journeyNoteDate,
        ),
        steps: (context) => [
          if (!_closed)
            (
              text: CntVoice.of(context).nextClosing('novembro'),
              onTap: () => _close(context),
            ),
          (
            text: journeyNextStep.text(CntVoice.of(context)),
            onTap: () => _pick(JourneyTab.income),
          ),
        ],
        onEditSteps: (context) => _say(context, 'No app, abre o editor.'),
        onCloseMonth: (context, _) => _close(context),
      ),
    ),
  );
}

/// O cartão no tamanho em que é desenhado. A imagem exportada tem o triplo.
class CatalogJourneyShareCard extends StatelessWidget {
  const CatalogJourneyShareCard({super.key, this.year});

  final JourneyYearView? year;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    appBar: year == null
        ? null
        : AppBar(title: const Text('Cartão de compartilhar')),
    body: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: JourneyShareCard(year ?? journeyPrototype.years.last),
      ),
    ),
  );
}
