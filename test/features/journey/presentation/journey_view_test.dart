import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/features/journey/domain/entities/journey_pin.dart';
import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_view.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const dry = CntVoiceCopy(playful: false),
      playful = CntVoiceCopy(playful: true);
  JourneyPin pin(JourneyKind kind, {DateTime? date, DateTime? since}) =>
      JourneyPin(
        id: kind.name,
        kind: kind,
        date: date ?? DateTime.utc(2026, 5, 31),
        since: since,
        count: 3,
        ticker: 'ITSA4',
      );

  test('cada tipo de marco tem texto nas duas vozes, sem valor em reais', () {
    for (final kind in JourneyKind.values) {
      final mark = JourneyMarkView.of(pin(kind));
      final texts = [mark.title(dry), mark.title(playful)];
      expect(texts.toSet(), hasLength(2), reason: kind.name);
      for (final text in texts) {
        expect(text, isNotEmpty);
        expect(text, isNot(contains(r'R$')));
      }
    }
  });

  test('o detalhe diz o ticker ou o período', () {
    String? detail(JourneyPin pin) => JourneyMarkView.of(pin).detail;
    expect(detail(pin(JourneyKind.start)), 'ITSA4');
    expect(detail(pin(JourneyKind.incomeRecord)), 'recebidos em maio');
    expect(detail(pin(JourneyKind.wealthSummit)), isNull);
    expect(
      detail(pin(JourneyKind.wealthSummit, since: DateTime.utc(2026, 3, 31))),
      'Março a maio',
    );
    expect(
      detail(pin(JourneyKind.wealthSummit, since: DateTime.utc(2025, 12, 31))),
      'Dezembro de 2025 a maio',
    );
  });
}
