import 'dart:async';

import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/app/risk_cerrado.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/wealth_daily.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/portfolio_valuation_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/repositories/cerrado_notes_repository.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/services/risk_cerrado_service.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/bloc/risk_cerrado_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Risco e metas. As quatro abas trocam na própria tela.
const riscoScreens = <ScreenStory>[
  ScreenStory('Risco e metas', [
    ScreenState('Pronto', _ready),
    ScreenState('Queda sem série do patrimônio', _noSeries),
    ScreenState('Nenhuma queda', _noFall),
    ScreenState('Metas', _targets),
    ScreenState('Carregando', _loading),
    ScreenState('Carteira vazia', _empty),
    ScreenState('Carteira encerrada', _closed),
    ScreenState('Falha', _failure),
    ScreenState('Dado antigo', _stale),
    ScreenState('Notas sem confirmação', _notesFailure),
    ScreenState('Notas deste aparelho', _notesLegacy),
    ScreenState('Notas em edição', _notesEditing),
    ScreenState('Sem conexão', _offline),
    ScreenState('Dado antigo sem conexão', _staleOffline),
    ScreenState('Falha sem conexão', _failureOffline),
    ScreenState('Valores ocultos', _ready, masked: true),
  ]),
];

Widget _ready(BuildContext _) => const CatalogRiskPage();
Widget _noSeries(BuildContext _) =>
    const CatalogRiskPage(fall: CatalogFall.datesOnly);
Widget _noFall(BuildContext _) => const CatalogRiskPage(fall: CatalogFall.none);
Widget _targets(BuildContext _) => const CatalogRiskPage(openTargets: true);
Widget _loading(BuildContext _) =>
    const CatalogRiskPage(at: CatalogRiskState.loading);
Widget _empty(BuildContext _) =>
    const CatalogRiskPage(at: CatalogRiskState.empty);
Widget _closed(BuildContext _) =>
    const CatalogRiskPage(at: CatalogRiskState.closed);
Widget _failure(BuildContext _) =>
    const CatalogRiskPage(at: CatalogRiskState.failure);
Widget _stale(BuildContext _) =>
    const CatalogRiskPage(at: CatalogRiskState.stale);
Widget _notesFailure(BuildContext _) =>
    const CatalogRiskPage(notes: CatalogNotes.unavailable);
Widget _notesLegacy(BuildContext _) =>
    const CatalogRiskPage(notes: CatalogNotes.legacy);
Widget _notesEditing(BuildContext _) => const CatalogRiskPage(editing: true);
Widget _offline(BuildContext _) => const ConnectionScope(
  signal: FixedConnection(offline: true),
  child: CatalogRiskPage(),
);
Widget _staleOffline(BuildContext _) => const ConnectionScope(
  signal: FixedConnection(offline: true),
  child: CatalogRiskPage(at: CatalogRiskState.stale),
);
Widget _failureOffline(BuildContext _) => const ConnectionScope(
  signal: FixedConnection(offline: true),
  child: CatalogRiskPage(at: CatalogRiskState.failure),
);

enum CatalogRiskState { ready, loading, empty, closed, failure, stale }

enum CatalogNotes { confirmed, unavailable, legacy, loading }

/// A maior queda: com a linha do patrimônio, só com as datas ou nenhuma.
enum CatalogFall { line, datesOnly, none }

/// A página real, com uma carteira fictícia que não sai do catálogo.
class CatalogRiskPage extends StatefulWidget {
  const CatalogRiskPage({
    super.key,
    this.at = CatalogRiskState.ready,
    this.notes = CatalogNotes.confirmed,
    this.openTargets = false,
    this.editing = false,
    this.fall = CatalogFall.line,
  });

  final CatalogRiskState at;
  final CatalogNotes notes;
  final CatalogFall fall;
  final bool openTargets;

  /// Uma nota já mudou: as ações ficam no rodapé da aba "Notas por ativo".
  final bool editing;

  @override
  State<CatalogRiskPage> createState() => _CatalogRiskPageState();
}

class _CatalogRiskPageState extends State<CatalogRiskPage> {
  late final _portfolio = _CatalogPortfolio(_stateOf(widget.at, widget.fall));

