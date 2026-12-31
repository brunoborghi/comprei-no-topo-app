import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/options_section.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_opcoes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';
import '../../support/raiox_fixture.dart';
import '../../support/tap_tab.dart';

class _Options extends Mock implements MarketIntelligenceRepository {}

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

const CumeCase _phone = (width: 375, scale: 1, dark: true, masked: false);
const CumeCase _wide = (width: 1440, scale: 1, dark: true, masked: false);

final _cases = [
  ...cumeCases,
  for (final width in [375.0, 1024.0])
    for (final dark in [true, false])
      (width: width, scale: 1.0, dark: dark, masked: false),
  (width: 375.0, scale: 2.0, dark: true, masked: false),
];

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final at in _cases) {
    testWidgets('a seção e a grade cabem em $at', (tester) async {
      for (final kind in OptionsKind.values) {
        await showCume(tester, OptionsPreview(kind, key: ValueKey(kind)), at);
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: kind.name);
        expect(
          cumeProblems(tester, at)
            ..remove('nenhum card, grade ou tabela na tela'),
          isEmpty,
          reason: kind.name,
        );
      }
      final chains = raioXOpcoesScreens.last;
      for (final state in chains.states) {
        await showCume(tester, Builder(builder: state.builder), at);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull, reason: state.name);
        expect(find.text('Opções de CNTA4'), findsOneWidget);
      }
    });
  }

  Future<void> show(
    WidgetTester tester,
    Widget page, [
    CumeCase at = _wide,
    double height = 1000,
  ]) async {
    await showCume(tester, page, at, height: height);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  }

  Future<void> openDate(WidgetTester tester, String date) async {
    await tester.tap(find.text(date));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  }

  testWidgets('com opções: volatilidade, IV Rank, pregão e vencimentos', (
    tester,
  ) async {
    await show(tester, const OptionsPreview(OptionsKind.ready));
    final card = tester.widget<CntSectionCard>(find.byType(CntSectionCard));
    expect((card.title, card.subtitle), ('Opções', 'Pregão de 29/12/2026'));
    expect(find.text('32,1%'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
    expect(find.text('De 0 a 100, em 252 dias'), findsOneWidget);
    expect(find.text('15/06/2027'), findsOneWidget);
    expect(find.text('15/07/2027'), findsNothing);
    await tester.tap(find.text('Mais 2'));
    await tester.pump();
    expect(find.text('15/08/2027'), findsOneWidget);
    expect(find.text('Mais 2'), findsNothing);
  });

  testWidgets('sem opções, a seção não ocupa espaço', (tester) async {
    await show(tester, const OptionsPreview(OptionsKind.none));
    expect(find.text('Opções'), findsNothing);
    expect(tester.getSize(find.byType(OptionsSection)).height, 0);
  });

  testWidgets('sem volatilidade: travessão, e os vencimentos continuam', (
    tester,
  ) async {
    await show(tester, const OptionsPreview(OptionsKind.unrated));
    expect(find.text('—'), findsNWidgets(2));
    expect(find.text('0,0%'), findsNothing);
    expect(find.text('15/01/2027'), findsOneWidget);
  });

  testWidgets('espera, falha e fonte sem resposta', (tester) async {
    await show(tester, const OptionsPreview(OptionsKind.loading));
    expect(find.text('Opções'), findsOneWidget);
    expect(find.text('—'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await show(tester, const OptionsPreview(OptionsKind.failed));
    expect(find.text('Tentar de novo'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await show(tester, const OptionsPreview(OptionsKind.missing));
    expect(find.byType(CntEmptyState), findsOneWidget);
    expect(find.text('Tentar de novo'), findsNothing);
  });

  testWidgets('valores ocultos não mascaram as opções', (tester) async {
    await show(tester, const OptionsPreview(OptionsKind.ready), (
      width: 1440,
      scale: 1,
      dark: true,
      masked: true,
    ));
    await openDate(tester, '15/01/2027');
    expect(find.textContaining('•'), findsNothing);
  });

  group('grade', () {
    late _Options options;
    late List<(DateTime, MarketRead)> asked;
    late CatalogOptions catalog;

    setUp(() {
      registerFallbackValue(DateTime(2027));
      registerFallbackValue(MarketRead());
      asked = [];
      catalog = const CatalogOptions(OptionsKind.ready);
      options = _Options();
      when(() => options.getOptions(any(), read: any(named: 'read')))
          .thenAnswer((_) => catalog.getOptions(CatalogOptions.ticker));
      when(
        () => options.getOptionChain(
          any(),
          any(),
          side: any(named: 'side'),
          read: any(named: 'read'),
        ),
      ).thenAnswer((call) {
        final at = call.positionalArguments[1] as DateTime;
        asked.add((at, call.namedArguments[#read] as MarketRead));
        return catalog.getOptionChain(CatalogOptions.ticker, at);
      });
    });

    Widget page() => SingleChildScrollView(
      child: OptionsScope(
        ticker: CatalogOptions.ticker,
        load: LoadOptions(options),
        child: OptionsSection(loadChain: LoadOptionChain(options)),
      ),
    );

    CntDataRow marked(WidgetTester tester) => tester
        .widgetList<CntDataRow>(find.byType(CntDataRow))
        .singleWhere((row) => row.selected);

    testWidgets('só o toque num vencimento pede a grade', (tester) async {
      await show(tester, page());
      expect(asked, isEmpty);
      await openDate(tester, '15/02/2027');
      expect(asked.single.$1, DateTime(2027, 2, 15));
      expect(
        find.text(
          'Pregão de 29/12/2026 · CNTA4 a R\$\u00A016,10 · '
          'Marcado o strike mais próximo',
        ),
        findsOneWidget,
      );
      // Trocar de ponta usa a mesma resposta.
      await tester.tap(find.text('Puts'));
      await tester.pump();
      expect(asked, hasLength(1));
    });

    testWidgets('outro vencimento no painel cancela o anterior', (
      tester,
    ) async {
      await show(tester, page());
      catalog = const CatalogOptions(OptionsKind.loading);
      await openDate(tester, '15/01/2027');
      catalog = const CatalogOptions(OptionsKind.ready);
      await tester.tap(find.bySemanticsLabel(RegExp('Vencimento')).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('15/03/2027').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(asked.map((ask) => ask.$1), [
        DateTime(2027, 1, 15),
        DateTime(2027, 3, 15),
      ]);
      expect(asked.first.$2.cancelled, isTrue);
      expect(marked(tester).selected, isTrue);
    });

    testWidgets('fechar o painel cancela a grade', (tester) async {
      await show(tester, page());
      catalog = const CatalogOptions(OptionsKind.loading);
      await openDate(tester, '15/01/2027');
      await tester.tap(find.byTooltip('Fechar opções'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(asked.single.$2.cancelled, isTrue);
    });

    testWidgets('centenas de séries: só as visíveis são montadas, e a marcada '
        'já aparece', (tester) async {
      catalog = const CatalogOptions(OptionsKind.ready, strikes: 400);
      await show(tester, page());
      await openDate(tester, '15/01/2027');
      await tester.pump();
      expect(tester.widgetList(find.byType(CntDataRow)).length, lessThan(60));
      expect(find.text('R\$\u00A0110,00'), findsOneWidget);
      final row = tester.getRect(find.text('R\$\u00A0110,00'));
      expect(row.top, greaterThan(tester.getRect(find.text('Strike')).bottom));
      expect(row.bottom, lessThan(1000));
      expect(marked(tester).selected, isTrue);
      // Na outra ponta também.
      await tester.tap(find.text('Puts'));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(find.text('R\$\u00A0110,00'), findsOneWidget);
    });

    testWidgets('série sem negócio: travessão, com os contratos em aberto', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await show(tester, page());
      await openDate(tester, '15/01/2027');
      // 15,00 é a décima primeira, sem negócio no pregão.
      expect(
        find.bySemanticsLabel(
          RegExp(
            r'Strike: R\$.15,00, último: sem dado, '
            'Volatilidade implícita: sem dado, Delta: sem dado, '
            r'Contratos em aberto: 14\.950',
          ),
        ),
        findsOneWidget,
      );
      expect(find.text('0,00'), findsNothing);
      expect(find.text('0,0%'), findsNothing);
      handle.dispose();
    });

    testWidgets('a linha abre as outras gregas, com a unidade no nome', (
      tester,
    ) async {
      await show(tester, page());
      await openDate(tester, '15/01/2027');
      expect(find.text('Theta por ano'), findsNothing);
      await tester.tap(find.text('R\$\u00A016,00'));
      await tester.pumpAndSettle();
      expect(find.text('Theta por ano'), findsOneWidget);
      expect(find.text('Vega por 1,00 de volatilidade'), findsOneWidget);
      expect(find.text('CNTAA112'), findsOneWidget);
      expect(find.text('Americano'), findsOneWidget);
    });

    testWidgets('no celular, cada série é uma linha dupla', (tester) async {
      await show(tester, page(), _phone);
      await openDate(tester, '15/01/2027');
      expect(find.byType(CntRecord), findsWidgets);
      expect(find.text('Delta'), findsNothing);
      expect(find.textContaining('Vol. implícita — · Delta —'), findsWidgets);
    });

    testWidgets('falha na grade tenta de novo o mesmo vencimento', (
      tester,
    ) async {
      await show(tester, page());
      catalog = const CatalogOptions(OptionsKind.failed);
      await openDate(tester, '15/02/2027');
      catalog = const CatalogOptions(OptionsKind.ready);
      await tester.tap(find.text('Tentar de novo'));
      await tester.pump(const Duration(seconds: 1));
      expect(asked.map((ask) => ask.$1).toSet(), {DateTime(2027, 2, 15)});
      expect(asked, hasLength(2));
      expect(marked(tester).selected, isTrue);
    });
  });

  group('no Raio-X', () {
    late int reads;
    late Result<Reading<OptionsOverview>> Function() answer;

    setUp(() async {
      registerFallbackValue(MarketRead());
      reads = 0;
      const catalog = CatalogOptions(OptionsKind.ready);
      final ready = await catalog.getOptions(raioxStock);
      answer = () => ready;
      final options = _Options();
      when(() => options.getOptions(any(), read: any(named: 'read')))
          .thenAnswer((_) async {
            reads++;
            return answer();
          });
      registerRaioX();
      getIt
        ..registerFactory<LoadOptions>(() => LoadOptions(options))
        ..registerFactory<LoadOptionChain>(() => LoadOptionChain(options))
        ..registerFactory<AiAnalystBloc>(() {
          final analyst = _Analyst();
          when(() => analyst.state).thenReturn(const AiAnalystState());
          when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
          when(analyst.close).thenAnswer((_) async {});
          return analyst;
        });
      addTearDown(() async {
        await getIt.unregister<LoadOptions>();
        await getIt.unregister<LoadOptionChain>();
        await getIt.unregister<AiAnalystBloc>();
      });
    });

    Future<void> open(WidgetTester tester, String ticker, CntLens lens) async {
      SharedPreferences.setMockInitialValues({});
      final cubit = LensCubit(
        SharedDevicePreferences(await SharedPreferences.getInstance()),
      );
      await cubit.setLens(lens);
      addTearDown(cubit.close);
      final portfolio = _Portfolio();
      when(() => portfolio.state).thenReturn(
        PortfolioState(
          ownerId: 'uid',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
          snapshot: raioxSnapshot(),
        ),
      );
      when(() => portfolio.stream).thenAnswer((_) => const Stream.empty());
      await showCume(
        tester,
        AppPortfolioScope.value(
          value: portfolio,
          child: BlocProvider.value(
            value: cubit,
            child: SecurityRaioXPane(asset: raioxAsset(ticker)),
          ),
        ),
        _wide,
        height: 6000,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    }

    Finder tab(String label) => find.descendant(
      of: find.byWidgetPredicate((w) => w is CntUnderlineTabs).first,
      matching: find.text(label),
    );

    testWidgets('fica na aba Técnica, com uma leitura só', (tester) async {
      await open(tester, raioxStock, CntLens.business);
      expect(reads, 0);
      await tapTab(tester, tab('Técnica'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Vencimentos'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Risco')).dy,
        lessThan(tester.getTopLeft(find.text('Opções')).dy),
      );
      await tapTab(tester, tab('Fundamentos'));
      await tester.pump(const Duration(seconds: 1));
      await tapTab(tester, tab('Técnica'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Vencimentos'), findsOneWidget);
      expect(reads, 1);
    });

    testWidgets('FII não pede opções', (tester) async {
      await open(tester, raioxFund, CntLens.price);
      expect(find.byType(OptionsSection), findsNothing);
      expect(reads, 0);
    });

    testWidgets('Tentar de novo refaz só esta leitura', (tester) async {
      final ready = answer();
      answer = () => const Err(NetworkFailure());
      await open(tester, raioxStock, CntLens.price);
      answer = () => ready;
      await tester.tap(find.text('Tentar de novo'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Vencimentos'), findsOneWidget);
      expect(reads, 2);
    });
  });
}
