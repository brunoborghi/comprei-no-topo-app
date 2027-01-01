import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/data/shared_device_preferences.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/open_portfolio_position.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_candles.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_tese.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/cume_widths.dart';
import '../../support/raiox_fixture.dart';

class _Portfolio extends Mock implements PortfolioBloc {}

class _Analyst extends Mock implements AiAnalystBloc {}

const CumeCase _phone = (width: 390, scale: 1, dark: true, masked: false);
const CumeCase _wide = (width: 1920, scale: 1, dark: true, masked: false);

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  for (final lens in CntLens.values) {
    testCume('Raio-X, ${lens.label}', build: (_) => RaioXPreview(lens: lens));
  }
  testCume(
    'Raio-X com falha',
    build: (_) => const RaioXPreview(
      kind: RaioXPreviewKind.unpriced,
      answer: RaioXAnswer.failed,
    ),
  );
  testCume(
    'Raio-X carregando',
    build: (_) => const RaioXPreview(
      kind: RaioXPreviewKind.unpriced,
      answer: RaioXAnswer.loading,
    ),
  );
  testCume(
    'Raio-X de renda fixa',
    build: (_) => const RaioXPreview(kind: RaioXPreviewKind.bond),
  );
  for (final kind in [RaioXPreviewKind.stock, RaioXPreviewKind.bond]) {
    testCume(
      'Raio-X com tese, ${kind.name}',
      build: (_) => RaioXPreview(kind: kind, insights: raioXInsights),
    );
  }
  testCume(
    'Raio-X de previdência em cotas',
    build: (_) => const RaioXPreview(
      kind: RaioXPreviewKind.plan,
      answer: RaioXAnswer.empty,
    ),
  );

  Future<void> show(
    WidgetTester tester,
    Widget page, [
    CumeCase at = _phone,
  ]) async {
    await showCume(tester, page, at, height: 1600);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  }

  group('preço', () {
    testWidgets('carregando: esqueleto, e não travessão', (tester) async {
      await show(
        tester,
        const RaioXPreview(
          kind: RaioXPreviewKind.unpriced,
          answer: RaioXAnswer.loading,
        ),
      );
      final price = tester.widget<CntAmount>(find.byType(CntAmount).first);
      expect(price.loading, isTrue);
      expect(find.text('Faixa de 52 semanas'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsNothing);
    });

    testWidgets('falha: motivo e nova tentativa', (tester) async {
      await show(
        tester,
        const RaioXPreview(
          kind: RaioXPreviewKind.unpriced,
          answer: RaioXAnswer.failed,
        ),
      );
      expect(find.text('Não foi possível carregar o preço'), findsOneWidget);
      expect(find.textContaining('atualizar o perfil'), findsNothing);
      // O bloco que dependia do perfil diz que falhou, e não que falta dado.
      for (final subject in ['os indicadores', 'o preço-teto']) {
        expect(find.text('Não foi possível carregar $subject'), findsOneWidget);
      }
      expect(find.text('Análise indisponível'), findsNothing);
    });

    testWidgets('sem dado: travessão, sem falha', (tester) async {
      await show(
        tester,
        const RaioXPreview(
          kind: RaioXPreviewKind.unpriced,
          answer: RaioXAnswer.empty,
        ),
      );
      final price = tester.widget<CntAmount>(find.byType(CntAmount).first);
      expect((price.value, price.loading), (null, false));
      expect(find.textContaining('Não foi possível'), findsNothing);
      expect(find.text('Análise indisponível'), findsOneWidget);
      // O que falta sai com o nome por extenso, sem sigla.
      expect(
        find.textContaining('lucro por ação, patrimônio por ação'),
        findsOneWidget,
      );
    });

    testWidgets('ação dos EUA: a linha ao lado do preço diz dólar', (
      tester,
    ) async {
      await show(tester, const RaioXPreview(kind: RaioXPreviewKind.abroad));
      final line = find.descendant(
        of: find.byType(CntFreshness).first,
        matching: find.textContaining('USD'),
      );
      expect(line, findsOneWidget);
      expect(find.textContaining(' · BRL'), findsNothing);
    });
  });

  group('velas', () {
    Widget candles(RaioXAnswer answer) =>
        RaioXPreview(answer: answer, lens: CntLens.price);
    Finder inside(Finder matching) =>
        find.descendant(of: find.byType(PositionCandles), matching: matching);

    testWidgets('carregando: esqueleto da altura do gráfico', (tester) async {
      await show(tester, candles(RaioXAnswer.loading));
      expect(
        tester.getSize(inside(find.byType(CntShapedSkeleton))).height,
        CntChartTheme.heightWide,
      );
    });

    testWidgets('falha tem nova tentativa', (tester) async {
      await show(tester, candles(RaioXAnswer.failed));
      expect(
        inside(find.text('Não foi possível carregar as velas')),
        findsOneWidget,
      );
      expect(inside(find.text('Tentar de novo')), findsOneWidget);
    });

    testWidgets('resposta sem preços é ausência', (tester) async {
      await show(tester, candles(RaioXAnswer.empty));
      expect(inside(find.text('Sem velas deste ativo')), findsOneWidget);
      expect(inside(find.text('Tentar de novo')), findsNothing);
    });

    testWidgets('sem gráfico ao vivo, a Técnica diz o motivo', (tester) async {
      await show(
        tester,
        const RaioXPreview(
          kind: RaioXPreviewKind.unlisted,
          lens: CntLens.price,
        ),
      );
      expect(find.byType(PositionCandles), findsNothing);
      expect(find.text('Sem gráfico ao vivo deste ativo'), findsOneWidget);
    });
  });

  testWidgets('os indicadores de qualidade têm ajuda', (tester) async {
    await show(tester, const RaioXPreview());
    final terms = {
      for (final metric in tester.widgetList<CntMetric>(find.byType(CntMetric)))
        metric.term,
    };
    expect(
      terms,
      containsAll([
        CntTerm.retornoPatrimonio,
        CntTerm.retornoCapital,
        CntTerm.margemLiquida,
        CntTerm.dividaSobreEbitda,
        CntTerm.liquidezCorrente,
      ]),
    );
    expect(find.text('N/D'), findsNothing);
  });

  testWidgets('contrato da renda fixa: uma coluna no celular, duas no painel', (
    tester,
  ) async {
    Set<double> lefts() => {
      for (final label in [
        'Indexador',
        'Taxa contratada',
        '% da carteira',
        'Imposto de renda',
      ])
        tester
            .getTopLeft(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(CntKeyValue),
              ),
            )
            .dx,
    };
    await show(tester, const RaioXPreview(kind: RaioXPreviewKind.bond));
    expect(lefts(), hasLength(1));
    await show(tester, const RaioXPreview(kind: RaioXPreviewKind.bond), _wide);
    expect(lefts(), hasLength(2));
    // Duas de 320 caberiam aqui, mas não duas de 392.
    await show(tester, const RaioXPreview(kind: RaioXPreviewKind.bond), (
      width: 768 + CntSize.sidebarRail,
      scale: 1,
      dark: true,
      masked: false,
    ));
    expect(lefts(), hasLength(1));
  });

  testWidgets('sem conexão, o aviso abre o Raio-X', (tester) async {
    await show(tester, const RaioXPreview(offline: true));
    expect(find.text('Você está sem conexão'), findsOneWidget);
  });

  // O painel e a página de verdade, abertos por quem lista o ativo.
  for (final width in cumeWidths) {
    testWidgets('aberto da lista em ${width.toInt()}', (tester) async {
      tester.view
        ..physicalSize = Size(width, 1000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs = SharedDevicePreferences(
        await SharedPreferences.getInstance(),
      );
      registerRaioX();
      getIt.registerFactory<AiAnalystBloc>(() {
        final analyst = _Analyst();
        when(() => analyst.state).thenReturn(const AiAnalystState());
        when(() => analyst.stream).thenAnswer((_) => const Stream.empty());
        when(analyst.close).thenAnswer((_) async {});
        return analyst;
      });
      addTearDown(() => getIt.unregister<AiAnalystBloc>());
      final bloc = _Portfolio();
      when(() => bloc.state).thenReturn(
        PortfolioState(
          ownerId: 'uid',
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
          snapshot: raioxSnapshot(),
        ),
      );
      when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            AppPortfolioScope.value(value: bloc),
            BlocProvider(create: (_) => PrivacyCubit(prefs)),
            BlocProvider(create: (_) => LensCubit(prefs)),
          ],
          child: MaterialApp(
            theme: CntTheme.dark(),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () =>
                      openPortfolioPosition(context, raioxAsset(raioxStock)),
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final pane = tester.getRect(find.byType(SecurityRaioXPane));
      final drawer = find.byKey(const ValueKey('cnt-detail-drawer'));
      if (width < CntBreakpoint.tablet.min) {
        expect(drawer, findsNothing);
        expect(pane.width, width);
      } else {
        expect(
          tester.getSize(drawer).width,
          AppLayoutTokens.drawerWidth(width, minimum: CntPanelSize.lg.width),
        );
        // O conteúdo vai de um lado ao outro do painel.
        final card = tester.getRect(
          find
              .descendant(
                of: find.byType(SecurityRaioXPane),
                matching: find.byType(CntCardSurface),
              )
              .first,
        );
        expect((card.left, card.right), (pane.left, pane.right));
      }
    });
  }
}
