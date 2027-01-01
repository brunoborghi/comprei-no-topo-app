import 'dart:async';

import 'package:comprei_no_topo_app/app/insights/asset.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/market_search_bloc.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/custom_products_overlay.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_amendment.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/transaction_draft.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/custom_product_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Registro e Produtos.
const registroScreens = <ScreenStory>[
  ScreenStory('Registro', [
    ScreenState('Compra', _purchase),
    ScreenState('Compra preenchida', _preview),
    ScreenState('Compra preenchida, valores ocultos', _preview, masked: true),
    ScreenState('Venda', _sale),
    ScreenState('Previdência e outros', _pension),
    ScreenState('Registrando', _recording),
    ScreenState('Carteira carregando', _composerLoading),
    ScreenState('Falha de leitura', _composerFailure),
    ScreenState('Pausado pelo administrador', _composerPaused),
  ]),
  ScreenStory('Produtos sem código', [
    ScreenState('Com produtos', _products),
    ScreenState('Carregando', _productsLoading),
    ScreenState('Vazio', _productsEmpty),
    ScreenState('Falha de leitura', _productsFailure),
    ScreenState('Dado antigo', _productsStale),
  ]),
];

/// A camada que a história abre.
enum RegistroLayer {
  purchase,

  /// A compra já digitada, com o painel Antes de comprar.
  preview,
  sale,
  pension,
  products;

  Future<void> open(BuildContext context, {bool useRootNavigator = true}) =>
      switch (this) {
        purchase || sale => QuickComposerSheet.show(
          context,
          useRootNavigator: useRootNavigator,
          initialTicker: 'ITUB4',
          initialTxType: this == sale
              ? TransactionType.venda
              : TransactionType.compra,
        ),
        // Sem ativo inicial, o formulário recupera o rascunho.
        preview => QuickComposerSheet.show(
          context,
          useRootNavigator: useRootNavigator,
        ),
        pension => QuickComposerSheet.show(
          context,
          useRootNavigator: useRootNavigator,
          initialAssetClass: AssetClass.previdenciaOutros,
        ),
        products => CustomProductsOverlay.show(
          context,
          useRootNavigator: useRootNavigator,
        ),
      };
}

/// Como a leitura da carteira terminou.
enum RegistroRead { ready, empty, loading, failure, stale, recording }

Widget _purchase(BuildContext _) => const _Stage(RegistroLayer.purchase);
Widget _preview(BuildContext _) => const _Stage(RegistroLayer.preview);
Widget _sale(BuildContext _) => const _Stage(RegistroLayer.sale);
Widget _pension(BuildContext _) => const _Stage(RegistroLayer.pension);
Widget _recording(BuildContext _) =>
    const _Stage(RegistroLayer.purchase, RegistroRead.recording);
Widget _composerLoading(BuildContext _) =>
    const _Stage(RegistroLayer.purchase, RegistroRead.loading);
Widget _composerFailure(BuildContext _) =>
    const _Stage(RegistroLayer.purchase, RegistroRead.failure);
Widget _composerPaused(BuildContext _) => const WithSettings(
  RemoteSettings(pauseTransactions: true),
  child: _Stage(RegistroLayer.purchase),
);
Widget _products(BuildContext _) => const _Stage(RegistroLayer.products);
Widget _productsLoading(BuildContext _) =>
    const _Stage(RegistroLayer.products, RegistroRead.loading);
Widget _productsEmpty(BuildContext _) =>
    const _Stage(RegistroLayer.products, RegistroRead.empty);
Widget _productsFailure(BuildContext _) =>
    const _Stage(RegistroLayer.products, RegistroRead.failure);
Widget _productsStale(BuildContext _) =>
    const _Stage(RegistroLayer.products, RegistroRead.stale);

/// Abre a camada sozinha, dentro do quadro do catálogo. Fechada, o botão abre
/// de novo.
class _Stage extends StatelessWidget {
  const _Stage(this.layer, [this.read = RegistroRead.ready]);
  final RegistroLayer layer;
  final RegistroRead read;

  @override
  Widget build(BuildContext context) => RegistroFixture(
    key: ValueKey((layer, read)),
    read: read,
    child: Navigator(
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (_) =>
            ColoredBox(color: context.cnt.canvas, child: _Launcher(layer)),
      ),
    ),
  );
}

class _Launcher extends StatefulWidget {
  const _Launcher(this.layer);
  final RegistroLayer layer;

