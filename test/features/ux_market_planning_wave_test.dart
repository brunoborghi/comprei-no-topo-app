import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/pages/tax_report_page.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/explore_screener.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/fire_answer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

FireAnswer _answer({
  double? years = 21 + 10 / 12,
  double contribution = 3000,
  int horizon = 30,
  bool simulated = false,
}) => FireAnswer(
  contributionBrl: contribution,
  neededBrl: 2400000,
  balanceBrl: 428640,
  progressPct: 17.86,
  years: years,
  horizonYears: horizon,
  realReturnPct: 6.5,
  withdrawalPct: 4,
  now: DateTime(2026, 12, 27),
  simulatedBalance: simulated,
);

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget body, {
    bool masked = false,
    double width = 390,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({});
    final privacy = PrivacyCubit(
      SharedDevicePreferences(await SharedPreferences.getInstance()),
    );
    addTearDown(privacy.close);
    if (masked != privacy.state) await privacy.toggle();
    await tester.pumpWidget(
      BlocProvider<PrivacyCubit>.value(
        value: privacy,
        child: MaterialApp(
          theme: CntTheme.light(),
          home: Scaffold(body: SingleChildScrollView(child: body)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('valor por extenso arredonda e concorda em número', () {
    expect(CntFormat.brlWords(2400000), 'R\$ 2,4 milhões');
    expect(CntFormat.brlWords(1000000), 'R\$ 1 milhão');
    expect(CntFormat.brlWords(1500000), 'R\$ 1,5 milhão');
    expect(CntFormat.brlWords(999960), 'R\$ 1 milhão');
    expect(CntFormat.brlWords(852000), 'R\$ 852 mil');
    expect(CntFormat.brlWords(3000000000), 'R\$ 3 bilhões');
    expect(CntFormat.brlWords(350), CntFormat.brl(350));
  });

  group('Independência financeira', () {
    test('responde com aporte, valor necessário e mês', () {
      expect(
        _answer().headline,
        'Patrimônio alvo R\$ 2,4 milhões · aporte ${CntFormat.brl(3000)} por mês · out/2048',
      );
      expect(_answer().advice, isNull);
      expect(_answer(contribution: 0).headline, contains(' · sem aportes · '));
    });

    test('a frase de abertura e a resposta curta', () {
      expect(_answer().lead.text, 'Você chega lá em 2048.');
      expect(_answer(years: 0).lead.text, 'Você já chegou lá.');
      expect(_answer(years: null).lead.text, 'Você chega lá depois de 2056.');
      expect(_answer().brief, '2048');
      expect(_answer(years: 0).brief, 'Meta alcançada');
      expect(_answer(years: null).brief, contains('não alcançada em 30'));
    });

    test('fora do prazo, diz isso e o que ajustar', () {
      final answer = _answer(years: null);
      expect(
        answer.headline,
        'Patrimônio alvo R\$ 2,4 milhões · aporte ${CntFormat.brl(3000)} por mês',
      );
      expect(answer.advice, contains('prazo maior'));
      expect(
        _answer(years: null, horizon: 40).advice,
        isNot(contains('prazo')),
      );
    });

    test('valor já alcançado distingue carteira e simulação', () {
      expect(_answer(years: 0).headline, isNot(contains('simulado')));
      expect(
        _answer(years: 0, simulated: true).headline,
        endsWith('saldo simulado'),
      );
    });

    test('prazo por extenso', () {
      final now = DateTime(2026, 12, 27);
      String at(double? years) => FireAnswer.deadline(years, now, 30);
      expect(at(21 + 10 / 12), '21 anos e 10 meses · out/2048');
      expect(at(1), '1 ano · dez/2027');
      expect(at(1 / 12), '1 mês · jan/2027');
      expect(at(0), 'Já alcançado');
      expect(FireAnswer.span(21 + 10 / 12, 30), '21 anos e 10 meses');
      expect(FireAnswer.month(21 + 10 / 12, now), 'out/2048');
      expect(FireAnswer.month(0, now), isNull);
      expect(at(null), 'Não alcança em 30 anos');
    });

    testWidgets('oculta valores e prazo, e mantém as premissas', (
      tester,
    ) async {
      await pump(tester, FireAnswerPanel(_answer()), masked: true);
      expect(find.textContaining('milhões', findRichText: true), findsNothing);
      expect(find.textContaining('2048', findRichText: true), findsNothing);
      expect(find.byType(CntLeadLine), findsNothing);
      // O percentual continua, como nos indicadores logo abaixo.
      expect(find.textContaining('17,9%', findRichText: true), findsOneWidget);
      expect(find.byType(CntProgress), findsOneWidget);
      expect(find.textContaining('6,5% a.a.'), findsOneWidget);
    });

    testWidgets('cabe em 320 px a 200%', (tester) async {
      await pump(tester, FireAnswerPanel(_answer()), width: 320, scale: 2);
      expect(find.textContaining('17,9%'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Explorar tem uma ação com texto e as demais no menu', (
    tester,
  ) async {
    final opened = <ExploreAction>[];
    await pump(
      tester,
      ExploreAssetActions(
        ticker: 'ABC3',
        compared: false,
        onCompare: () {},
        others: {
          for (final action in ExploreAction.values)
            action: () => opened.add(action),
        },
      ),
    );
    expect(find.text('Comparar'), findsOneWidget);
    expect(find.text('Ver gráfico'), findsNothing);
    await tester.tap(find.byTooltip('Mais ações de ABC3'));
    await tester.pumpAndSettle();
    for (final name in ['Ver gráfico', 'Criar alerta', 'Registrar compra']) {
      expect(find.text(name), findsOneWidget);
    }
    await tester.tap(find.text('Criar alerta'));
    await tester.pumpAndSettle();
    expect(opened, [ExploreAction.alert]);
  });

  testWidgets('Resumo do dia guarda modelo e dados enviados na ajuda', (
    tester,
  ) async {
    await pump(
      tester,
      AiBriefingContent(
        AiMarketBriefingEntity(
          headline: 'Juros parados',
          summary: 'A Selic ficou igual.',
          sentiment: 'Neutro',
          macroHighlights: const [],
          portfolioImpact: 'Sem mudança relevante.',
          watchToday: const ['IPCA'],
          generatedAt: DateTime.utc(2026, 12, 23, 17),
          model: 'modelo-x',
          usedFallback: true,
          cached: true,
        ),
      ),
    );
    expect(find.text('Impacto na carteira'), findsOneWidget);
    expect(find.text('O que acompanhar'), findsOneWidget);
    expect(find.textContaining('modelo-x'), findsNothing);
    await tester.tap(find.text('Sobre este resumo'));
    await tester.pumpAndSettle();
    expect(find.text('modelo-x'), findsOneWidget);
    expect(find.text('Gerado em'), findsOneWidget);
    expect(find.text('Dados enviados'), findsOneWidget);
    expect(
      find.textContaining(RegExp('fallback|cache', caseSensitive: false)),
      findsNothing,
    );
  });

  testWidgets('Imposto destaca o ano dos fatos', (tester) async {
    await pump(
      tester,
      TaxPeriodCard(
        data: const {
          'year': 2026,
          'exercise': 2027,
          'years': [2026, 2025],
          'version': 'v',
          'calendar': <Object?>[],
        },
        onChanged: (_) {},
      ),
    );
    expect(find.text('Imposto de 2026'), findsOneWidget);
    expect(find.text('Declaração em 2027'), findsOneWidget);
    expect(find.textContaining('Exercício'), findsNothing);
  });
}
