import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_raiox_pane.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/asset_display_profile_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_tese.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// Raio-X.
const raioXScreens = <ScreenStory>[
  ScreenStory('Raio-X', [
    ScreenState('Fundamentos', _business),
    ScreenState('Técnica', _price),
    ScreenState('Técnica, com meses estimados', _estimated),
    ScreenState('Fundo imobiliário', _fund),
    ScreenState('Indicador divergente e retido', _checked),
    ScreenState('Falha só nos indicadores', _unmeasured),
    ScreenState('Carregando', _loading),
    ScreenState('Falha', _failed),
    ScreenState('Dado antigo, depois da falha', _outdated),
    ScreenState('Sem conexão', _offline),
    ScreenState('Sem dado na fonte', _empty),
    ScreenState('Consulta de mercado sem gráfico', _market),
    ScreenState('Ação dos EUA', _abroad),
    ScreenState('Renda fixa', _bond),
    ScreenState('Fundamentos, com tese e balanço', _businessThesis),
    ScreenState('Renda fixa, com tese', _bondThesis),
    ScreenState('Previdência em cotas', _plan),
    ScreenState('Valores ocultos', _business, masked: true),
    ScreenState('Valores ocultos, Técnica', _price, masked: true),
  ]),
];

Widget _business(BuildContext _) =>
    const RaioXPreview(key: ValueKey('fundamentos'));
Widget _price(BuildContext _) =>
    const RaioXPreview(key: ValueKey('tecnica'), lens: CntLens.price);
Widget _estimated(BuildContext _) => const RaioXPreview(
  key: ValueKey('estimados'),
  lens: CntLens.price,
  estimated: true,
);
Widget _fund(BuildContext _) =>
    const RaioXPreview(key: ValueKey('fundo'), kind: RaioXPreviewKind.fund);
Widget _checked(BuildContext _) =>
    const RaioXPreview(key: ValueKey('conferencia'), checked: true);
Widget _unmeasured(BuildContext _) => const RaioXPreview(
  key: ValueKey('falha-indicadores'),
  indicators: RaioXAnswer.failed,
);
Widget _loading(BuildContext _) => const RaioXPreview(
  key: ValueKey('carregando'),
  kind: RaioXPreviewKind.unpriced,
  answer: RaioXAnswer.loading,
);
Widget _failed(BuildContext _) => const RaioXPreview(
  key: ValueKey('falha'),
  kind: RaioXPreviewKind.unpriced,
  answer: RaioXAnswer.failed,
);
Widget _outdated(BuildContext _) => const RaioXPreview(
  key: ValueKey('falha-com-preco'),
  answer: RaioXAnswer.failed,
);
Widget _offline(BuildContext _) =>
    const RaioXPreview(key: ValueKey('sem-conexao'), offline: true);
Widget _empty(BuildContext _) => const RaioXPreview(
  key: ValueKey('sem-dado'),
  kind: RaioXPreviewKind.unpriced,
  answer: RaioXAnswer.empty,
);
Widget _market(BuildContext _) => const RaioXPreview(
  key: ValueKey('consulta'),
  kind: RaioXPreviewKind.unlisted,
  lens: CntLens.price,
);
Widget _abroad(BuildContext _) =>
    const RaioXPreview(key: ValueKey('eua'), kind: RaioXPreviewKind.abroad);
Widget _bond(BuildContext _) => const RaioXPreview(
  key: ValueKey('renda-fixa'),
  kind: RaioXPreviewKind.bond,
);

Widget _businessThesis(BuildContext _) => const RaioXPreview(
  key: ValueKey('fundamentos-tese'),
  insights: raioXInsights,
);
Widget _bondThesis(BuildContext _) => const RaioXPreview(
  key: ValueKey('renda-fixa-tese'),
  kind: RaioXPreviewKind.bond,
  insights: raioXInsights,
);