  @override
  State<_Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<_Launcher> {
  void _open() {
    if (mounted) {
      unawaited(widget.layer.open(context, useRootNavigator: false));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  Widget build(BuildContext context) => Center(
    child: CntButton.secondary(label: 'Abrir', onPressed: _open),
  );
}

/// Carteira fictícia para o registro e os produtos. Nada sai do aparelho.
class RegistroFixture extends StatefulWidget {
  const RegistroFixture({
    super.key,
    this.read = RegistroRead.ready,
    required this.child,
  });
  final RegistroRead read;
  final Widget child;

  @override
  State<RegistroFixture> createState() => _RegistroFixtureState();
}

class _RegistroFixtureState extends State<RegistroFixture> {
  late final _book = _Book(widget.read);
  late final bool _ownsSearch, _ownsQuotes;

  @override
  void initState() {
    super.initState();
    // O registro pede a busca ao contêiner, que no catálogo está vazio.
    _ownsSearch = !getIt.isRegistered<MarketSearchBloc>();
    if (_ownsSearch) {
      getIt.registerFactory<MarketSearchBloc>(
        () => MarketSearchBloc(const _Market()),
      );
    }
    // E o painel Antes de comprar pede a ele a máxima de 52 semanas.
    _ownsQuotes = !getIt.isRegistered<MarketQuotesRepository>();
    if (_ownsQuotes) {
      getIt.registerSingleton<MarketQuotesRepository>(const _Market());
    }
  }

  @override
  void dispose() {
    if (_ownsSearch) getIt.unregister<MarketSearchBloc>();
    if (_ownsQuotes) getIt.unregister<MarketQuotesRepository>();
    _book.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      Provider<AssetInsightBuilders>.value(value: assetInsights),
      RepositoryProvider<PortfolioFeed>(create: (_) => PortfolioFeed(_book)),
      RepositoryProvider<PortfolioProducts>.value(value: _book),
      RepositoryProvider<PortfolioEntries>.value(value: _book),
      RepositoryProvider<PortfolioRefresh>.value(value: _book),
    ],
    child: widget.child,
  );
}

final _day = DateTime(2026, 4, 10);

final _full = PortfolioSnapshot(
  assets: [
    PortfolioAssetEntity(
      id: 'itub4',
      ownerId: 'catalogo',
      ticker: 'ITUB4',
      name: 'Itaú Unibanco',
      assetClass: AssetClass.acoesBr,
      sector: 'Bancos',
      currency: CurrencyCode.brl,
      quantity: 400,
      avgPrice: 28.4,
      currentPrice: 36.42,
      fxRate: 1,
      balanceBrl: 14568,
      investedBrl: 11360,
      createdAt: _day,
      updatedAt: _day,
    ),
    PortfolioAssetEntity(
      id: 'knri11',
      ownerId: 'catalogo',
      ticker: 'KNRI11',
      name: 'Kinea Renda Imobiliária',
      assetClass: AssetClass.fiis,
      sector: 'Híbrido',
      currency: CurrencyCode.brl,
      quantity: 30,
      avgPrice: 148.5,
      currentPrice: 158,
      fxRate: 1,
      balanceBrl: 4740,
      investedBrl: 4455,
      dy12m: 8.4,
      createdAt: _day,
      updatedAt: _day,
    ),
    PortfolioAssetEntity(
      id: 'ipca2035',
      ownerId: 'catalogo',
      ticker: 'IPCA2035',
      name: 'Tesouro IPCA+ 2035',
      assetClass: AssetClass.tesouro,
      sector: 'Tesouro',
      currency: CurrencyCode.brl,
      quantity: 9,
      avgPrice: 2200,
      currentPrice: 2310,
      fxRate: 1,
      balanceBrl: 20790,
      investedBrl: 19800,
      createdAt: _day,
      updatedAt: _day,
    ),
  ],
  customProducts: [
    CustomProductEntity(
      id: 'custom-PREV-DEMO',
      ownerId: 'catalogo',
      code: 'PREV-DEMO',
      name: 'Previdência Demonstração IPCA',
      category: 'Previdência Privada (VGBL)',
      institution: 'Instituição Exemplo',
      curveType: YieldCurveType.ipcaPlus,
      rateValue: 6.5,
      createdAt: _day,
      updatedAt: _day,
    ),
    CustomProductEntity(
      id: 'custom-CDB-DEMO',
      ownerId: 'catalogo',
      code: 'CDB-DEMO',
      name: 'CDB Demonstração',
      category: 'Renda Fixa Customizada',
      institution: 'Banco Exemplo',
      curveType: YieldCurveType.pctCdi,
      rateValue: 110,
      createdAt: _day,
      updatedAt: _day,
    ),
  ],
);

/// A compra da história: aumenta o peso de um fundo, perto da máxima.
const _draft = TransactionDraft(
  originOwnerId: 'catalogo',
  originAuthenticated: true,
  date: '2026-04-10',
  type: TransactionType.compra,
  ticker: 'KNRI11',
  assetName: 'Kinea Renda Imobiliária',
  assetClass: AssetClass.fiis,
  sector: 'Híbrido',
  currency: CurrencyCode.brl,
  quantity: 20,
  unitPrice: 160,
  totalBrl: 3200,
  feesBrl: 0,
  notes: '',
);

PortfolioSummaryEntity _summaryOf(PortfolioSnapshot snapshot) =>
    const PortfolioValuationService().computeSummary(snapshot);

class _Book extends Cubit<PortfolioState>
    implements PortfolioProducts, PortfolioEntries, PortfolioRefresh {
  _Book(RegistroRead read)
    : super(
        PortfolioState(
          ownerId: 'catalogo',
          isAuthenticated: true,
          status: switch (read) {
            RegistroRead.loading => PortfolioLoadStatus.loading,
            RegistroRead.failure ||
            RegistroRead.stale => PortfolioLoadStatus.failure,
            _ => PortfolioLoadStatus.ready,
          },
          readInProgress: read == RegistroRead.loading,
          readFailed:
              read == RegistroRead.failure || read == RegistroRead.stale,
          transactionStatus: read == RegistroRead.recording
              ? PortfolioTransactionStatus.pending
              : PortfolioTransactionStatus.idle,
          snapshot: switch (read) {
            RegistroRead.ready ||
            RegistroRead.stale ||
            RegistroRead.recording => _full,
            _ => const PortfolioSnapshot(),
          },
          summary: switch (read) {
            RegistroRead.loading || RegistroRead.failure => null,
            RegistroRead.empty => _summaryOf(const PortfolioSnapshot()),
            _ => _summaryOf(_full),
          },
        ),
      );

  int _attempts = 0;

  Future<void> _after(PortfolioState next) async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!isClosed) emit(next);
  }

