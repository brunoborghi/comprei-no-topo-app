import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_portfolio_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/entities/ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/repositories/ledger_repository.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/load_dividend_events.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/query_ledger.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Proventos e Extrato.
const proventosExtratoScreens = <ScreenStory>[
  ScreenStory('Proventos · Análise', [
    ScreenState('Pronto', _analysisReady),
    ScreenState('Carregando', _analysisLoading),
    ScreenState('Vazio', _analysisEmpty),
    ScreenState('Falha', _analysisFailed),
    ScreenState('Dado antigo', _analysisStale),
    ScreenState('Sem conexão', _analysisOffline),
    ScreenState('Dado antigo sem conexão', _analysisStaleOffline),
    ScreenState('Falha sem conexão', _analysisFailedOffline),
    ScreenState('Valores ocultos', _analysisReady, masked: true),
  ]),
  ScreenStory('Proventos · Mapa anual', [
    ScreenState('Pronto', _mapReady),
    ScreenState('Carregando', _mapLoading),
    ScreenState('Vazio', _mapEmpty),
    ScreenState('Falha', _mapFailed),
    ScreenState('Dado antigo', _mapStale),
    ScreenState('Sem conexão', _mapOffline),
    ScreenState('Dado antigo sem conexão', _mapStaleOffline),
    ScreenState('Valores ocultos', _mapReady, masked: true),
  ]),
  ScreenStory('Extrato', [
    ScreenState('Pronto', _statementReady),
    ScreenState('Com filtro', _statementFiltered),
    ScreenState('Carregando', _statementLoading),
    ScreenState('Vazio', _statementEmpty),
    ScreenState('Falha', _statementFailed),
    ScreenState('Dado antigo', _statementStale),
    ScreenState('Sem conexão', _statementOffline),
    ScreenState('Dado antigo sem conexão', _statementStaleOffline),
    ScreenState('Valores ocultos', _statementReady, masked: true),
  ]),
];

Widget _analysisReady(BuildContext _) =>
    const DividendsSample(DividendsSampleView.analysis);
Widget _analysisLoading(BuildContext _) => const DividendsSample(
  DividendsSampleView.analysis,
  DividendsSampleState.loading,
);
Widget _analysisEmpty(BuildContext _) => const DividendsSample(
  DividendsSampleView.analysis,
  DividendsSampleState.empty,
);
Widget _analysisFailed(BuildContext _) => const DividendsSample(
  DividendsSampleView.analysis,
  DividendsSampleState.failed,
);
Widget _analysisStale(BuildContext _) => const DividendsSample(
  DividendsSampleView.analysis,
  DividendsSampleState.stale,
);
Widget _analysisStaleOffline(BuildContext _) => const DividendsSample(
  DividendsSampleView.analysis,
  DividendsSampleState.staleOffline,
);
Widget _analysisFailedOffline(BuildContext _) => const DividendsSample(
  DividendsSampleView.analysis,
  DividendsSampleState.failedOffline,
);
Widget _analysisOffline(BuildContext _) => const DividendsSample(
  DividendsSampleView.analysis,
  DividendsSampleState.offline,
);

Widget _mapReady(BuildContext _) =>
    const DividendsSample(DividendsSampleView.map);
Widget _mapLoading(BuildContext _) => const DividendsSample(
  DividendsSampleView.map,
  DividendsSampleState.loading,
);
Widget _mapEmpty(BuildContext _) =>
    const DividendsSample(DividendsSampleView.map, DividendsSampleState.empty);
Widget _mapFailed(BuildContext _) =>
    const DividendsSample(DividendsSampleView.map, DividendsSampleState.failed);
Widget _mapStale(BuildContext _) =>
    const DividendsSample(DividendsSampleView.map, DividendsSampleState.stale);
Widget _mapStaleOffline(BuildContext _) => const DividendsSample(
  DividendsSampleView.map,
  DividendsSampleState.staleOffline,
);
Widget _mapOffline(BuildContext _) => const DividendsSample(
  DividendsSampleView.map,
  DividendsSampleState.offline,
);

Widget _statementReady(BuildContext _) =>
    const DividendsSample(DividendsSampleView.statement);
