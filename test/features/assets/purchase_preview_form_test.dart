import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/insights/presentation/widgets/purchase_preview_panel.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/registro.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../support/cnt_app.dart';

/// Responde o perfil quando o teste manda.
class _Profiles implements MarketQuotesRepository {
  final asked =
      <
        ({
          String ticker,
          MarketRead read,
          Completer<Result<DynamicAssetProfileEntity>> answer,
        })
      >[];

  @override
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(
    String ticker, {
    MarketRead? read,
  }) {
    final answer = Completer<Result<DynamicAssetProfileEntity>>();
    asked.add((ticker: ticker, read: read!, answer: answer));
    return answer.future;
  }

  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Fora do teste.');
}

Result<DynamicAssetProfileEntity> _profile(
  String ticker,
  double? high, {
  String currency = 'BRL',
}) => Success(
  DynamicAssetProfileEntity(
    ticker: ticker,
    name: ticker,
    assetClass: '',
    sector: '',
    exchange: '',
    currency: currency,
    price: 100,
    fiftyTwoWeekHigh: high,
    sparkline: const [],
    annualDps5y: const [],
    fundamentals: const AssetFundamentalsEntity(),
    events: const [],
    source: 'teste',
    brapiEnhanced: false,
    fetchedAt: DateTime(2026, 12, 1),
  ),
);

const _unlinked = AssetInsightBuilders(
  thesis: _noAsset,
  earningsNote: _noAsset,
  purchasePreview: _noPreview,
);
Widget? _noAsset(BuildContext _, {required Object asset}) => null;
Widget? _noPreview(
  BuildContext _, {
  required String ticker,
  required AssetClass assetClass,
  required double quantity,
  required double priceBrl,
  required double price,
  required CurrencyCode currency,
}) => null;