  @override
  void initState() {
    super.initState();
    // A página pede o bloc ao `getIt`. No catálogo, só este existe.
    if (getIt.isRegistered<RiskCerradoBloc>()) {
      unawaited(Future.value(getIt.unregister<RiskCerradoBloc>()));
    }
    getIt.registerFactory<RiskCerradoBloc>(() {
      final bloc = RiskCerradoBloc(
        const RiskCerradoService(),
        _CatalogNotes(widget.notes),
      );
      if (widget.editing) {
        // A nota só vale depois que a página entrega a carteira ao bloc.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!bloc.isClosed) bloc.add(const CerradoNoteEdited('ITSA4', 7));
        });
      }
      return bloc;
    });
  }

  @override
  void dispose() {
    _portfolio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppPortfolioScope.value(
    value: _portfolio,
    child: Material(
      color: context.cnt.canvas,
      child: AppRiskCerradoPage(openTargets: widget.openTargets),
    ),
  );
}

/// Só guarda o estado: nenhum evento lê ou grava.
class _CatalogPortfolio extends Bloc<PortfolioEvent, PortfolioState>
    implements PortfolioBloc {
  _CatalogPortfolio(super.initial) {
    on<PortfolioEvent>((_, _) {});
  }

  @override
  Object? noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CatalogNotes implements CerradoNotesRepository {
  const _CatalogNotes(this.at);
  final CatalogNotes at;

  @override
  LocalCerradoNotes readLocalNotes({required String ownerId}) => (
    notes: at == CatalogNotes.legacy ? _notes : const {},
    legacy: at == CatalogNotes.legacy,
  );

  @override
  Future<Result<Map<String, int>>> readConfirmed(String owner) => switch (at) {
    CatalogNotes.confirmed => Future.value(const Success(_notes)),
    CatalogNotes.legacy => Future.value(const Success({})),
    CatalogNotes.unavailable => Future.value(const Err(NetworkFailure())),
    CatalogNotes.loading => Completer<Result<Map<String, int>>>().future,
  };

  @override
  Future<Result<Map<String, int>>> saveNotes({
    required String ownerId,
    required bool isAuthenticated,
    required Map<String, int> baseline,
    required Map<String, int> changes,
  }) async => Success({...baseline, ...changes});
}

/// O saldo de cada fim de mês, com a queda de fevereiro a abril.
const _closings = [
  ('2025-10', 351200.0),
  ('2025-11', 362800.0),
  ('2025-12', 374500.0),
  ('2026-01', 389100.0),
  ('2026-02', 396400.0),
  ('2026-03', 377900.0),
  ('2026-04', 361300.0),
  ('2026-05', 372600.0),
  ('2026-06', 381900.0),
  ('2026-07', 390700.0),
  ('2026-08', 398200.0),
  ('2026-09', 407500.0),
  ('2026-10', 415900.0),
  ('2026-11', 422300.0),
];

const _notes = {'ITSA4': 9, 'XPML11': 7, 'AAPL34': 4, 'BTC': 2};

PortfolioState _stateOf(CatalogRiskState at, CatalogFall fall) {
  final read = DateTime(2026, 12, 23, 14, 7);
  if (at == CatalogRiskState.loading) {
    return const PortfolioState(
      ownerId: 'catalogo',
      isAuthenticated: true,
      status: PortfolioLoadStatus.loading,
      readInProgress: true,
    );
  }
  if (at == CatalogRiskState.failure) {
    return const PortfolioState(
      ownerId: 'catalogo',
      isAuthenticated: true,
      status: PortfolioLoadStatus.failure,
      readFailed: true,
    );
  }
  final snapshot = switch (at) {
    CatalogRiskState.empty => const PortfolioSnapshot(),
    CatalogRiskState.closed => const PortfolioSnapshot(
      consolidatedHistory: [
        MonthlyWealthPointEntity(
          month: '2025-12',
          label: 'dez/2025',
          investedBrl: 0,
          wealthBrl: 0,
        ),
      ],
    ),
    _ => switch (fall) {
      CatalogFall.line => _snapshotWith(history: _history, fall: _fall),
      CatalogFall.datesOnly => _snapshotWith(fall: _fall),
      CatalogFall.none => _snapshotWith(
        history: _history,
        fall: MaxDrawdown(
          pct: 0,
          peakDate: DateTime(2026, 11, 30),
          troughDate: DateTime(2026, 11, 30),
        ),
      ),
    },
  };
  return PortfolioState(
    ownerId: 'catalogo',
    isAuthenticated: true,
    status: PortfolioLoadStatus.ready,
    readFailed: at == CatalogRiskState.stale,
    snapshot: snapshot,
    summary: const PortfolioValuationService().computeSummary(snapshot),
    lastQuotesUpdatedAt: read,
    lastReadAt: DateTime(2026, 12, 23, 13, 40),
  );
}

/// Uma posição por classe, para a correlação ter as nove classes.
const _positions = [
  ('ITSA4', 'Itaúsa PN', AssetClass.acoesBr, 145775.0),
  ('XPML11', 'XP Malls FII', AssetClass.fiis, 90040.0),
  ('VOO', 'Vanguard S&P 500 ETF', AssetClass.stocksEua, 51450.0),
  ('AAPL34', 'Apple BDR', AssetClass.bdrs, 21440.0),
  ('BOVA11', 'iShares Ibovespa', AssetClass.etfs, 30010.0),
  ('BTC', 'Bitcoin', AssetClass.cripto, 17150.0),
  ('TESOURO SELIC 2029', 'Tesouro Selic 2029', AssetClass.tesouro, 34300.0),
  ('CDB BANCO 2028', 'CDB 112% do CDI', AssetClass.rendaFixa, 25725.0),
  ('PREV MULTI', '', AssetClass.previdenciaOutros, 12860.42),
];

/// Só classe em carteira tem amostra e par de correlação.
final _held = [
  for (final cls in AssetClass.values)
    if (_positions.any((position) => position.$3 == cls)) cls,
];

RiskMetric _metric(double value) => RiskMetric(n: 36, value: value);

final _history = [
  for (final (month, wealth) in _closings)
    MonthlyWealthPointEntity(
      month: month,
      label: month,
      investedBrl: wealth * .85,
      wealthBrl: wealth,
    ),
];

final _fall = MaxDrawdown(
  pct: 9.1,
  peakDate: DateTime(2026, 2, 3),
  troughDate: DateTime(2026, 4, 7),
);

PortfolioSnapshot _snapshotWith({
  required MaxDrawdown fall,
  List<MonthlyWealthPointEntity> history = const [],
}) => PortfolioSnapshot(
  assets: [
    for (final (ticker, name, kind, balance) in _positions)
      PortfolioAssetEntity(
        id: ticker,
        ownerId: 'catalogo',
        ticker: ticker,
        name: name,
        assetClass: kind,
        sector: '',
        currency: CurrencyCode.brl,
        quantity: 1,
        avgPrice: balance * .85,
        currentPrice: balance,
        fxRate: 1,
        balanceBrl: balance,
        investedBrl: balance * .85,
        createdAt: DateTime(2025),
        updatedAt: DateTime(2026, 12, 23),
      ),
  ],
  consolidatedHistory: history,
  maxDrawdown: fall,
  returnReport: ReturnReport(
    management: const ManagementReport.empty(),
    legacy: false,
    risk: RiskReport(
      from: '2024-01',
      through: '2026-12',
      benchmarkSource: 'IBOV',
      omittedInstruments: 2,
      portfolio: RiskRow(
        sharpe: _metric(.78),
        beta: _metric(.92),
        volatility: _metric(14.2),
      ),
      rows: [
        for (final (i, cls) in _held.indexed)
          RiskRow(
            scope: 'class',
            key: cls.label,
            volatility: _metric(4 + i * 3.1),
            sharpe: _metric(1.2 - i * .2),
            beta: _metric(.2 + i * .12),
          ),
        for (final (i, position) in _positions.indexed)
          RiskRow(
            scope: 'instrument',
            key: position.$1,
            volatility: _metric(6 + i * 2.7),
            sharpe: _metric(.9 - i * .15),
            // Nem toda série tem os doze meses.
            beta: i.isEven ? _metric(.3 + i * .1) : const RiskMetric(n: 7),
          ),
      ],
      pairs: [
        for (final (i, a) in _held.indexed)
          for (final (j, b) in _held.indexed)
            if (j > i)
              RiskPair(
                scope: 'class',
                left: a.label,
                right: b.label,
                correlation: _metric(((i * 7 + j * 5) % 17 - 6) / 11),
              ),
      ],
      rates: const [
        RateExposure(
          key: 'TESOURO SELIC 2029',
          indexer: 'selic',
          maturity: '2029-03-01',
          balance: 34300,
          duration: .4,
          impact200Bp: -274.4,
          source: 'Tesouro Nacional',
        ),
        RateExposure(
          key: 'CDB BANCO 2028',
          indexer: 'pct_cdi',
          maturity: '2028-06-15',
          balance: 25725,
        ),
      ],
    ),
  ),
);