Widget _statementFiltered(BuildContext _) => const DividendsSample(
  DividendsSampleView.statement,
  DividendsSampleState.ready,
  'ITUB4',
);
Widget _statementLoading(BuildContext _) => const DividendsSample(
  DividendsSampleView.statement,
  DividendsSampleState.loading,
);
Widget _statementEmpty(BuildContext _) => const DividendsSample(
  DividendsSampleView.statement,
  DividendsSampleState.empty,
);
Widget _statementFailed(BuildContext _) => const DividendsSample(
  DividendsSampleView.statement,
  DividendsSampleState.failed,
);
Widget _statementStale(BuildContext _) => const DividendsSample(
  DividendsSampleView.statement,
  DividendsSampleState.stale,
);
Widget _statementStaleOffline(BuildContext _) => const DividendsSample(
  DividendsSampleView.statement,
  DividendsSampleState.staleOffline,
);
Widget _statementOffline(BuildContext _) => const DividendsSample(
  DividendsSampleView.statement,
  DividendsSampleState.offline,
);

enum DividendsSampleView { analysis, map, statement }

enum DividendsSampleState {
  ready,
  loading,
  empty,
  failed,
  stale,
  offline,
  staleOffline,
  failedOffline;

  bool get isOffline =>
      this == offline || this == staleOffline || this == failedOffline;
  bool get isStale => this == stale || this == staleOffline;
  bool get isFailed => this == failed || this == failedOffline;
}

/// A página de verdade com uma carteira fictícia, sem rede.
class DividendsSample extends StatefulWidget {
  const DividendsSample(
    this.view, [
    this.state = DividendsSampleState.ready,
    this.search,
  ]) : super(key: null);

  final DividendsSampleView view;
  final DividendsSampleState state;

  /// A busca com que o Extrato abre.
  final String? search;

  @override
  State<DividendsSample> createState() => _DividendsSampleState();
}

class _DividendsSampleState extends State<DividendsSample> {
  late final _portfolio = _Portfolio(_view(widget.state));

  @override
  void initState() {
    super.initState();
    // A página pede o próprio bloc. O catálogo não monta a injeção do app.
    if (!getIt.isRegistered<DividendsLedgerBloc>()) {
      getIt.registerFactory<DividendsLedgerBloc>(
        () => DividendsLedgerBloc(
          const DividendLedgerService(DividendsAnalyticsService()),
          const LoadDividendEvents(_NoEvents()),
        ),
      );
    }
  }

  @override
  void dispose() {
    unawaited(_portfolio.close());
    super.dispose();
  }

  LedgerBloc _history() {
    final privacy = context.read<PrivacyCubit>();
    return LedgerBloc(
      const QueryLedger(_History()),
      const _NoFile(),
      masked: () => privacy.state,
      privacyChanges: privacy.stream,
    );
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<PortfolioFeed>.value(value: PortfolioFeed(_portfolio)),
      Provider<PortfolioRefresh>.value(value: const _NoRefresh()),
      Provider<AssetDestinations>.value(
        value: AssetDestinations(
          compose: (
            _, {
            required initialTicker,
            required initialAssetClass,
          }) async {},
          details: ({
            required asset,
            required marketOnly,
            required embedInDrawer,
            required showBackHeader,
            required onAlert,
            required onChart,
          }) => const SizedBox.shrink(),
          amend: ({required transactionId}) => const SizedBox.shrink(),
        ),
      ),
    ],
    child: PortfolioEntryActions(
      compose: (_) {},
      importData: (_) {},
      child: ConnectionScope(
        signal: FixedConnection(offline: widget.state.isOffline),
        child: DividendsLedgerPage(
          openLedger: widget.view == DividendsSampleView.statement,
          initialSearch: widget.search,
          showMap: widget.view == DividendsSampleView.map,
          history: () => _history,
        ),
      ),
    ),
  );
}

class _Portfolio extends Cubit<PortfolioView> {
  _Portfolio(super.initialState);
}

final class _NoRefresh implements PortfolioRefresh {
  const _NoRefresh();
  @override
  void retry(PortfolioView origin) {}
  @override
  void reloadAfterImport(PortfolioView origin) {}
  @override
  void requestQuotes({Object? markets, Object? symbols}) {}
}

/// Nenhum evento novo: os pagamentos já estão na carteira de exemplo.
final class _NoEvents implements MarketQuotesRepository {
  const _NoEvents();

  /// A página só consulta os eventos.
  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<Result<CorporateEventsBatchEntity>> fetchCorporateEvents(
    List<String> tickers, {
    String range = '5y',
  }) async => Success(
    CorporateEventsBatchEntity(
      eventsByTicker: const {},
      tickersCount: tickers.length,
      totalEvents: 0,
      range: range,
      brapiTokenConfigured: false,
      fetchedAt: DateTime.utc(2026),
    ),
  );
}

