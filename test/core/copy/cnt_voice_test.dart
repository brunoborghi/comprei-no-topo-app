import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('com o tom descontraído, os textos da marca', () {
    const voice = CntVoiceCopy();
    expect(
      voice.emptyPortfolio,
      'Sua carteira começa aqui. O topo vem depois.',
    );
    expect(voice.newSummit, 'Novo topo. Desta vez ele é seu.');
    expect(
      voice.classColors,
      'As classes trocaram de cor. O topo continua onde estava.',
    );
    expect(voice.purchasePin, 'Você comprou aqui');
    expect(
      voice.nearHigh,
      'Perto da máxima de 52 semanas. Acontece nas melhores carteiras.',
    );
    expect(CntSummitPhase.values.map(voice.moment), [
      'Novo topo',
      'Euforia',
      'Topo',
      'Arrependimento',
      'Paciência',
    ]);
  });

  test('desligado, só o fato', () {
    const voice = CntVoiceCopy(playful: false);
    expect(voice.emptyPortfolio, 'Sua carteira começa aqui.');
    expect(voice.newSummit, 'Novo topo.');
    expect(voice.classColors, 'As cores das classes mudaram.');
    expect(voice.nearHigh, 'Perto da máxima de 52 semanas.');
    expect(voice.purchasePin, isNull);
    expect(CntSummitPhase.values.map(voice.moment), everyElement(isNull));
    // A página não encontrada não muda.
    expect(CntVoiceCopy.missingPage, 'Nada por aqui. Nem topo, nem fundo.');
  });

  testWidgets('o texto muda na hora e, sem preferência, vale o padrão', (
    tester,
  ) async {
    final text = Builder(
      builder: (context) => Text(
        CntVoice.of(context).newSummit,
        textDirection: TextDirection.ltr,
      ),
    );
    await tester.pumpWidget(text);
    expect(find.text('Novo topo. Desta vez ele é seu.'), findsOneWidget);
    await tester.pumpWidget(CntVoice(playful: true, child: text));
    await tester.pumpWidget(CntVoice(playful: false, child: text));
    expect(find.text('Novo topo.'), findsOneWidget);
  });
}
