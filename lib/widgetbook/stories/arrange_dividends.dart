import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/layout_cubit.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividend_ledger_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/services/dividends_analytics_service.dart';
import 'package:comprei_no_topo_app/features/dividends/domain/usecases/load_dividend_events.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/bloc/dividends_ledger_bloc.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/dividends_surfaces.dart';
import 'package:comprei_no_topo_app/features/dividends/presentation/pages/dividends_ledger_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_view.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_layouts.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

const _third = CntSpan.third, _half = CntSpan.half;
const _twoThirds = CntSpan.twoThirds, _full = CntSpan.full;

/// O dia das histórias. Fixo, para as imagens não mudarem com o calendário.
final _today = DateTime(2026, 9, 18);

/// Os blocos da análise e do Extrato em cada largura permitida.
final dividendsArrangeStories = <CatalogStory>[
  CatalogStory(
    'CntArrangedIncome',
    StoryFamily.surface,
    'Proventos organizado: cada bloco em cada largura que aceita.\n'
        'Declarado em `incomeSurface`; a página é a de verdade.',
    (_) => const [
      (
        'Meia, e terço com dois terços · 1920 px',
        CntArrangedIncome(
          size: Size(1920, 1700),
          spans: {
            IncomeBlock.monthly: _half,
            IncomeBlock.annual: _half,
            IncomeBlock.classes: _third,
            IncomeBlock.payers: _twoThirds,
            IncomeBlock.reconciliation: _half,
            IncomeBlock.stocks: _half,
          },
        ),
      ),
      (
        'Mensais em dois terços, classes em um terço · 1920 px',
        CntArrangedIncome(
          size: Size(1920, 1000),
          order: [
            IncomeBlock.monthly,
            IncomeBlock.classes,
            IncomeBlock.annual,
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          ],
          spans: {IncomeBlock.monthly: _twoThirds, IncomeBlock.classes: _third},
          hidden: {
            IncomeBlock.annual,
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          },
        ),
      ),
      (
        'Anuais e classes em metades · 1920 px',
        CntArrangedIncome(
          size: Size(1920, 1000),
          order: [
            IncomeBlock.annual,
            IncomeBlock.classes,
            IncomeBlock.monthly,
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          ],
          spans: {IncomeBlock.annual: _half, IncomeBlock.classes: _half},
          hidden: {
            IncomeBlock.monthly,
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          },
        ),
      ),
      (
        'Conferência em dois terços · 1920 px',
        CntArrangedIncome(
          size: Size(1920, 900),
          order: [
            IncomeBlock.reconciliation,
            IncomeBlock.classes,
            IncomeBlock.monthly,
            IncomeBlock.annual,
            IncomeBlock.payers,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          ],
          spans: {
            IncomeBlock.reconciliation: _twoThirds,
            IncomeBlock.classes: _third,
          },
          hidden: {
            IncomeBlock.monthly,
            IncomeBlock.annual,
            IncomeBlock.payers,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          },
        ),
      ),
      (
        'Stocks em dois terços · 1920 px',
        CntArrangedIncome(
          size: Size(1920, 900),
          order: [
            IncomeBlock.classes,
            IncomeBlock.stocks,
            IncomeBlock.monthly,
            IncomeBlock.annual,
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.paths,
          ],
          spans: {IncomeBlock.classes: _third, IncomeBlock.stocks: _twoThirds},
          hidden: {
            IncomeBlock.monthly,
            IncomeBlock.annual,
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.paths,
          },
        ),
      ),
      (
        'Dois terços ao lado de um terço · 1440 px',
        CntArrangedIncome(
          size: Size(1440, 2320),
          order: [
            IncomeBlock.annual,
            IncomeBlock.classes,
            IncomeBlock.monthly,
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          ],
          spans: {
            IncomeBlock.annual: _twoThirds,
            IncomeBlock.classes: _third,
            IncomeBlock.monthly: _full,
            IncomeBlock.payers: _full,
            IncomeBlock.reconciliation: _full,
            IncomeBlock.stocks: _full,
          },
        ),
      ),
      (
        'Inteira, com blocos ocultos · 390 px',
        CntArrangedIncome(
          size: Size(390, 2050),
          order: [
            IncomeBlock.classes,
            IncomeBlock.annual,
            IncomeBlock.monthly,
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          ],
          hidden: {
            IncomeBlock.payers,
            IncomeBlock.reconciliation,
            IncomeBlock.stocks,
            IncomeBlock.paths,
          },
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntArrangedStatement',
    StoryFamily.surface,
    'Extrato organizado: o resumo e o que falta receber, em cada largura.\n'
        'Os filtros ficam no topo e os realizados, no fim.',
    (_) => const [
      (
        'Meia · 1920 px',
        CntArrangedStatement(
          size: Size(1920, 900),
          spans: {
            StatementBlock.summary: _half,
            StatementBlock.receivables: _half,
          },
        ),
      ),
      (
        'A receber em um terço, antes do resumo em dois terços · 1920 px',
        CntArrangedStatement(
          size: Size(1920, 900),
          order: [StatementBlock.receivables, StatementBlock.summary],
          spans: {
            StatementBlock.summary: _twoThirds,
            StatementBlock.receivables: _third,
          },
        ),
      ),
      (
        'Inteira · 1440 px',
        CntArrangedStatement(
          size: Size(1440, 1000),
          order: [StatementBlock.receivables, StatementBlock.summary],
          spans: {
            StatementBlock.summary: _full,
            StatementBlock.receivables: _full,
          },
        ),
      ),
    ],
  ),
];

/// A análise de Proventos com um arranjo gravado.
class CntArrangedIncome extends StatelessWidget {
  const CntArrangedIncome({
    super.key,
    required this.size,
    this.order,
    this.spans = const {},
    this.hidden = const {},
  });

  final Size size;
  final List<String>? order;
  final Map<String, CntSpan> spans;
  final Set<String> hidden;

  @override
  Widget build(BuildContext context) => _Arranged(
    size: size,
    surface: incomeSurface(IncomeGrid.single),
    order: order,
    spans: spans,
    hidden: hidden,
  );
}

/// O Extrato com um arranjo gravado.
class CntArrangedStatement extends StatelessWidget {
  const CntArrangedStatement({
    super.key,
    required this.size,
    this.order,
    this.spans = const {},
  });

  final Size size;
  final List<String>? order;
  final Map<String, CntSpan> spans;

  @override
  Widget build(BuildContext context) => _Arranged(
    size: size,
    surface: statementSurface(beside: false),
    order: order,
    spans: spans,
    statement: true,
  );
}

/// A página de verdade, com uma carteira fictícia e sem rede.
class _Arranged extends StatefulWidget {
  const _Arranged({
    required this.size,
    required this.surface,
    required this.order,
    required this.spans,
    this.hidden = const {},
    this.statement = false,
  });

  final Size size;
  final CntArrangeSurface surface;
  final List<String>? order;
  final Map<String, CntSpan> spans;
  final Set<String> hidden;
  final bool statement;

  @override
  State<_Arranged> createState() => _ArrangedState();
}

class _ArrangedState extends State<_Arranged> {
  late final _feed = _Feed(
    PortfolioState(
      ownerId: 'exemplo',
      isAuthenticated: true,
      status: PortfolioLoadStatus.ready,
      lastReadAt: _today,
      snapshot: _snapshot(),
    ),
  );
  late final _layouts = LayoutCubit(
    CatalogLayouts(
      LayoutDocument(
        forms: {
          CntLayoutForm.forWidth(widget.size.width): {
            widget.surface.id: ScreenLayout(
              order:
                  widget.order ??
                  [for (final spec in widget.surface.specs) spec.id],
              spans: widget.spans,
              hidden: widget.hidden,
            ),
          },
        },
      ),
    ),
  );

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
    unawaited(_feed.close());
    unawaited(_layouts.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<PortfolioFeed>.value(value: PortfolioFeed(_feed)),
      BlocProvider<LayoutCubit>.value(value: _layouts),
    ],
    child: StoryStage(
      size: widget.size,
      // A tela vem reduzida: serve para ver o arranjo, e não para usar.
      child: IgnorePointer(
        child: DividendsLedgerPage(
          openLedger: widget.statement,
          history: () => null,
          today: _today,
        ),
      ),
    ),
  );
}

class _Feed extends Cubit<PortfolioView> {
  _Feed(super.initialState);
}

/// Nenhum evento novo: os pagamentos já estão na carteira.
final class _NoEvents implements MarketQuotesRepository {
  const _NoEvents();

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
      fetchedAt: _today,
    ),
  );
}