Widget _plan(BuildContext _) => const RaioXPreview(
  key: ValueKey('previdencia'),
  kind: RaioXPreviewKind.plan,
  answer: RaioXAnswer.empty,
);

/// Como as consultas de mercado respondem.
enum RaioXAnswer { ready, loading, failed, empty }

enum RaioXPreviewKind {
  stock,
  fund,

  /// A carteira não tem o preço: ele depende da consulta.
  unpriced,

  /// Fora da carteira e sem gráfico ao vivo.
  unlisted,
  abroad,
  bond,

  /// Previdência avaliada pela cota do plano.
  plan,

  /// A cota está atrasada mais de dois meses.
  planOutdated,

  /// Em cotas, sem a cota.
  planMissing,

  /// Ainda lançada em reais, um aporte por mês.
  planInReais,
}

/// O Raio-X de um ativo fictício, sem rede: página no celular e, a partir do
/// tablet, a largura do painel, encostada na margem direita.
class RaioXPreview extends StatefulWidget {
  const RaioXPreview({
    super.key,
    this.kind = RaioXPreviewKind.stock,
    this.answer = RaioXAnswer.ready,
    this.indicators,
    this.checked = false,
    this.lens = CntLens.business,
    this.offline = false,
    this.estimated = false,
    this.insights,
  });

  /// A tese e o último balanço. Nulo, os do app, que aqui não têm de onde ler.
  final AssetInsightBuilders? insights;
  final RaioXPreviewKind kind;
  final RaioXAnswer answer;

  /// Como a leitura dos indicadores responde. Nula, como as outras.
  final RaioXAnswer? indicators;

  /// Um indicador divergente e um retido.
  final bool checked;
  final CntLens lens;
  final bool offline;

  /// Um em cada três meses tem só o retorno estimado, e o risco os usa.
  final bool estimated;

  @override
  State<RaioXPreview> createState() => _RaioXPreviewState();
}

class _RaioXPreviewState extends State<RaioXPreview> {
  late final _asset = _assetOf(widget.kind);
  late final _portfolio = _Portfolio(_asset, estimated: widget.estimated);
  late final _lens = LensCubit(_Lens(widget.lens));

  @override
  void dispose() {
    _portfolio.close();
    _lens.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final answer = widget.answer;
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < CntBreakpoint.tablet.min;
    final pane = SecurityRaioXPane(
      asset: _asset,
      marketOnly: widget.kind == RaioXPreviewKind.unlisted,
      embedInDrawer: !phone,
      profile: () => LoadSecurityProfile(_Quotes(answer)),
      fundamentals: () => LoadTickerFundamentals(
        _Statements(widget.indicators ?? answer, checked: widget.checked),
      ),
      candles: () => LoadMarketCandles(_Market(answer)),
      statements: () => CvmFinancialsBloc(_Statements(answer)),
      benchmark: () => null,
      onAlert: () {},
      onChart: () {},
    );
    final insights = widget.insights;
    final body = AppPortfolioScope.value(
      value: _portfolio,
      child: MultiProvider(
        providers: [
          Provider<AssetAnalysisBuilder>.value(value: _analysis),
          if (insights != null)
            Provider<AssetInsightBuilders>.value(value: insights),
        ],
        child: BlocProvider.value(
          value: _lens,
          child: phone
              ? pane
              : Padding(
                  padding: EdgeInsets.all(CntPageScaffold.marginFor(width)),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: SizedBox(
                      width: AppLayoutTokens.drawerWidth(
                        width,
                        minimum: CntPanelSize.lg.width,
                      ),
                      child: pane,
                    ),
                  ),
                ),
        ),
      ),
    );
    return widget.offline
        ? ConnectionScope(signal: const _Offline(), child: body)
        : body;
  }
}

class _Offline implements ConnectionSignal {
  const _Offline();

  @override
  bool get offline => true;

  @override
  Stream<bool> get changes => const Stream.empty();
}