final class _NoFile implements LedgerFile {
  const _NoFile();
  @override
  Future<Result<void>> save(String filename, String csv) async =>
      const Success(null);
}

final class _History implements LedgerRepository {
  const _History();
  @override
  bool get isCurrent => true;
  @override
  void cancel() {}
  @override
  Future<Result<LedgerPage>> read(
    LedgerFilters filters, {
    String? cursor,
    String? exportQuery,
  }) async => Success(
    LedgerPage(
      revision: 1,
      queryId: 'exemplo',
      complete: true,
      knownCount: 2,
      totalCount: 2,
      unpriced: 0,
      knownAmountBrl: 672,
      months: const [],
      rows: const [
        (
          id: 'h1',
          date: '2025-11-14',
          instrument: 'HGLG11',
          assetClass: 'FIIs',
          type: 'Rendimento',
          source: 'manual',
          status: 'Pago',
          amountBrl: 132,
        ),
        (
          id: 'h2',
          date: '2025-10-20',
          instrument: 'ITUB4',
          assetClass: 'Ações BR',
          type: 'JCP',
          source: 'manual',
          status: 'Pago',
          amountBrl: 540,
        ),
      ],
    ),
  );
}

PortfolioView _view(DividendsSampleState state) => PortfolioState(
  ownerId: 'exemplo',
  isAuthenticated: true,
  status: switch (state) {
    DividendsSampleState.loading => PortfolioLoadStatus.loading,
    DividendsSampleState.failed ||
    DividendsSampleState.failedOffline => PortfolioLoadStatus.failure,
    _ => PortfolioLoadStatus.ready,
  },
  readFailed: state.isStale,
  lastReadAt: DateTime(2026, 12, 28, 14, 2),
  snapshot: switch (state) {
    DividendsSampleState.loading ||
    DividendsSampleState.empty ||
    DividendsSampleState.failed ||
    DividendsSampleState.failedOffline => const PortfolioSnapshot(),
    _ => _snapshot(DateTime.now()),
  },
);

String _iso(DateTime day) => day.toIso8601String().substring(0, 10);

const _holdings = [
  ('VALE3', 'Vale', AssetClass.acoesBr, 300.0, 58.0, 62.18),
  ('ITUB4', 'Itaú Unibanco', AssetClass.acoesBr, 600.0, 31.0, 38.05),
  ('BBAS3', 'Banco do Brasil', AssetClass.acoesBr, 400.0, 26.4, 24.1),
  ('TAEE11', 'Taesa', AssetClass.acoesBr, 250.0, 34.2, 36.9),
  ('HGLG11', 'CSHG Logística', AssetClass.fiis, 120.0, 165.0, 158.2),
  ('KNRI11', 'Kinea Renda', AssetClass.fiis, 90.0, 141.0, 149.7),
  ('MXRF11', 'Maxi Renda', AssetClass.fiis, 1500.0, 10.1, 9.84),
  ('KO', 'Coca-Cola', AssetClass.stocksEua, 40.0, 61.0, 69.2),
];