String _iso(DateTime day) => day.toIso8601String().substring(0, 10);

/// Ativo, classe, quantidade, preço médio, preço, meses entre pagamentos e
/// valor por cota.
const _holdings = [
  ('HGLG11', AssetClass.fiis, 120.0, 165.0, 158.2, 1, 1.1),
  ('KNRI11', AssetClass.fiis, 90.0, 141.0, 149.7, 1, 1.0),
  ('ITUB4', AssetClass.acoesBr, 600.0, 31.0, 38.05, 3, .41),
  ('VALE3', AssetClass.acoesBr, 300.0, 58.0, 62.18, 6, 2.09),
  ('KO', AssetClass.stocksEua, 40.0, 61.0, 69.2, 3, 2.6),
];

PortfolioSnapshot _snapshot() {
  final transactions = <PortfolioTransactionEntity>[];
  void add(
    DateTime day,
    TransactionType type,
    (String, AssetClass) asset,
    double quantity,
    double unit, {
    String status = 'Confirmado',
  }) => transactions.add(
    PortfolioTransactionEntity(
      id: '${transactions.length}',
      ownerId: 'exemplo',
      date: _iso(day),
      group: type == TransactionType.compra
          ? TransactionGroup.negociacao
          : TransactionGroup.renda,
      type: type,
      ticker: asset.$1,
      assetClass: asset.$2,
      quantity: quantity,
      unitPrice: unit,
      currency: CurrencyCode.brl,
      totalBrl: quantity * unit,
      feesBrl: 0,
      status: status,
      notes: '',
      createdAt: _today,
      updatedAt: _today,
    ),
  );

  for (final (ticker, kind, quantity, average, _, months, unit) in _holdings) {
    final asset = (ticker, kind);
    final income = kind == AssetClass.fiis
        ? TransactionType.rendimento
        : TransactionType.dividendo;
    add(
      DateTime(2024, 1, 12),
      TransactionType.compra,
      asset,
      quantity,
      average,
    );
    for (var back = 0; back < 21; back++) {
      final day = DateTime(_today.year, _today.month - back, 14);
      if (day.month % months != 0) continue;
      add(day, income, asset, quantity, unit * (back < 9 ? 1 : .82));
    }
    if (months == 1) {
      add(
        DateTime(2026, 9, 25),
        income,
        asset,
        quantity,
        unit,
        status: 'A Receber',
      );
    }
  }

  return PortfolioSnapshot(
    revision: 1,
    transactions: transactions,
    assets: [
      for (final (ticker, kind, quantity, average, price, _, _) in _holdings)
        PortfolioAssetEntity(
          id: ticker,
          ownerId: 'exemplo',
          ticker: ticker,
          name: ticker,
          assetClass: kind,
          sector: 'Exemplo',
          currency: CurrencyCode.brl,
          quantity: quantity,
          avgPrice: average,
          currentPrice: price,
          fxRate: 1,
          balanceBrl: quantity * price,
          investedBrl: quantity * average,
          dy12m: 7.2,
          yoc12m: 8.1,
          createdAt: _today,
          updatedAt: _today,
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
            eligibilityDay: '2026-07-11',
            pay: '2026-07-25',
            currency: 'USD',
            status: 'estimated',
            estimatedGross: 20.4,
          ),
        ],
        paymentHistory: PaymentHistory(
          from: '2026-07-15',
          through: '2026-09-18',
          symbols: const ['HGLG11', 'KNRI11', 'KO'],
          days: [
            PaymentDay(
              ticker: 'HGLG11',
              date: '2026-08-14',
              netBrl: 132,
              count: 1,
              dated: true,
              blocked: false,
              principal: false,
              installments: const [132],
            ),
            PaymentDay(
              ticker: 'KNRI11',
              date: '2026-08-14',
              netBrl: 93.5,
              count: 1,
              dated: true,
              blocked: false,
              principal: false,
              installments: const [93.5],
            ),
            PaymentDay(
              ticker: 'KO',
              date: '2026-07-25',
              netBrl: 96.12,
              count: 1,
              dated: true,
              blocked: false,
              principal: false,
              installments: const [96.12],
            ),
          ],
        ),
      ),
    ),
  );
}
