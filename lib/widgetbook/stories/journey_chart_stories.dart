import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_journey_chart.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_summit_chart.dart'
    show WealthPoint;
import 'package:comprei_no_topo_app/core/widgets/cnt_journey_pin.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

/// Um saldo fictício por mês, desde setembro de 2024.
List<WealthPoint> _months(List<double?> values) => [
  for (final (i, value) in values.indexed)
    if (DateTime.utc(2024, 10 + i, 0) case final end)
      WealthPoint(label: CntFormat.month(end), wealth: value, date: end),
];

final _year = _months(const [
  42, 45, 47, 46, 51, 55, 58, 56, 60, 64, 69, 72, 70, 66, //
  63, 67, 74, 79, 83, 81, 86, 92, 95, 93,
]);
final _gap = _months(const [42, 45, 47, null, null, 55, 58, 56, 60, 64]);
final _falling = _months(const [90, 96, 84, 80, 72, 66, 61, 64, 60, 58]);

const _pins = <CntJourneyMonth>[
  (index: 0, group: CntJourneyGroup.marks, count: 1),
  (index: 6, group: CntJourneyGroup.habits, count: 1),
  (index: 16, group: CntJourneyGroup.tops, count: 1),
  (index: 17, group: CntJourneyGroup.marks, count: 3),
  (index: 18, group: CntJourneyGroup.tops, count: 1),
  (index: 22, group: CntJourneyGroup.tops, count: 2),
];

class _Demo extends StatefulWidget {
  const _Demo(this.data, {this.pins = _pins, this.selected, this.reading});
  final List<WealthPoint> data;
  final List<CntJourneyMonth> pins;
  final int? selected, reading;

  @override
  State<_Demo> createState() => _DemoState();
}

class _DemoState extends State<_Demo> {
  late final _reading = ValueNotifier(widget.reading);
  late var _selected = widget.selected;

  @override
  void dispose() {
    _reading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CntJourneyChart(
    data: widget.data,
    pins: widget.pins,
    selected: _selected,
    onSelected: (i) => setState(() => _selected = i),
    reading: _reading,
    label: 'Patrimônio mês a mês, com valores fictícios',
    describe: (i) => widget.data[i].label,
  );
}

final journeyChartStories = <CatalogStory>[
  CatalogStory(
    'CntJourneyChart',
    StoryFamily.charts,
    'A carteira inteira, com um alfinete por mês com marco. Uma por página.\n'
        'O ponteiro lê o mês, e quem usa mostra a leitura acima.',
    (_) => [
      ('Alfinetes, com o mais recente escolhido', _Demo(_year, selected: 22)),
      ('Ponteiro sobre um mês', _Demo(_year, selected: 17, reading: 10)),
      ('Meses sem saldo', _Demo(_gap, pins: const [_first], selected: 0)),
      ('Topo no começo, sem marcos', _Demo(_falling, pins: const [])),
      ('No celular', StoryPhone(_Demo(_year, selected: 22))),
    ],
  ),
];

const CntJourneyMonth _first = (
  index: 0,
  group: CntJourneyGroup.marks,
  count: 1,
);