  @override
  void saveCustomProduct(CustomProductEntity product) => _after(
    state.copyWith(
      snapshot: state.snapshot.copyWith(
        customProducts: [...state.snapshot.customProducts, product],
      ),
    ),
  );

  @override
  void retry(PortfolioView origin) {
    emit(
      state.copyWith(
        status: PortfolioLoadStatus.loading,
        readInProgress: true,
        readFailed: false,
      ),
    );
    _after(
      state.copyWith(
        status: PortfolioLoadStatus.ready,
        readInProgress: false,
        snapshot: _full,
        summary: _summaryOf(_full),
      ),
    );
  }

  @override
  void record(TransactionDraft draft) {
    final pending = state.copyWith(
      transactionAttemptId: draft.attemptId,
      transactionStatus: PortfolioTransactionStatus.pending,
    );
    emit(pending);
    _after(
      pending.copyWith(transactionStatus: PortfolioTransactionStatus.confirmed),
    );
  }

  /// Esta área só registra: corrigir e excluir ficam no Extrato e no Raio-X.
  @override
  void amend(TransactionAmendment amendment) {}

  @override
  String newAttemptId() => 'catalogo-${_attempts++}';

  @override
  TransactionDraft? get recoverableDraft => _draft;

  @override
  void discardDraft(String ownerId) {}

  @override
  void reloadAfterImport(PortfolioView origin) {}

  @override
  void requestQuotes({Object? markets, Object? symbols}) {}

  @override
  void updateValuation(
    PortfolioView origin, {
    required String ticker,
    double? manualBalanceBrl,
    bool clearManualBalance = false,
    YieldCurveConfig? yieldCurve,
  }) {}
}

/// A busca e o perfil respondem: são as únicas consultas desta área.
class _Market implements MarketQuotesRepository {
  const _Market();

  @override
  Future<Result<List<MarketSearchItemEntity>>> searchSymbols(
    String query, {
    String? market,
    MarketRead? read,
  }) async => const Success([
    MarketSearchItemEntity(
      symbol: 'HGLG11.SA',
      displayTicker: 'HGLG11',
      name: 'Pátria Logística',
      exchange: 'B3',
      quoteType: 'FII',
      assetClass: 'FIIs',
      price: 160.25,
      changePct: .5,
    ),
  ]);

  @override
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(
    String ticker, {
    MarketRead? read,
  }) async => Success(
    DynamicAssetProfileEntity(
      ticker: ticker,
      name: ticker,
      assetClass: '',
      sector: '',
      exchange: 'B3',
      currency: 'BRL',
      price: 158,
      fiftyTwoWeekHigh: 165,
      sparkline: const [],
      annualDps5y: const [],
      fundamentals: const AssetFundamentalsEntity(),
      events: const [],
      source: 'catalogo',
      brapiEnhanced: false,
      fetchedAt: _day,
    ),
  );

  @override
  Object? noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('Fora do registro.');
}
