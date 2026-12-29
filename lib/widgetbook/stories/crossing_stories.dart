import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_crossing_frame.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:material_ui/material_ui.dart';

const _narrow = 300.0, _regular = 368.0;

/// Os preços são fictícios, em índice: 100 é o preço pago.
Widget _frame(
  int order,
  String ticker,
  List<double> prices, {
  required double paid,
  required String duration,
  required DateTime boughtOn,
  String? sentence,
  bool masked = false,
  double? width = _regular,
}) {
  final overcome = prices.last >= 100;
  final frame = CntCrossingFrame(
    order: order,
    ticker: ticker,
    prices: [for (final price in prices) price * paid / 100],
    paid: paid,
    status: overcome ? CntCrossingStatus.overcome : CntCrossingStatus.crossing,
    changePct: prices.last - 100,
    duration: duration,
    sentence:
        sentence ??
        (overcome ? 'Topo superado em $duration' : 'Em travessia há $duration'),
    boughtOn: boughtOn,
    paidLabel: CntFormat.brl(paid),
    masked: masked,
    onTap: storyNoop,
  );
  return width == null
      ? frame
      : storyNatural(SizedBox(width: width, child: frame));
}

const _wege = <double>[
  100, 97.5, 94, 95.2, 91, 88, 85.4, 82, 83.1, 79, 80.2, 83, //
  86.5, 88, 87.1, 91, 93, 95.8, 97, 99.4, 101, 102.6, 104, 103.2, 106.2,
];

final crossingStories = <CatalogStory>[
  CatalogStory(
    'CntCrossingFrame',
    StoryFamily.charts,
    'Uma compra perto da máxima, do dia dela até hoje. Tracejado, o preço pago.\n'
        'Só o preço pago some com os valores ocultos.',
    (context) => [
      (
        'Em travessia, rasa',
        _frame(
          1,
          'BBAS3',
          const [100, 97, 93, 94, 95, 96.2],
          paid: 29.85,
          duration: '2 meses',
          boughtOn: DateTime(2026, 10, 20),
        ),
      ),
      (
        'Em travessia, funda',
        _frame(
          2,
          'PETR4',
          const [100, 92, 84, 71, 58, 49, 52, 46, 55, 61.6],
          paid: 41.2,
          duration: '19 meses',
          boughtOn: DateTime(2025, 5, 8),
        ),
      ),
      (
        'Superado, ganho pequeno',
        _frame(
          3,
          'WEGE3',
          _wege,
          paid: 52.1,
          duration: '14 meses',
          boughtOn: DateTime(2025, 7, 10),
        ),
      ),
      (
        'Superado, ganho grande',
        _frame(
          4,
          'IVVB11',
          const [100, 94, 88, 93, 104, 121, 138, 151, 149, 172.4],
          paid: 318.4,
          duration: '4 meses',
          boughtOn: DateTime(2024, 8, 19),
        ),
      ),
      (
        'Dois pontos',
        _frame(
          5,
          'ITSA4',
          const [100, 95.5],
          paid: 10.94,
          duration: '5 dias',
          boughtOn: DateTime(2026, 12, 23),
        ),
      ),
      (
        'Série plana, no preço pago',
        _frame(
          6,
          'TAEE11',
          const [100, 100, 100, 100],
          paid: 36.7,
          duration: '47 dias',
          boughtOn: DateTime(2024, 4, 2),
        ),
      ),
      (
        'Valores ocultos, no tom descontraído',
        _frame(
          7,
          'WEGE3',
          _wege,
          paid: 52.1,
          duration: '14 meses',
          sentence: '14 meses de fé. Valeu',
          boughtOn: DateTime(2025, 7, 10),
          masked: true,
        ),
      ),
      (
        'Estreita',
        _frame(
          8,
          'WEGE3',
          _wege,
          paid: 52.1,
          duration: '14 meses',
          boughtOn: DateTime(2025, 7, 10),
          width: _narrow,
        ),
      ),
      (
        'Estreita, com texto a 200%',
        MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: _frame(
            9,
            'WEGE3',
            _wege,
            paid: 52.1,
            duration: '14 meses',
            boughtOn: DateTime(2025, 7, 10),
            width: _narrow,
          ),
        ),
      ),
      (
        'Larga',
        _frame(
          10,
          'WEGE3',
          _wege,
          paid: 52.1,
          duration: '14 meses',
          boughtOn: DateTime(2025, 7, 10),
          width: null,
        ),
      ),
    ],
  ),
];
