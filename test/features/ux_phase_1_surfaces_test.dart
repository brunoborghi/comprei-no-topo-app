import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/market_news/data/models/live_quote_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../support/transfer_fixture.dart';

class _Portfolio extends MockBloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {}

class _Search extends MockBloc<MarketSearchEvent, MarketSearchState>
    implements MarketSearchBloc {}

class _Import extends MockBloc<SmartImportEvent, SmartImportState>
    implements SmartImportBloc {}

void main() {
  const initial = PortfolioState(
    ownerId: 'fixture',
    isAuthenticated: true,
    status: PortfolioLoadStatus.ready,
  );
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    registerFallbackValue(
      const PortfolioSubscriptionRequested(
        ownerId: 'fixture',
        isAuthenticated: true,
      ),
    );
    registerFallbackValue(const SmartImportReset());
  });

  _Portfolio portfolio() {
    final bloc = _Portfolio();
    when(() => bloc.state).thenReturn(initial);
    when(() => bloc.stream).thenAnswer((_) => const Stream.empty());
    when(() => bloc.newAttemptId()).thenReturn('attempt-test');
    return bloc;
  }

  void size(WidgetTester tester, double width, double height) {
    tester.view.physicalSize = Size(width, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Future<void> host(
    WidgetTester tester,
    _Portfolio bloc,
    Widget body, {
    bool dark = false,
    double scale = 1,
  }) async {
    await tester.pumpWidget(
      AppPortfolioScope.value(
        value: bloc,
        child: MaterialApp(
          theme: dark ? CntTheme.dark() : CntTheme.light(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(body: body),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(CntFieldWell))
        .first,
    matching: find.byType(TextField),
  );

  for (final scenario in ['cotação', 'confirmação', 'revisão']) {
    testWidgets('Ordem E07 · $scenario', (tester) async {
      size(tester, 900, 1250);
      final bloc = portfolio();
      final stream = StreamController<PortfolioState>();
      addTearDown(stream.close);
      final asset = PortfolioAssetEntity(
        id: 'stock',
        ownerId: 'fixture',
        ticker: 'SYN3',
        name: 'Sintético',
        assetClass: AssetClass.acoesBr,
        sector: 'Geral',
        currency: CurrencyCode.brl,
        quantity: 10,
        avgPrice: 10.2,
        currentPrice: 12.346,
        fxRate: 1,
        balanceBrl: 123.46,
        investedBrl: 102,
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      );
      PortfolioState book(int revision) => initial.copyWith(
        snapshot: PortfolioSnapshot(revision: revision, assets: [asset]),
      );
      whenListen(bloc, stream.stream, initialState: book(18));
      final search = _Search();
      when(() => search.state).thenReturn(const MarketSearchState());
      when(() => search.stream).thenAnswer((_) => const Stream.empty());
      await host(
        tester,
        bloc,
        BlocProvider<MarketSearchBloc>.value(
          value: search,
          child: const QuickComposerSheet(
            initialTicker: 'SYN3',
            initialTxType: TransactionType.venda,
          ),
        ),
      );
      Future<void> tap(String caption) async {
        final button = find.text(caption);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tester.enterText(field('Quantidade'), '2,5');
      if (scenario == 'cotação') {
        await tap('Usar');
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('composer_unit_price')))
              .controller!
              .text
              .replaceAll(',', '.'),
          '12.346',
        );
        return;
      }
      await tester.enterText(
        find.byKey(const Key('composer_unit_price')),
        '12,346',
      );
      await tester.enterText(field('Taxas / Emolumentos'), '0,125');
      await tap('Revisar venda');
      if (scenario == 'revisão') {
        stream.add(book(19));
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('30,86'), findsWidgets);
      expect(find.textContaining('0,12'), findsWidgets);
      final confirm = find.text('Registrar venda no extrato');
      await tester.ensureVisible(confirm);
      await tester.tap(confirm);
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      if (scenario == 'revisão') {
        verifyNever(() => bloc.add(any()));
        expect(find.text('Revisar venda'), findsOneWidget);
        return;
      }
      final command =
          verify(
                () => bloc.add(
                  captureAny(that: isA<PortfolioTransactionRecorded>()),
                ),
              ).captured.single
              as PortfolioTransactionRecorded;
      expect(command.draft.expectedRevision, 18);
      expect(command.draft.unitPrice, 12.346);
      expect(command.draft.quantity, 2.5);
      expect(command.draft.totalBrl, 30.86);
      expect(command.draft.feesBrl, 0.12);
    });
  }

  testWidgets(
    'Uma venda inválida revela o primeiro campo e revalida o total ao corrigir',
    (tester) async {
      size(tester, 360, 640);
      final bloc = portfolio();
      final search = _Search();
      when(() => search.state).thenReturn(const MarketSearchState());
      when(() => search.stream).thenAnswer((_) => const Stream.empty());
      await host(
        tester,
        bloc,
        BlocProvider<MarketSearchBloc>.value(
          value: search,
          child: const QuickComposerSheet(
            initialTicker: 'TESTE3',
            initialTxType: TransactionType.venda,
          ),
        ),
      );

      Future<void> review() async {
        final button = find.text('Revisar venda');
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      const quantityError = 'Informe uma quantidade maior que zero.';
      const priceError = 'Informe um preço unitário maior que zero.';
      expect(find.text(quantityError), findsNothing);
      await review();
      expect(find.text(quantityError), findsOneWidget);
      expect(find.text(priceError), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Quantidade')).focusNode!.hasFocus,
        isTrue,
      );
      expect(field('Quantidade').hitTestable(), findsOneWidget);

      await tester.enterText(field('Quantidade'), '2');
      await tester.pumpAndSettle();
      expect(find.text(quantityError), findsNothing);
      await review();
      expect(
        tester.widget<TextField>(field('Preço unitário')).focusNode!.hasFocus,
        isTrue,
      );
      await tester.enterText(field('Preço unitário'), '35,50');
      await tester.pumpAndSettle();
      expect(find.text(priceError), findsNothing);
      expect(find.textContaining('Informe um total maior'), findsNothing);
      expect(
        tester
            .widget<TextField>(field('Total da operação (BRL)'))
            .controller!
            .text,
        '71,00',
      );
      await review();
      expect(find.text('Registrar venda no extrato'), findsOneWidget);
      verifyNever(() => bloc.add(any()));
    },
  );

  test('V10 profile DTO does not collapse known zero, missing price or negative P/L', () {
    final missing = DynamicAssetProfileModel.fromJson({
      'fundamentals': {'pl': -2.0, 'pvp': 0.0},
    }).entity;
    final zero = DynamicAssetProfileModel.fromJson({
      'price': 0,
      'fundamentals': {'pl': -2.0, 'pvp': 0.0},
    }).entity;
    expect(missing.priceAvailable, isFalse);
    expect(zero.priceAvailable, isTrue);
    expect(zero.price, 0);
    expect(zero.fundamentals.pl, -2);
    expect(zero.fundamentals.pvp, 0);
    expect(zero.fundamentals.roePct, isNull);
  });

  for (final dark in [false, true]) {
    for (final width in [
      320.0,
      360.0,
      390.0,
      679.0,
      680.0,
      1039.0,
      1040.0,
      1200.0,
      1440.0,
    ]) {
      testWidgets(
        'V04 sale opens with blank quantity and cancels $width dark=$dark',
        (tester) async {
          size(tester, width, 640);
          final bloc = portfolio();
          final search = _Search();
          when(() => search.state).thenReturn(const MarketSearchState());
          when(() => search.stream).thenAnswer((_) => const Stream.empty());
          when(() => search.close()).thenAnswer((_) async {});
          getIt.registerFactory<MarketSearchBloc>(() => search);
          addTearDown(() => getIt.unregister<MarketSearchBloc>());
          await host(
            tester,
            bloc,
            Builder(
              builder: (context) => TextButton(
                onPressed: () => QuickComposerSheet.show(
                  context,
                  initialTxType: TransactionType.venda,
                ),
                child: const Text('Abrir venda'),
              ),
            ),
            dark: dark,
            scale: width == 320 ? 2 : 1,
          );
          await tester.tap(find.text('Abrir venda'));
          await tester.pumpAndSettle();
          expect(find.text('Registrar venda'), findsOneWidget);
          expect(
            tester.widget<TextField>(field('Quantidade')).controller!.text,
            isEmpty,
          );
          expect(tester.takeException(), isNull);
          if (width == 320 || width == 390) {
            tester.view.viewInsets = const FakeViewPadding(bottom: 280);
            addTearDown(tester.view.resetViewInsets);
            await tester.pumpAndSettle();
            await tester.ensureVisible(find.text('Revisar venda'));
            expect(tester.takeException(), isNull);
          }
          await tester.ensureVisible(find.text('Cancelar'));
          await tester.tap(find.text('Cancelar'));
          await tester.pumpAndSettle();
          verifyNever(() => bloc.add(any()));
          expect(find.text('Abrir venda'), findsOneWidget);
          await tester.tap(find.text('Abrir venda'));
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.text('Registrar venda'), findsNothing);
          verifyNever(() => bloc.add(any()));
        },
      );
    }
    for (final viewport in [
      const Size(360, 640),
      const Size(432, 532),
      const Size(390, 844),
      const Size(1200, 900),
    ]) {
      testWidgets(
        'V15 import initialization recovery, tabs and resize $viewport dark=$dark',
        (tester) async {
          size(tester, viewport.width, viewport.height);
          final bloc = portfolio();
          final import = _Import();
          when(() => import.state).thenReturn(const SmartImportIdle());
          when(() => import.stream).thenAnswer((_) => const Stream.empty());
          when(() => import.close()).thenAnswer((_) async {});
          var tries = 0;
          getIt.registerFactory<FileExportBloc>(testFileExportBloc);
          addTearDown(() => getIt.unregister<FileExportBloc>());
          getIt.registerFactory<SmartImportBloc>(() {
            if (++tries == 1) throw StateError('synthetic startup failure');
            return import;
          });
          addTearDown(() => getIt.unregister<SmartImportBloc>());
          await host(
            tester,
            bloc,
            Builder(
              builder: (context) => TextButton(
                onPressed: () => SmartImportExportSheet.show(context),
                child: const Text('Abrir arquivos'),
              ),
            ),
            dark: dark,
            scale: viewport.width == 360 ? 2 : 1,
          );
          await tester.tap(find.text('Abrir arquivos'));
          await tester.pumpAndSettle();
          expect(
            find.textContaining('Importação indisponível'),
            findsOneWidget,
          );
          await tester.tap(find.text('Exportar').first);
          await tester.pumpAndSettle();
          expect(
            find.text('Escolha o formato de exportação local'),
            findsOneWidget,
          );
          await tester.tap(find.text('Importar').first);
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Tentar novamente'));
          await tester.tap(find.text('Tentar novamente'));
          await tester.pumpAndSettle();
          await tester.ensureVisible(find.text('Selecionar arquivo'));
          expect(find.text('Selecionar arquivo'), findsOneWidget);
          tester.view.physicalSize = Size(
            viewport.width == 1200 ? 432 : 1200,
            532,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('Selecionar arquivo'), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.text('Arquivos da carteira'), findsNothing);
          verifyNever(() => import.add(any()));
          verifyNever(() => bloc.add(any()));
        },
      );
    }
  }

  testWidgets(
    'A contextual USD purchase ignores an unrelated draft and requires BRL',
    (tester) async {
      size(tester, 390, 844);
      final bloc = portfolio();
      when(() => bloc.recoverableDraft).thenReturn(
        const TransactionDraft(
          date: '2026-01-01',
          type: TransactionType.compra,
          ticker: 'TESTE3',
          assetName: 'Teste',
          assetClass: AssetClass.acoesBr,
          sector: 'Geral',
          currency: CurrencyCode.brl,
          quantity: 12,
          unitPrice: 3,
          totalBrl: 36,
          feesBrl: 0,
          notes: '',
          attemptId: 'other',
          originOwnerId: 'fixture',
          originAuthenticated: true,
        ),
      );
      final search = _Search();
      when(() => search.state).thenReturn(const MarketSearchState());
      when(() => search.stream).thenAnswer((_) => const Stream.empty());
      await host(
        tester,
        bloc,
        BlocProvider<MarketSearchBloc>.value(
          value: search,
          child: const QuickComposerSheet(
            initialAssetClass: AssetClass.stocksEua,
          ),
        ),
      );
      expect(
        tester.widget<TextField>(field('Quantidade')).controller!.text,
        isEmpty,
      );
      await tester.enterText(field('Quantidade'), '2');
      await tester.enterText(field('Preço unitário'), '25');
      expect(
        tester
            .widget<TextField>(field('Total da operação (BRL)'))
            .controller!
            .text,
        isEmpty,
      );
      verifyNever(() => bloc.discardDraft(any()));
      verifyNever(() => bloc.add(any()));
    },
  );

  for (final width in [390.0, 1200.0]) {
    testWidgets('USD exige total explícito em reais $width', (tester) async {
      size(tester, width, 844);
      final bloc = portfolio();
      final search = _Search();
      when(() => search.state).thenReturn(const MarketSearchState());
      when(() => search.stream).thenAnswer((_) => const Stream.empty());
      await host(
        tester,
        bloc,
        BlocProvider<MarketSearchBloc>.value(
          value: search,
          child: const QuickComposerSheet(
            initialTicker: 'DEMO',
            initialAssetClass: AssetClass.stocksEua,
          ),
        ),
      );
      await tester.enterText(field('Quantidade'), '4');
      await tester.enterText(field('Preço unitário'), '25');
      await tester.pumpAndSettle();
      final total = field('Total da operação (BRL)');
      expect(tester.widget<TextField>(total).controller!.text, isEmpty);
      expect(find.textContaining('Informe o total em reais'), findsOneWidget);
      await tester.enterText(total, '500,00');
      await tester.enterText(field('Quantidade'), '5');
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(total).controller!.text, isEmpty);
      verifyNever(() => bloc.add(any()));
    });
  }

  testWidgets('Código já cadastrado recebe foco e limpa o aviso ao corrigir', (
    tester,
  ) async {
    size(tester, 390, 790);
    final bloc = portfolio();
    final product = CustomProductEntity(
      id: 'p1',
      ownerId: 'fixture',
      code: 'ABC',
      name: 'Fundo teste',
      category: 'Fundo',
      institution: 'Instituição teste',
      curveType: YieldCurveType.ipcaPlus,
      rateValue: 5.2,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    when(() => bloc.state).thenReturn(
      initial.copyWith(snapshot: PortfolioSnapshot(customProducts: [product])),
    );
    await host(tester, bloc, const CustomProductsOverlay());
    await tester.enterText(field('Nome do produto'), 'Outro produto');
    final code = field('Código / Apelido');
    await tester.enterText(code, 'abc');
    await tester.pumpAndSettle();
    final save = find.text('Salvar produto no catálogo');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.textContaining('Código já cadastrado.'), findsOneWidget);
    expect(tester.widget<TextField>(code).focusNode!.hasFocus, isTrue);
    expect(code.hitTestable(), findsOneWidget);
    await tester.enterText(code, 'ABC2');
    await tester.pumpAndSettle();
    expect(find.textContaining('Código já cadastrado.'), findsNothing);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('New product starts clean after a saved product', (tester) async {
    size(tester, 390, 844);
    final bloc = portfolio();
    final product = CustomProductEntity(
      id: 'p1',
      ownerId: 'fixture',
      code: 'ABC',
      name: 'Fundo teste',
      category: 'Fundo',
      institution: 'Instituição teste',
      curveType: YieldCurveType.ipcaPlus,
      rateValue: 5.2,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
    when(() => bloc.state).thenReturn(
      initial.copyWith(snapshot: PortfolioSnapshot(customProducts: [product])),
    );
    await host(
      tester,
      bloc,
      const QuickComposerSheet(initialAssetClass: AssetClass.previdenciaOutros),
    );
    String value(String name) =>
        tester.widget<TextField>(field(name)).controller!.text;
    expect(value('Instituição'), isEmpty);
    expect(value('Taxa *'), isEmpty);
    final dropdown = find.byType(DropdownButton<String?>).first;
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ABC — Fundo teste').last);
    await tester.pumpAndSettle();
    expect(value('Instituição'), product.institution);
    await tester.enterText(field('Valor do aporte *'), '100');
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Novo produto customizado').last);
    await tester.pumpAndSettle();
    for (final name in [
      'Código',
      'Instituição',
      'Nome do produto',
      'Taxa *',
      'Valor do aporte *',
    ]) {
      expect(value(name), isEmpty, reason: name);
    }
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('Review at 320 and 200% allows cancellation without an event', (
    tester,
  ) async {
    size(tester, 320, 720);
    final bloc = portfolio();
    final search = _Search();
    when(() => search.state).thenReturn(const MarketSearchState());
    when(() => search.stream).thenAnswer((_) => const Stream.empty());
    when(() => search.close()).thenAnswer((_) async {});
    getIt.registerFactory<MarketSearchBloc>(() => search);
    addTearDown(() => getIt.unregister<MarketSearchBloc>());
    await host(
      tester,
      bloc,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => QuickComposerSheet.show(
            context,
            initialTicker: 'TESTE3',
            initialTxType: TransactionType.venda,
          ),
          child: const Text('Abrir venda'),
        ),
      ),
      scale: 2,
    );
    await tester.tap(find.text('Abrir venda'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Quantidade'), '2');
    await tester.enterText(field('Preço unitário'), '1.234,56');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    for (final action in [
      'Revisar venda',
      'Editar venda',
      'Revisar venda',
      'Cancelar',
    ]) {
      final button = find.text(action);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      if (action == 'Revisar venda') {
        expect(find.textContaining('1.234,56'), findsOneWidget);
        expect(find.textContaining('2.469,12'), findsOneWidget);
      }
    }
    verifyNever(() => bloc.add(any()));
  });

  testWidgets(
    'form waits for matching response, preserves rejection, sends once per tap pair',
    (tester) async {
      size(tester, 1200, 900);
      final bloc = portfolio();
      final search = _Search();
      final states = StreamController<PortfolioState>();
      whenListen(bloc, states.stream, initialState: initial);
      when(() => search.state).thenReturn(const MarketSearchState());
      when(() => search.stream).thenAnswer((_) => const Stream.empty());
      when(() => search.close()).thenAnswer((_) async {});
      getIt.registerFactory<MarketSearchBloc>(() => search);
      addTearDown(() => getIt.unregister<MarketSearchBloc>());
      addTearDown(states.close);
      await host(
        tester,
        bloc,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => QuickComposerSheet.show(
              context,
              initialTxType: TransactionType.venda,
              initialTicker: 'TESTE3',
            ),
            child: const Text('Abrir venda'),
          ),
        ),
      );
      await tester.tap(find.text('Abrir venda'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Quantidade'), '2');
      // The input has a separate editorial label rather than native decoration.
      final unit = find.byType(TextField).at(2);
      await tester.enterText(unit, '10');
      final review = find.text('Revisar venda');
      await tester.ensureVisible(review);
      await tester.tap(review);
      await tester.tap(review);
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
      expect(find.textContaining('Nenhuma ordem'), findsOneWidget);
      final button = find.text('Registrar venda no extrato');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      verify(() => bloc.add(any(that: isA<PortfolioTransactionRecorded>())))
          .called(1);
      expect(find.text('Registrando…'), findsOneWidget);
      states.add(
        initial.copyWith(
          transactionStatus: PortfolioTransactionStatus.rejected,
          transactionAttemptId: 'attempt-test',
          transactionError: 'Falha de teste',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Falha de teste'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Quantidade')).controller!.text,
        '2',
      );
      expect(review, findsOneWidget);
      await tester.ensureVisible(review);
      await tester.tap(review);
      await tester.pumpAndSettle();
      when(() => bloc.newAttemptId()).thenReturn('second-attempt');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      states.add(
        initial.copyWith(
          transactionStatus: PortfolioTransactionStatus.confirmed,
          transactionAttemptId: 'unrelated-attempt',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Registrar venda'), findsOneWidget);
      states.add(
        initial.copyWith(
          transactionStatus: PortfolioTransactionStatus.confirmed,
          transactionAttemptId: 'second-attempt',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Registrar venda'), findsNothing);
      expect(find.text('Abrir venda'), findsOneWidget);
    },
  );
}
