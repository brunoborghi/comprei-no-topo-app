import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/copy/mirror_copy.dart';
import 'package:flutter_test/flutter_test.dart';

/// Recomendação, no infinitivo, no imperativo ou como conselho.
final _advice = RegExp(
  r'(?<!\p{L})(compre|comprar|venda|vender|mantenha|manter|evite|evitar|reduza|reduzir|'
  r'aumente|aumentar|espere|esperar|aproveite|deve|deveria|precisa|vale a pena|'
  r'melhor|recomend\w*|suger\w*)(?!\p{L})',
  caseSensitive: false,
  unicode: true,
);

/// Juízo sobre a pessoa ou sobre o que ela fez.
final _judgement = RegExp(
  r'(?<!\p{L})(bom|boa|bem|mau|má|mal|ruim|pior|certo|certa|errad\w*|erro|acert\w*|'
  r'cedo|tarde|caro|cara|barat\w*|disciplin\w*|impuls\w*|paciên\w*|ansios\w*|'
  r'exager\w*|demais|pouco|muito|cuidado|atenção|parabéns|infelizmente|'
  r'felizmente|apenas|só)(?!\p{L})',
  caseSensitive: false,
  unicode: true,
);

void main() {
  final readings = [
    for (final id in MirrorReadingId.values)
      for (final (count, sample) in [(0, 9), (1, 1), (1, 12), (14, 40)])
        for (final weight in [
          null,
          if (id == MirrorReadingId.untouched && count > 0) ...[18.0, 4.56],
        ])
          MirrorReading(
            id: id,
            count: count,
            sample: sample,
            weightPct: weight,
          ),
  ];
  List<String> numbers(String text) => [
    for (final match in RegExp(r'\d+(,\d+)?%?').allMatches(text)) match[0]!,
  ];

  test('as duas vozes diferem e trazem os mesmos números', () {
    for (final reading in readings) {
      final dry = MirrorCopy.phrase(reading);
      final playful = MirrorCopy.phrase(reading, playful: true);
      expect(playful, isNot(dry));
      expect(numbers(playful), numbers(dry), reason: '$reading');
    }
  });

  test('nenhum texto cita reais, recomenda ou qualifica', () {
    final texts = {
      for (final reading in readings) ...[
        MirrorCopy.phrase(reading),
        MirrorCopy.phrase(reading, playful: true),
        MirrorCopy.sample(reading),
        MirrorCopy.title(reading.id),
      ],
      for (final count in [0, 1, 7]) ...[
        MirrorCopy.shortMessage(count),
        MirrorCopy.lead(count).text,
        MirrorCopy.skipped(count),
      ],
      MirrorCopy.shortTitle,
    };
    for (final text in texts) {
      expect(text, isNot(contains(r'R$')));
      expect(text, isNot(matches(_advice)));
      expect(text, isNot(matches(_judgement)));
    }
  });

  test('o peso concorda com a quantidade de posições', () {
    String phrase(int count) => MirrorCopy.phrase(
      MirrorReading(
        id: MirrorReadingId.untouched,
        count: count,
        sample: 11,
        weightPct: 4.5,
      ),
    );
    expect(phrase(1), endsWith('Pesa 4,5% da carteira.'));
    expect(phrase(4), endsWith('Juntas, pesam 4,5% da carteira.'));
  });

  test('a amostra, no singular e no plural', () {
    String sample(MirrorReadingId id, int count, int of) =>
        MirrorCopy.sample(MirrorReading(id: id, count: count, sample: of));
    expect(sample(MirrorReadingId.nearHigh, 14, 40), '14 de 40 compras');
    expect(sample(MirrorReadingId.afterRise, 0, 1), '0 de 1 mês com aporte');
    expect(sample(MirrorReadingId.untouched, 1, 1), '1 de 1 posição');
  });
}
