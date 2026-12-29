import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_content.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_share_card.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype_fixture.dart';
import 'package:material_ui/material_ui.dart';

/// A Travessia com os números fictícios do protótipo. Sem [onShare], a ação abre
/// o cartão.
class CatalogJourneyPage extends StatefulWidget {
  const CatalogJourneyPage({super.key, this.onShare});

  final ValueChanged<JourneyYearView>? onShare;

  @override
  State<CatalogJourneyPage> createState() => _CatalogJourneyPageState();
}

class _CatalogJourneyPageState extends State<CatalogJourneyPage> {
  var _year = journeyPrototype.years.last.year;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: JourneyContent(
      view: journeyPrototype,
      year: _year,
      onYearChanged: (year) => setState(() => _year = year),
      onShare:
          widget.onShare ??
          (year) => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => CatalogJourneyShareCard(year: year),
            ),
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