/// Um ano fechado e o atual, com o que falta receber logo adiante.
PortfolioSnapshot _snapshot(DateTime now) {
  final transactions = <PortfolioTransactionEntity>[];
  void add(
    DateTime day,
    TransactionGroup group,
    TransactionType type,
    double total, {
    String? ticker,
    AssetClass assetClass = AssetClass.rendaFixa,
    double? quantity,
    double? unitPrice,
    String status = 'Confirmado',
    String notes = '',
  }) => transactions.add(
    PortfolioTransactionEntity(
      id: '${transactions.length}',
      ownerId: 'exemplo',
      date: _iso(day),
      group: group,
      type: type,
      ticker: ticker,
      assetClass: assetClass,
      quantity: quantity,
      unitPrice: unitPrice,
      currency: assetClass == AssetClass.stocksEua
          ? CurrencyCode.usd
          : CurrencyCode.brl,
      totalBrl: total,
      feesBrl: 0,
      status: status,
      notes: notes,
      createdAt: now,
      updatedAt: now,
    ),
  );

  for (final (i, (ticker, _, kind, quantity, average, _))
      in _holdings.indexed) {
    add(
      DateTime(now.year - 2, i + 1, 12),
      TransactionGroup.negociacao,
      TransactionType.compra,
      quantity * average * (kind == AssetClass.stocksEua ? 5.4 : 1),
      ticker: ticker,
      assetClass: kind,
      quantity: quantity,
      unitPrice: average,
      notes: i.isEven ? 'Compra na corretora' : '',
    );
  }
  // Até 13 de janeiro, o pagamento do mês cai no dia 1º: sem ele, o ano atual
  // abriria sem renda.
  final opening = now.month == 1 && now.day < 14;
  for (final (ticker, kind, months, quantity, unit) in [
    ('HGLG11', AssetClass.fiis, 1, 120.0, 1.1),
    ('KNRI11', AssetClass.fiis, 1, 90.0, 1.0),
    ('MXRF11', AssetClass.fiis, 1, 1500.0, .1),
    ('ITUB4', AssetClass.acoesBr, 3, 600.0, .402318),
    ('BBAS3', AssetClass.acoesBr, 4, 400.0, .75),
    ('VALE3', AssetClass.acoesBr, 6, 300.0, 2.09),
  ]) {
    for (var back = 0; back < 24; back++) {
      final day = DateTime(
        now.year,
        now.month - back,
        back == 0 && opening ? 1 : 14,
      );
      if (day.isAfter(now) || day.month % months != 0) continue;
      add(
        day,
        TransactionGroup.renda,
        kind == AssetClass.fiis
            ? TransactionType.rendimento
            : TransactionType.dividendo,
        // O ano anterior pagou menos, para os gráficos terem o que comparar.
        quantity * unit * (day.year == now.year ? 1 : .82),
        ticker: ticker,
        assetClass: kind,
        quantity: quantity,
        unitPrice: unit,
      );
    }
  }
  add(
    DateTime(now.year, now.month, 2),
    TransactionGroup.fluxoExterno,
    TransactionType.aporte,
    2500,
    notes: 'Aporte mensal',
  );
  for (final (ticker, days, total) in [
    ('HGLG11', 6, 132.0),
    ('ITUB4', 13, 241.4),
  ]) {
    add(
      now.add(Duration(days: days)),
      TransactionGroup.renda,
      ticker == 'HGLG11' ? TransactionType.rendimento : TransactionType.jcp,
      total,
      ticker: ticker,
      assetClass: ticker == 'HGLG11' ? AssetClass.fiis : AssetClass.acoesBr,
      status: 'A Receber',
    );
  }

  final last = DateTime(now.year, now.month - 1, 14);
  return PortfolioSnapshot(
    revision: 1,
    transactions: transactions,
    assets: [
      for (final (ticker, name, kind, quantity, average, price) in _holdings)
        PortfolioAssetEntity(
          id: ticker,
          ownerId: 'exemplo',
          ticker: ticker,
          name: name,
          assetClass: kind,
          sector: 'Exemplo',
          currency: kind == AssetClass.stocksEua
              ? CurrencyCode.usd
              : CurrencyCode.brl,
          quantity: quantity,
          avgPrice: average,
          currentPrice: price,
          fxRate: kind == AssetClass.stocksEua ? 5.4 : 1,
          balanceBrl:
              quantity * price * (kind == AssetClass.stocksEua ? 5.4 : 1),
          investedBrl:
              quantity * average * (kind == AssetClass.stocksEua ? 5.4 : 1),
          dy12m: 7.2,
          yoc12m: 8.1,
          createdAt: now,
          updatedAt: now,
        ),
    ],
    returnReport: ReturnReport(
      management: const ManagementReport.empty(),
      legacy: false,
      incomeEvidence: IncomeEvidence(
        revision: 1,
        managementOnly: true,
        evidence: [
          IncomeEvent(
            ticker: 'KO',
            eligibilityDay: _iso(last.subtract(const Duration(days: 34))),
            pay: _iso(last.subtract(const Duration(days: 20))),
            currency: 'USD',
            status: 'estimated',
            estimatedGross: 20.4,
          ),
        ],
        paymentHistory: PaymentHistory(
          from: _iso(last.subtract(const Duration(days: 30))),
          through: _iso(now),
          symbols: const ['HGLG11', 'KNRI11', 'KO'],
          days: [
            for (final (ticker, day, net) in [
              ('HGLG11', last, 132.0),
              ('KNRI11', last, 93.5),
              ('KO', last.subtract(const Duration(days: 20)), 96.12),
            ])
              PaymentDay(
                ticker: ticker,
                date: _iso(day),
                netBrl: net,
                count: 1,
                dated: true,
                blocked: false,
                principal: false,
                installments: [net],
              ),
          ],
        ),
      ),
    ),
  );
}