/// A IA fica no servidor. O catálogo mostra só o lugar dela.
Widget _analysis({required PortfolioAssetEntity asset}) => const CntSectionCard(
  embedded: true,
  title: 'Análise fundamentalista com IA',
  child: Text('Peça uma leitura educativa deste ativo.'),
);

class _Lens implements DevicePreferences {
  _Lens(this.lens);

  @override
  CntLens lens;

  @override
  Future<void> setLens(CntLens lens) async => this.lens = lens;

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Portfolio extends Cubit<PortfolioState> implements PortfolioBloc {
  _Portfolio(PortfolioAssetEntity asset, {bool estimated = false})
    : super(_stateOf(asset, estimated: estimated));

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

/// A resposta de uma consulta: não chega, falha ou traz [data].
Future<Result<T>> _reply<T>(RaioXAnswer answer, T data) => switch (answer) {
  RaioXAnswer.loading => Completer<Result<T>>().future,
  RaioXAnswer.failed => Future.value(const Err(NetworkFailure())),
  _ => Future.value(Success(data)),
};

class _Quotes implements MarketQuotesRepository {
  const _Quotes(this.answer);
  final RaioXAnswer answer;

  @override
  Future<Result<DynamicAssetProfileEntity>> fetchAssetProfile(
    String ticker, {
    MarketRead? read,
  }) => _reply(
    answer,
    _profile(ticker, full: answer == RaioXAnswer.ready && ticker != _cdb),
  );

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Market implements LiveMarketRepository {
  const _Market(this.answer);
  final RaioXAnswer answer;

  @override
  Future<Result<CandleSeriesEntity>> fetchCandles({
    required String symbol,
    String range = '6mo',
    String interval = '1d',
    MarketRead? read,
  }) => _reply(
    answer,
    CandleSeriesEntity(
      symbol: symbol,
      resolvedSymbol: symbol,
      name: symbol,
      exchange: '',
      currency: _isUsd(symbol) ? 'USD' : 'BRL',
      range: range,
      interval: interval,
      isIntraday: false,
      fetchedAt: _today,
      regularMarketPrice: _quote(symbol, _today),
      bars: answer == RaioXAnswer.empty
          ? const []
          : [
              for (var days = 1000; days >= 0; days--)
                _bar(symbol, _today.subtract(Duration(days: days))),
            ],
    ),
  );

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Statements implements MarketIntelligenceRepository {
  const _Statements(this.answer, {this.checked = false});
  final RaioXAnswer answer;
  final bool checked;

  @override
  Future<Result<Reading<TickerFundamentals>>> getTickerFundamentals(
    String ticker, {
    MarketRead? read,
  }) => _reply(
    answer,
    answer == RaioXAnswer.empty || _isUsd(ticker)
        ? const ReadingMissing(ReadingGap.notAvailable)
        : ReadingReady(_indicatorsOf(ticker, checked: checked)),
  );

  @override
  Stream<Result<CvmFinancialsEntity?>> watchCvmFinancials(String ticker) =>
      Stream.fromFuture(
        _reply(answer, answer == RaioXAnswer.empty ? null : _results(ticker)),
      );

  @override
  Future<Result<Reading<CvmFinancialsEntity>>> getFinancials(
    String ticker, {
    StatementPeriod period = StatementPeriod.annual,
    MarketRead? read,
  }) => _reply(
    answer,
    answer == RaioXAnswer.empty
        ? const ReadingMissing(ReadingGap.notAvailable)
        : ReadingReady(_results(ticker)),
  );

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Dia fixo: a imagem de referência muda se os dados seguirem o relógio.
final _today = DateTime.utc(2027);
const _stock = 'CNTA3', _foreign = 'CNTO', _cdb = 'CDB-FICTICIO';
const _realEstate = 'CNTF11';

bool _isUsd(String ticker) => ticker == _foreign;
String _day(DateTime at) => at.toIso8601String().substring(0, 10);
DateTime _back(int months, [int day = 12]) =>
    DateTime.utc(_today.year, _today.month - months, day);

double _quote(String ticker, DateTime at) {
  final days = _today.difference(at).inDays;
  return (_isUsd(ticker) ? 118 : 34) *
      (1 - days / 3000 + math.sin(days / 70) * .12);
}

CandleBarEntity _bar(String ticker, DateTime at) {
  final close = _quote(ticker, at);
  final open = _quote(ticker, at.subtract(const Duration(days: 1)));
  return CandleBarEntity(
    time: at.millisecondsSinceEpoch ~/ 1000,
    open: open,
    high: math.max(open, close) * 1.01,
    low: math.min(open, close) * .99,
    close: close,
    volume: 1000,
  );
}

/// Plano fictício com 10 mil cotas de R\$ 1,2345 em novembro de 2026.
PortfolioAssetEntity catalogPlanAsset({
  bool outdated = false,
  bool missing = false,
  bool inReais = false,
}) => PortfolioAssetEntity(
  id: 'PLANO-A',
  ownerId: 'catalog',
  ticker: 'PLANO-A',
  name: 'Plano fictício, Perfil A',
  assetClass: AssetClass.previdenciaOutros,
  sector: '',
  currency: CurrencyCode.brl,
  quantity: inReais ? 1 : 10000,
  avgPrice: inReais ? 11000 : 1.1,
  currentPrice: missing
      ? 0
      : inReais
      ? 12345
      : 1.2345,
  fxRate: 1,
  balanceBrl: missing ? 0 : 12345,
  investedBrl: 11000,
  weightPct: missing ? 0 : 9.4,
  variationPct: missing ? null : 12.23,
  pricing: {
    'method': inReais ? 'cost' : 'plan_quote',
    'version': 1,
    'valueBrl': missing ? null : 12345.0,
    'costBrl': 11000.0,
    if (missing) 'reason': 'missing_quote' else 'asOf': '2026-11-30',
    if (outdated) 'estimatedAfter': '2026-11-30',
  },
  displayProfile: AssetDisplayProfileEntity.fallbackForAssetClass(
    AssetClass.previdenciaOutros,
  ),
  createdAt: _today,
  updatedAt: _today,
);

PortfolioAssetEntity _assetOf(RaioXPreviewKind kind) {
  switch (kind) {
    case RaioXPreviewKind.plan:
      return catalogPlanAsset();
    case RaioXPreviewKind.planOutdated:
      return catalogPlanAsset(outdated: true);
    case RaioXPreviewKind.planMissing:
      return catalogPlanAsset(missing: true);
    case RaioXPreviewKind.planInReais:
      return catalogPlanAsset(inReais: true);
    default:
  }
  final bond = kind == RaioXPreviewKind.bond;
  final abroad = kind == RaioXPreviewKind.abroad;
  final unpriced = kind == RaioXPreviewKind.unpriced;
  final outside = kind == RaioXPreviewKind.unlisted;
  final fund = kind == RaioXPreviewKind.fund;
  final ticker = bond
      ? _cdb
      : fund
      ? _realEstate
      : abroad
      ? _foreign
      : _stock;
  final cls = bond
      ? AssetClass.rendaFixa
      : fund
      ? AssetClass.fiis
      : abroad
      ? AssetClass.stocksEua
      : AssetClass.acoesBr;
  final units = outside
      ? 0.0
      : bond
      ? 1.0
      : 650.0;
  final price = bond ? 21840.0 : _quote(ticker, _today);
  final average = bond ? 20000.0 : price * .86;
  final fx = abroad ? 5.4 : 1.0;
  final balance = price * units * fx, cost = average * units * fx;
  final display = AssetDisplayProfileEntity.fallbackForAssetClass(cls);
  return PortfolioAssetEntity(
    id: ticker,
    ownerId: 'catalog',
    ticker: ticker,
    name: bond
        ? 'CDB fictício 2028'
        : fund
        ? 'Fundo Fictício'
        : 'Companhia Fictícia',
    assetClass: cls,
    sector: bond
        ? ''
        : fund
        ? 'Logística'
        : 'Indústria',
    currency: abroad ? CurrencyCode.usd : CurrencyCode.brl,
    quantity: units,
    avgPrice: average,
    currentPrice: unpriced ? 0 : price,
    fxRate: fx,
    balanceBrl: balance,
    investedBrl: cost,
    weightPct: outside ? 0 : 12.8,
    dailyChangePct: unpriced || bond ? null : .84,
    variationPct: outside ? null : (balance / cost - 1) * 100,
    totalDividendsBrl: outside || bond ? null : 1210,
    dy12m: unpriced || bond ? null : 6.84,
    yoc12m: outside || bond ? null : 7.95,
    pricing: abroad
        ? {
            'method': 'market',
            'valueBrl': balance,
            'costBrl': cost,
            'asOf': _day(_today),
          }
        : null,
    yieldCurve: bond
        ? const YieldCurveConfig(
            curveType: YieldCurveType.pctCdi,
            rateValue: 110,
            cdiReferencePct: 12.15,
            ipcaReferencePct: 4.5,
          )
        : null,
    estimatedIrRatePct: bond ? 17.5 : null,
    netBalanceBrl: bond ? 21518 : null,
    netProfitBrl: bond ? 1518 : null,
    netProfitPct: bond ? 7.59 : null,
    displayProfile: outside
        ? AssetDisplayProfileEntity.fromJson({
            ...display.toJson(),
            'hasLiveChart': false,
          }, fallbackClass: cls)
        : display,
    createdAt: _today,
    updatedAt: _today,
  );
}

PortfolioTransactionEntity _tx(
  String ticker,
  DateTime at,
  TransactionType type,
  double units,
  double price,
) => PortfolioTransactionEntity(
  id: '$ticker $at $type',
  ownerId: 'catalog',
  date: _day(at),
  group: type.defaultGroup,
  type: type,
  ticker: ticker,
  assetClass: AssetClass.acoesBr,
  quantity: units,
  unitPrice: price,
  totalBrl: price * units,
  feesBrl: 0,
  status: 'Confirmado',
  notes: type == TransactionType.compra ? 'Compra mensal' : '',
  createdAt: at,
  updatedAt: at,
);

PortfolioState _stateOf(PortfolioAssetEntity asset, {bool estimated = false}) {
  final ticker = asset.ticker;
  final listed = asset.effectiveDisplayProfile.hasDividends;
  final owned = listed && asset.quantity > 0;
  final buys = [
    if (owned)
      for (final months in const [17, 14, 11, 7, 3])
        _tx(
          ticker,
          _back(months),
          TransactionType.compra,
          130,
          _quote(ticker, _back(months)),
        ),
  ];
  final income = [
    if (owned)
      for (final months in const [12, 9, 6, 2])
        _tx(ticker, _back(months, 20), TransactionType.dividendo, 400, .32),
  ];
  final estimates = <EstimatedMonth>[];
  ReturnPoint month(int back) {
    final start = _back(back, 1);
    final end = DateTime.utc(start.year, start.month + 1, 0);
    final at = end.isAfter(_today) ? _today : end;
    final held = buys.where((tx) => !tx.parsedDate!.isAfter(at));
    final from = _quote(ticker, start), to = _quote(ticker, at);
    final pct = (to / from - 1) * 100, known = !estimated || back % 3 != 0;
    if (!known) {
      estimates.add(
        EstimatedMonth(
          month: _day(start).substring(0, 7),
          returnPct: pct,
          reason: 'income_coverage',
          estimates: const ['known_payments_only'],
        ),
      );
    }
    return ReturnPoint(
      returnPct: known ? pct : null,
      gap: known ? null : 'income_coverage',
      input: ReturnInput(
        month: _day(start).substring(0, 7),
        balance: held.fold(0.0, (sum, tx) => sum + tx.quantity!) * to,
        capital: held.fold<double>(0, (sum, tx) => sum + tx.totalBrl),
        cdiPct: 1.02,
      ),
    );
  }

  final points = [for (var back = 17; back >= 0; back--) month(back)];
  RiskMetric risk(double value) => estimated
      ? RiskMetric(
          value: value,
          n: 16,
          estimate: 'estimated_months',
          estimatedN: 5,
        )
      : RiskMetric(value: value, n: 16);

  return PortfolioState(
    ownerId: 'catalog',
    isAuthenticated: true,
    status: PortfolioLoadStatus.ready,
    snapshot: PortfolioSnapshot(
      assets: [asset],
      transactions: [...income, ...buys]
        ..sort((a, b) => b.date.compareTo(a.date)),
      returnReport: !owned
          ? null
          : ReturnReport(
              through: _day(_today),
              instruments: [
                ReturnSeries(scope: 'instrument', key: ticker, points: points),
              ],
              instrumentReturns: [
                if (estimated)
                  InstrumentReturn(key: ticker, estimatedMonths: estimates),
              ],
              management: const ManagementReport.empty(),
              legacy: false,
              risk: RiskReport(
                rows: [
                  RiskRow(
                    scope: 'instrument',
                    key: ticker,
                    volatility: risk(22.4),
                    beta: risk(.82),
                    sharpe: risk(.6),
                  ),
                ],
              ),
            ),
    ),
  );
}

/// Dois proventos por ano, em cinco anos. Sem [full], a fonte respondeu e não
/// tem nada.
DynamicAssetProfileEntity _profile(String ticker, {required bool full}) {
  final price = _quote(ticker, _today);
  final fund = ticker == _realEstate, pvp = fund ? .94 : 1.31;
  final years = [for (var i = 4; i >= 0; i--) _today.year - i];
  double paid(int year) => .8 + .1 * (year - years.first);
  final events = [
    if (full)
      for (final year in years)
        for (final month in const [1, 7])
          if (!DateTime.utc(year, month, 5).isAfter(_today))
            CorporateEventEntity(
              id: '$ticker $year $month',
              ticker: ticker,
              kind: CorporateEventKind.dividend,
              exDate: _day(DateTime.utc(year, month, 5)),
              paymentDate: _day(DateTime.utc(year, month, 25)),
              amountPerShare: paid(year),
              currency: _isUsd(ticker) ? 'USD' : 'BRL',
              label: 'Provento',
              source: 'b3',
            ),
  ];
  return DynamicAssetProfileEntity(
    ticker: ticker,
    name: 'Companhia Fictícia',
    assetClass: '',
    sector: '',
    exchange: '',
    currency: _isUsd(ticker) ? 'USD' : 'BRL',
    price: full ? price : 0,
    priceAvailable: full,
    sparkline: [
      if (full)
        for (var i = 30; i >= 0; i--)
          _quote(ticker, _today.subtract(Duration(days: i))),
    ],
    annualDps5y: [
      if (full)
        for (final year in years)
          events
              .where((event) => event.exDate.startsWith('$year'))
              .fold(0.0, (sum, event) => sum + event.amountPerShare!),
    ],
    fundamentals: full
        ? AssetFundamentalsEntity(
            pl: fund ? null : 8.4,
            pvp: pvp,
            lpa: fund ? null : price / 8.4,
            vpa: price / pvp,
            roePct: fund ? null : 15.6,
            valorMercadoBi: fund ? null : 84.6,
            sessionVolumeUnits: 1845030,
          )
        : const AssetFundamentalsEntity(),
    events: events,
    source: 'fictícia',
    brapiEnhanced: false,
    // De dias antes: "Hoje" e "ontem" mudariam o texto conforme o relógio.
    fetchedAt: _today.subtract(const Duration(days: 2)),
    fiftyTwoWeekLow: full ? price * .78 : null,
    fiftyTwoWeekHigh: full ? price * 1.12 : null,
    dy12m: full ? 6.84 : null,
  );
}

TickerFundamentals _indicatorsOf(String ticker, {required bool checked}) {
  final fund = ticker == _realEstate;
  return TickerFundamentals(
    ticker: ticker,
    assetClass: fund ? 'FIIs' : 'Ações BR',
    source: 'fictícia',
    collectedAt: _today,
    stale: false,
    values: fund
        ? const {
            FundamentalKey.pvp: .94,
            FundamentalKey.dividendYieldPct: 9.2,
            FundamentalKey.vacancyPct: 4.6,
          }
        : {
            FundamentalKey.pl: 8.4,
            FundamentalKey.pvp: 1.31,
            FundamentalKey.dividendYieldPct: 6.84,
            FundamentalKey.roePct: 15.6,
            FundamentalKey.roicPct: 13.1,
            if (!checked) FundamentalKey.evEbitda: 5.6,
          },
    origins: checked
        ? const {
            FundamentalKey.pl: IndicatorOrigin(
              source: 'fictícia',
              agreement: IndicatorAgreement.divergent,
            ),
            FundamentalKey.roicPct: IndicatorOrigin(
              source: 'fictícia',
              agreement: IndicatorAgreement.divergent,
            ),
            FundamentalKey.evEbitda: IndicatorOrigin(
              source: IndicatorOrigin.withheld,
              agreement: IndicatorAgreement.unknown,
            ),
          }
        : const {},
    financialVacancy: fund
        ? FinancialVacancy(
            valuePct: 1.8,
            referenceMonth: _back(1, 1),
            validUntil: _today.add(const Duration(days: 60)),
            source: 'manager_report',
            document: 'https://example.com/relatorio.pdf',
          )
        : null,
    yieldOrigin: fund
        ? YieldOrigin(
            source: 'brapi',
            referenceDate: _today.subtract(const Duration(days: 1)),
            collectedAt: _today,
          )
        : null,
  );
}

CvmFinancialsEntity _results(String ticker) {
  final years = [for (var i = 10; i >= 1; i--) _today.year - i];
  return CvmFinancialsEntity(
    ticker: ticker,
    companyName: 'Companhia Fictícia S.A.',
    source: 'fictícia',
    updatedAt: _today.toIso8601String(),
    ratios: CvmRatiosEntity(
      fiscalYear: years.last,
      roePct: 19.4,
      roicPct: 14.2,
      netMarginPct: 11.8,
      netDebtToEbitda: .8,
      currentLiquidity: 1.6,
    ),
    incomes: [
      for (final (i, year) in years.indexed)
        CvmIncomeRowEntity(
          year: year,
          period: 'Anual',
          revenueBn: 40.0 + i * 4,
          ebitdaBn: 9.0 + i * 1.3,
          netIncomeBn: i == 2 ? -1.1 : 3 + i * .6,
        ),
    ],
    balances: [
      for (final (i, year) in years.indexed)
        CvmBalanceRowEntity(
          year: year,
          totalAssetsBn: 90.0 + i * 5,
          cashAndEquivalentsBn: 6,
          grossDebtBn: 18.0 - i,
          netDebtBn: 12.0 - i,
          equityBn: 28.0 + i * 2,
        ),
    ],
    cashFlows: [
      for (final (i, year) in years.indexed)
        CvmCashFlowRowEntity(
          year: year,
          operatingCfBn: 5.0 + i,
          investingCfBn: -2,
          financingCfBn: -1,
          freeCashFlowBn: 3.0 + i,
        ),
    ],
    documents: [
      for (var i = 0; i < 3; i++)
        CvmDocumentItemEntity(
          id: '$i',
          date: _day(_back(i + 1)),
          category: 'Fato Relevante',
          title: 'Documento fictício ${i + 1}',
        ),
    ],
  );
}
