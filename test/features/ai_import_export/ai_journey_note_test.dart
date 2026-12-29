import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/services/ai_journey_note_check.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  void rejects(Map<Object, AiJourneyNoteIssue> cases) {
    for (final MapEntry(key: raw, value: issue) in cases.entries) {
      expect(checkAiJourneyNote(raw), (
        note: null,
        issue: issue,
      ), reason: '$raw');
    }
  }

  test('nota válida é aparada, e ausente não é erro', () {
    expect(checkAiJourneyNote(null), (note: null, issue: null));
    expect(checkAiJourneyNote('  Onze meses em sequência.\n'), (
      note: 'Onze meses em sequência.',
      issue: null,
    ));
    final longest = 'a' * maxJourneyNote;
    expect(checkAiJourneyNote(' $longest ').note, longest);
  });

  test('o que não é texto, vazia e longa', () {
    rejects({
      3: AiJourneyNoteIssue.notText,
      const ['nota']: AiJourneyNoteIssue.notText,
      '': AiJourneyNoteIssue.empty,
      ' \n\u00a0': AiJourneyNoteIssue.empty,
      'a' * (maxJourneyNote + 1): AiJourneyNoteIssue.tooLong,
    });
  });

  test('valor monetário', () {
    rejects({
      for (final text in [
        r'São R$ 1.200 no ano.',
        r'São R$1.200 no ano.',
        r'São US$ 50 no ano.',
        'São 1.200,50 reais no ano.',
        'São 100\u00a0reais no ano.',
        'São 2 mil reais no ano.',
        'São dez mil Reais no ano.',
        'São cinquenta reais no ano.',
        'São três milhões de reais no ano.',
        'São 40 dólares no ano.',
        'Foi 1 real por dia.',
        'Em reais: 300. Reais 300 no ano.',
        'São BRL 300 no ano.',
      ])
        text: AiJourneyNoteIssue.money,
    });
  });

  test('recomendação', () {
    rejects({
      for (final text in [
        'compre mais',
        'Compre, e espere.',
        'Hora da VENDA.',
        'Recomendo paciência.',
        'Recomendamos paciência.',
        'Você deve comprar no mês que vem.',
        'Você deve  vender.',
        'O preço-alvo está perto.',
        'O preço alvo está perto.',
        'O preço\u2011alvo está perto.',
      ])
        text: AiJourneyNoteIssue.advice,
    });
  });

  test('palavras parecidas não reprovam', () {
    for (final text in [
      'Você comprou perto do topo há 14 meses e o preço voltou.',
      'Compreender o tempo é parte da travessia.',
      'Ganhos reais vêm com o tempo, em 12 meses.',
      'O próximo degrau da renda está a 9%.',
      'As compras seguiram na queda de 23%.',
    ]) {
      expect(checkAiJourneyNote(text), (note: text, issue: null));
    }
  });

  group('boletim', () {
    Future<void> show(WidgetTester tester, String? note) => tester.pumpWidget(
      MaterialApp(
        theme: CntTheme.dark(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: AiBriefingContent(
              AiMarketBriefingEntity(
                headline: 'Mercado',
                summary: 'Resumo',
                sentiment: 'Neutro',
                macroHighlights: const ['IPCA'],
                portfolioImpact: 'Impacto',
                watchToday: const ['Selic'],
                generatedAt: DateTime.utc(2026, 12, 28),
                model: 'stub',
                usedFallback: false,
                cached: false,
                journeyNote: note,
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('com nota, a seção vem depois do impacto e leva o selo', (
      tester,
    ) async {
      await show(tester, 'Onze meses em sequência.');
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Sua travessia'), greaterThan(top('Impacto na carteira')));
      expect(top('Sua travessia'), lessThan(top('O que acompanhar')));
      expect(find.text('Onze meses em sequência.'), findsOneWidget);
      expect(find.text('Gerado por IA'), findsOneWidget);
    });

    testWidgets('sem nota, o boletim fica como antes', (tester) async {
      await show(tester, null);
      expect(find.text('Sua travessia'), findsNothing);
      expect(find.text('Gerado por IA'), findsNothing);
      expect(find.text('Impacto na carteira'), findsOneWidget);
    });
  });
}
