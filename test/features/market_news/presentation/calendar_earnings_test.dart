import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/pages/news_focus_page.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/calendar_event_labels.dart';
import 'package:comprei_no_topo_app/shared/portfolio/calendar_categories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_calendario.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/cume_widths.dart';

const CumeCase _wide = (width: 1440, scale: 1, dark: true, masked: false);

MarketEventEntity _earnings({
  String? confirmation,
  EarningsStatus? status,
  String title = 'Balanço CNTA3',
}) => MarketEventEntity(
  id: 'r',
  date: '2027-02-24',
  title: title,
  category: 'Balanços',
  ticker: 'CNTA3',
  confirmation: confirmation,
  status: status,
);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  group('rótulos', () {
    test('só `confirmed` é data confirmada', () {
      expect(calendarConfirmation('confirmed'), 'Data confirmada');
      expect(calendarConfirmation('estimated'), 'Data estimada');
      expect(calendarConfirmation('scheduled'), 'Agendado');
      for (final other in ['unknown', '', 'novo']) {
        expect(calendarConfirmation(other), 'A confirmar');
      }
    });

    test('o resultado publicado ganha o estado, sem perder a estimativa', () {
      List<String> of(String? confirmation, EarningsStatus? status) =>
          eventSituation(_earnings(confirmation: confirmation, status: status));
      expect(of('confirmed', EarningsStatus.scheduled), ['Data confirmada']);
      expect(of('estimated', EarningsStatus.scheduled), ['Data estimada']);
      expect(of('confirmed', EarningsStatus.published), ['Publicado']);
      expect(of('estimated', EarningsStatus.published), [
        'Data estimada',
        'Publicado',
      ]);
      expect(of('estimated', EarningsStatus.overdue), [
        'Data estimada',
        'Atrasado',
      ]);
      expect(of(null, null), isEmpty);
    });

    test('a data anterior sai do título', () {
      expect(rescheduledTitle('Balanço CNTA3 (antes: 20/02)'), (
        title: 'Balanço CNTA3',
        before: '20/02',
      ));
      expect(
        rescheduledTitle('Balanço CNTA3 (antes: 28/12/2026)').before,
        '28/12/2026',
      );
      for (final title in ['Balanço CNTA3', 'Reunião (antes: do Copom)']) {
        expect(rescheduledTitle(title), (title: title, before: null));
      }
    });

    test('o tipo do provento não chega como a fonte escreve', () {
      const written = {
        'RENDIMENTO': 'Rendimento',
        'RENDIMENTO CNTF11': 'Rendimento CNTF11',
        'DIVIDENDO': 'Dividendo',
        'Dividend': 'Dividendo',
        // A API troca "Dividend" dentro de "Dividendo" e dobra a última letra.
        'Dividendoo': 'Dividendo',
        'DividendoO': 'Dividendo',
        'AMORTIZACAO': 'Amortização',
        'AMORTIZAÇÃO': 'Amortização',
      };
      for (final MapEntry(:key, :value) in written.entries) {
        expect(calendarTitle(key), value, reason: key);
      }
      for (final title in [
        'JCP',
        'Rendimento',
        'Rendimento FII (CVM)',
        'Provento',
        'Balanço CNTA3 (antes: 20/02)',
        'Reunião do Copom',
        'CNTA3',
        '',
      ]) {
        expect(calendarTitle(title), title);
      }
    });

    test('o período do balanço, e nunca o código', () {
      expect(fiscalPeriodLabel('FY2026'), 'Exercício de 2026');
      expect(fiscalPeriodLabel('Q12027'), '1º trimestre de 2027');
      expect(fiscalPeriodLabel('H12027'), isNull);
      expect(fiscalPeriodLabel(null), isNull);
    });

    test('Subscrições é um tipo de evento do filtro', () {
      expect(calendarCategories, contains('Subscrições'));
    });
  });

  for (final at in [
    ...cumeCases,
    for (final width in [375.0, 1024.0])
      for (final dark in [true, false])
        (width: width, scale: 1.0, dark: dark, masked: false),
  ]) {
    testWidgets('a agenda cabe em $at', (tester) async {
      await showCume(tester, const CalendarPreview(), at, height: 1600);
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      // A agenda é um sliver com o desenho de card, que a conferência não vê.
      expect(
        cumeProblems(tester, at)
          ..remove('nenhum card, grade ou tabela na tela'),
        isEmpty,
      );
    });
  }

  Future<void> open(WidgetTester tester) async {
    await showCume(tester, const CalendarPreview(), _wide, height: 1600);
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> details(WidgetTester tester, String title) async {
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Finder caption(String title) => find
      .descendant(
        of: find
            .ancestor(of: find.text(title), matching: find.byType(Column))
            .first,
        matching: find.byType(Text),
      )
      .last;
  String captionOf(WidgetTester tester, String title) =>
      tester.widget<Text>(caption(title)).data!;

  testWidgets('estimada, confirmada, remarcada e publicada na lista', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(NewsFocusView), findsOneWidget);
    expect(captionOf(tester, 'Balanço CNTB3'), contains('Data estimada'));
    expect(captionOf(tester, 'Balanço CNTB3'), isNot(contains('confirmada')));
    expect(captionOf(tester, 'Balanço CNTA3'), contains('Data confirmada'));
    expect(captionOf(tester, 'Balanço CNTC3'), contains('Antes em 18/02'));
    expect(captionOf(tester, 'Balanço CNTD3'), contains('Publicado'));
    expect(find.textContaining('(antes:'), findsNothing);
    expect(find.textContaining('A confirmar'), findsNothing);
  });

  testWidgets('rendimento de fundo e dividendo de ação na mesma grafia', (
    tester,
  ) async {
    MarketEventEntity income(String id, String title, String ticker) =>
        MarketEventEntity(
          id: id,
          date: '2027-01-15',
          title: title,
          category: 'Datas-Com',
          ticker: ticker,
        );
    await showCume(
      tester,
      CalendarPreview(
        events: [
          income('f', 'RENDIMENTO', 'CNTF11'),
          income('a', 'Dividendo', 'CNTA3'),
        ],
      ),
      _wide,
      height: 1600,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Dividendo'), findsOneWidget);
    expect(find.text('RENDIMENTO'), findsNothing);
    expect(captionOf(tester, 'Rendimento'), contains('CNTF11'));
    await details(tester, 'Rendimento');
    expect(find.text('RENDIMENTO'), findsNothing);
  });

  testWidgets('subscrição com início, fim e preço', (tester) async {
    await open(tester);
    final text = captionOf(tester, 'Subscrição CNTA3');
    expect(text, contains('Subscrições'));
    expect(text, contains('Negociação do direito de 11/01/2027 a 22/01/2027'));
    expect(text, contains('R\$\u00A012,40'));
    await details(tester, 'Subscrição CNTA3');
    for (final label in [
      'Início da negociação',
      'Fim da negociação',
      'Preço por unidade',
      'Data-com',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('subscrição sem período nem preço não inventa', (tester) async {
    await open(tester);
    expect(
      captionOf(tester, 'Subscrição CNTB3'),
      isNot(anyOf(contains('Negociação'), contains('R\$'))),
    );
    await details(tester, 'Subscrição CNTB3');
    expect(find.text('Início da negociação'), findsNothing);
    expect(find.text('Preço por unidade'), findsNothing);
  });

  testWidgets('o detalhe do resultado traz período, data anterior e estado', (
    tester,
  ) async {
    await open(tester);
    await details(tester, 'Balanço CNTC3');
    for (final text in [
      'Data anterior',
      '18/02',
      'Exercício de 2026',
      'Teleconferência',
      'Data confirmada',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.textContaining('FY2026'), findsNothing);
  });

  testWidgets('a agenda sem evento continua com o aviso de vazio', (
    tester,
  ) async {
    await showCume(tester, const CalendarPreview(events: []), _wide);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Agenda vazia'), findsOneWidget);
    expect(PanoramaSection.calendario.label, isNotEmpty);
  });
}
