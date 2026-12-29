import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_story_stage.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/widgets/journey_slides.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<CntStorySlide> slides({int? overcome, bool longest = false}) =>
      journeySlides(
        JourneyYearView(
          year: 2026,
          monthsElapsed: 12,
          contributionMonths: null,
          incomeBrl: null,
          incomeByMonth: const [],
          summitMonths: const {},
          investingYears: 3,
          wealth: const [],
          topsOvercome: overcome,
          longestCrossing: longest
              ? (
                  ticker: 'WEGE3',
                  days: 429,
                  from: DateTime.utc(2025, 7, 10),
                  to: DateTime.utc(2026, 9, 12),
                )
              : null,
        ),
        voice: const CntVoiceCopy(),
        masked: true,
      );

  test('sem os preços, ou sem topo superado, as telas não existem', () {
    expect(slides(), isEmpty);
    expect(slides(overcome: 0), isEmpty);
  });

  test('topos superados e a maior travessia', () {
    final [count, longest] = slides(overcome: 2, longest: true);
    expect((count.label, count.value), ('Topos superados', '2'));
    expect(count.note, 'Compras perto da máxima que voltaram ao preço pago.');
    expect((longest.label, longest.value), ('Maior travessia', '14 meses'));
    expect(longest.note, 'WEGE3, de julho de 2025 a setembro de 2026.');
    expect(
      slides(overcome: 1).single.note,
      'Compra perto da máxima que voltou ao preço pago.',
    );
  });
}