void main() {
  late _Profiles market;
  setUp(() {
    market = _Profiles();
    getIt.registerSingleton<MarketQuotesRepository>(market);
  });
  tearDown(() => getIt.unregister<MarketQuotesRepository>());

  final panel = find.byType(PurchasePreviewPanel);
  Finder inPanel(String text) =>
      find.descendant(of: panel, matching: find.text(text));
  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is CntFieldWell && w.label == label),
    matching: find.byType(TextField),
  );

  Future<void> open(
    WidgetTester tester, {
    RegistroRead read = RegistroRead.ready,
    bool masked = false,
    bool linked = true,
    String? ticker = 'ITUB4',
    AssetClass? assetClass,
    TransactionType type = TransactionType.compra,
  }) async {
    tester.view
      ..physicalSize = const Size(1200, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final privacy = await testPrivacy();
    addTearDown(privacy.close);
    await privacy.setMasked(masked);
    late BuildContext page;
    Widget app = MaterialApp(
      theme: CntTheme.dark(),
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: app!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    if (!linked) app = Provider.value(value: _unlinked, child: app);
    await tester.pumpWidget(
      InheritedProvider.value(
        value: privacy,
        child: RegistroFixture(read: read, child: app),
      ),
    );
    unawaited(
      QuickComposerSheet.show(
        page,
        initialTicker: ticker,
        initialAssetClass: assetClass,
        initialTxType: type,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> fill(WidgetTester tester, String quantity, String price) async {
    await tester.enterText(field('Quantidade'), quantity);
    await tester.pump();
    await tester.enterText(field('Preço unitário'), price);
    await tester.pump();
  }

  Future<void> change(WidgetTester tester, String tab) async {
    await tester.tap(
      find.descendant(
        of: find.byType(QuickComposerSheet),
        matching: find.text(tab),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('aparece com a compra completa e recalcula a cada campo', (
    tester,
  ) async {
    // ITUB4: R$ 14.568 de R$ 40.098.
    await open(tester);
    expect(panel, findsNothing);
    expect(market.asked, isEmpty);
    await tester.enterText(field('Quantidade'), '100');
    await tester.pump();
    expect(panel, findsNothing);
    await tester.enterText(field('Preço unitário'), '40');
    await tester.pump();
    expect(inPanel('36,3% → 42,1%'), findsNWidgets(2));
    await tester.enterText(field('Quantidade'), '200');
    await tester.pump();
    expect(inPanel('36,3% → 46,9%'), findsNWidgets(2));
    await tester.enterText(field('Preço unitário'), '20');
    await tester.pump();
    expect(inPanel('36,3% → 42,1%'), findsNWidgets(2));
    await tester.enterText(field('Quantidade'), '');
    await tester.pump();
    expect(panel, findsNothing);
    await tester.enterText(field('Quantidade'), '200');
    await tester.pump();
    expect(panel, findsOneWidget);
    expect(market.asked.map((r) => r.ticker), ['ITUB4'], reason: 'Uma leitura');
  });

  testWidgets('a máxima chega depois, com a marca e sem travar o botão', (
    tester,
  ) async {
    await open(tester);
    await fill(tester, '10', '97');
    const row = 'Distância da máxima de 52 semanas';
    expect(inPanel(row), findsNothing);
    market.asked.single.answer.complete(_profile('ITUB4.SA', 100));
    await tester.pump();
    await tester.pump();
    expect(inPanel(row), findsOneWidget);
    expect(inPanel('3% abaixo'), findsOneWidget);
    expect(inPanel('A 3% da máxima de 52 semanas'), findsOneWidget);
    final action = tester.widget<CntButton>(
      find.descendant(
        of: find.byType(CntActionBar),
        matching: find.widgetWithText(CntButton, 'Registrar compra'),
      ),
    );
    expect(action.onPressed, isNotNull);
    // O preço muda a distância sem ler de novo.
    await tester.enterText(field('Preço unitário'), '80');
    await tester.pump();
    expect(inPanel('20% abaixo'), findsOneWidget);
    expect(market.asked, hasLength(1));
  });

  testWidgets('falha, máxima ausente e perfil de outro ativo tiram a linha', (
    tester,
  ) async {
    for (final answer in [
      const Err<DynamicAssetProfileEntity>(NetworkFailure()),
      _profile('ITUB4', null),
      _profile('PETR4', 100),
      _profile('ITUB4', 100, currency: 'USD'),
    ]) {
      market.asked.clear();
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await fill(tester, '10', '97');
      market.asked.single.answer.complete(answer);
      await tester.pump();
      await tester.pump();
      expect(panel, findsOneWidget);
      expect(find.textContaining('52 semanas'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('trocar de ativo cancela a leitura e não usa a atrasada', (
    tester,
  ) async {
    await open(tester);
    await fill(tester, '10', '97');
    final first = market.asked.single;
    await change(tester, 'Trocar');
    expect(first.read.cancelled, isTrue);
    expect(panel, findsNothing);
    await tester.enterText(field('Ativo'), 'KNRI11');
    await tester.pump(const Duration(seconds: 1));
    expect(market.asked, hasLength(1), reason: 'Digitar o código não lê');
    await fill(tester, '10', '97');
    expect(market.asked.map((r) => r.ticker), ['ITUB4', 'KNRI11']);
    first.answer.complete(_profile('ITUB4', 100));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('52 semanas'), findsNothing);
  });

  testWidgets('abrir o teclado em tela baixa não lê a máxima de novo', (
    tester,
  ) async {
    await open(tester);
    tester.view.physicalSize = const Size(390, 800);
    await tester.pump(const Duration(seconds: 1));
    await fill(tester, '10', '97');
    final asked = market.asked.length;
    market.asked.last.answer.complete(_profile('ITUB4', 100));
    await tester.pump();
    await tester.pump();
    for (final keyboard in [450.0, 0.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      await tester.pump(const Duration(seconds: 1));
      expect(inPanel('3% abaixo'), findsOneWidget);
      expect(market.asked, hasLength(asked));
    }
  });

  testWidgets('fechar o registro cancela a leitura', (tester) async {
    await open(tester);
    await fill(tester, '10', '97');
    await tester.pumpWidget(const SizedBox());
    expect(market.asked.single.read.cancelled, isTrue);
    market.asked.single.answer.complete(_profile('ITUB4', 100));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('some em venda, em outros tipos e em previdência', (
    tester,
  ) async {
    await open(tester);
    await fill(tester, '10', '30');
    expect(panel, findsOneWidget);
    await change(tester, 'Venda');
    await fill(tester, '10', '30');
    expect(panel, findsNothing);
    await change(tester, 'Outros');
    await fill(tester, '10', '30');
    expect(panel, findsNothing);
    await change(tester, 'Compra');
    await fill(tester, '10', '30');
    expect(panel, findsOneWidget);
    await change(tester, 'Previdência e outros');
    expect(panel, findsNothing);
  });

  testWidgets('não aparece em Tesouro nem em Renda Fixa', (tester) async {
    for (final assetClass in [AssetClass.tesouro, AssetClass.rendaFixa]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, ticker: 'IPCA2035', assetClass: assetClass);
      await fill(tester, '1', '2300');
      expect(panel, findsNothing);
    }
    expect(market.asked, isEmpty);
  });

  testWidgets('em dólar, espera o total em reais da nota', (tester) async {
    await open(tester, ticker: 'AAPL', assetClass: AssetClass.stocksEua);
    await fill(tester, '2', '200');
    expect(panel, findsNothing);
    await tester.enterText(field('Total da operação'), '2000');
    await tester.pump();
    expect(inPanel('0% → 4,8%'), findsNWidgets(2));
    expect(inPanel(CntFormat.brl(1000)), findsOneWidget);
  });

  testWidgets('em dólar, compara o preço da nota com a máxima em dólar', (
    tester,
  ) async {
    for (final currency in ['USD', 'BRL']) {
      market.asked.clear();
      await tester.pumpWidget(const SizedBox());
      await open(tester, ticker: 'AAPL', assetClass: AssetClass.stocksEua);
      await fill(tester, '2', '200');
      await tester.enterText(field('Total da operação'), '2000');
      await tester.pump();
      market.asked.single.answer.complete(
        _profile('AAPL', 250, currency: currency),
      );
      await tester.pump();
      await tester.pump();
      expect(panel, findsOneWidget);
      expect(
        inPanel('20% abaixo'),
        currency == 'USD' ? findsOneWidget : findsNothing,
      );
      expect(
        find.textContaining('52 semanas'),
        currency == 'USD' ? findsOneWidget : findsNothing,
      );
    }
  });

  testWidgets('carteira não lida não vira 0%', (tester) async {
    for (final read in [RegistroRead.loading, RegistroRead.failure]) {
      await tester.pumpWidget(const SizedBox());
      await open(tester, read: read);
      await fill(tester, '10', '30');
      expect(panel, findsNothing, reason: read.name);
    }
  });

  testWidgets('valores ocultos: cobre o médio e o Magic Number', (
    tester,
  ) async {
    await open(tester, ticker: 'KNRI11', masked: true);
    await fill(tester, '20', '160');
    market.asked.single.answer.complete(_profile('KNRI11', 200));
    await tester.pump();
    await tester.pump();
    expect(inPanel('11,8% → 18,3%'), findsNWidgets(2));
    expect(inPanel('20% abaixo'), findsOneWidget);
    expect(inPanel('R\$ •••••'), findsNWidgets(2));
    expect(inPanel('•••••'), findsNWidgets(2));
    expect(inPanel('20%'), findsNothing);
    expect(
      find.descendant(of: panel, matching: find.textContaining('148,5')),
      findsNothing,
    );
  });

  for (final linked in [true, false]) {
    testWidgets('um toque grava, ${linked ? 'com' : 'sem'} o painel', (
      tester,
    ) async {
      await open(tester, linked: linked);
      await fill(tester, '10', '97');
      if (linked) {
        market.asked.single.answer.complete(_profile('ITUB4', 97));
        await tester.pump();
      }
      expect(panel, linked ? findsOneWidget : findsNothing);
      await tester.tap(find.text('Registrar compra').last);
      await tester.pump();
      expect(find.text('Registrando…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(QuickComposerSheet), findsNothing);
    });
  }
}
