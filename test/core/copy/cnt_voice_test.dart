import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ligado o tom descontraído, os textos da marca', () {
    const voice = CntVoiceCopy(playful: true);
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
    expect(voice.nearHigh, 'Acontece nas melhores carteiras.');
    expect(CntSummitPhase.values.map(voice.moment), [
      'Novo topo',
      'Euforia',
      'Topo',
      'Arrependimento',
      'Paciência',
    ]);
  });

  test('por padrão, só o fato', () {
    const voice = CntVoiceCopy();
    expect(voice.emptyPortfolio, 'Sua carteira começa aqui.');
    expect(voice.newSummit, 'Novo topo.');
    expect(voice.classColors, 'As cores das classes mudaram.');
    expect(voice.nearHigh, isNull);
    expect(voice.purchasePin, isNull);
    expect(CntSummitPhase.values.map(voice.moment), everyElement(isNull));
    // A página não encontrada não muda.
    expect(CntVoiceCopy.missingPage, 'Página não encontrada.');
  });

  test('marcos da Travessia, nas duas vozes', () {
    List<String> texts(CntVoiceCopy voice) => [
      voice.journeyStart,
      voice.firstIncome,
      voice.wealthSummit(1),
      voice.wealthSummit(3),
      voice.incomeRecord,
      voice.investingYears(1),
      voice.investingYears(3),
      voice.everyMonth,
      voice.quietYear,
    ];
    final dry = texts(const CntVoiceCopy());
    final playful = texts(const CntVoiceCopy(playful: true));
    expect(dry, [
      'Primeira compra',
      'Primeiro provento recebido',
      'Novo topo do patrimônio',
      '3 meses seguidos de novo topo',
      'Mês recorde de proventos',
      '1 ano investindo',
      '3 anos investindo',
      'Aportes em todos os meses.',
      'Nenhum marco neste ano',
    ]);
    expect(playful, [
      'Onde tudo começou. Provavelmente no topo',
      'O primeiro pingou. Guarde o comprovante',
      'Novo topo. Desta vez ele é seu',
      '3 meses seguidos no topo. Não se acostume',
      'Recorde de proventos. O boleto agradece',
      '1 ano. E ainda aqui',
      '3 anos. E ainda aqui',
      'Doze de doze. Nem a academia viu isso.',
      'Ano calmo. Acontece',
    ]);
    expect([...dry, ...playful].join(), isNot(contains(r'R$')));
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
    expect(find.text('Novo topo.'), findsOneWidget);
    await tester.pumpWidget(CntVoice(playful: true, child: text));
    expect(find.text('Novo topo. Desta vez ele é seu.'), findsOneWidget);
    await tester.pumpWidget(CntVoice(playful: false, child: text));
    expect(find.text('Novo topo.'), findsOneWidget);
  });
}
