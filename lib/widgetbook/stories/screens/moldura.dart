import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/app/router/missing_page.dart';
import 'package:comprei_no_topo_app/core/contracts/connection_signal.dart';
import 'package:comprei_no_topo_app/core/copy/plan_statement_copy.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/api_health_cubit.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/features/admin/presentation/pages/admin_panel_page.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/domain/entities/ai_import_entities.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/file_export_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_revert_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_statement_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_asset_analysis_card.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/plan_statement_sheet.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/smart_import_export_sheet.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/plan_statement.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/repositories/plan_statement_repository.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Moldura, Arquivos, IA e Administração.
const molduraScreens = <ScreenStory>[
  ScreenStory('Administração', [
    ScreenState('Pronto', _adminOnline),
    ScreenState('Carregando', _adminChecking),
    ScreenState('Vazio, acesso restrito', _adminRestricted),
    ScreenState('Falha', _adminOffline),
    ScreenState('Sem conexão', _adminNoNetwork),
    ScreenState('Valores ocultos', _adminOnline, masked: true),
  ]),
  ScreenStory('Arquivos da carteira', [
    ScreenState('Escolher', _filesIdle),
    ScreenState('Carregando', _filesReading),
    ScreenState('Revisar', _filesReview),
    ScreenState('Gravando', _filesWriting),
    ScreenState('Concluído', _filesDone),
    ScreenState('Vazio', _filesEmpty),
    ScreenState('Falha', _filesFailed),
    ScreenState('Falha da IA', _filesAiFailed),
    ScreenState('Valores ocultos', _filesReview, masked: true),
  ]),
  ScreenStory('Extrato da previdência', [
    ScreenState('Escolher', _planIdle),
    ScreenState('Carregando', _planLoading),
    ScreenState('Prévia', _planReview),
    ScreenState('Com avisos', _planBlocked),
    ScreenState('Migração', _planMigration),
    ScreenState('Sem confirmação', _planUncertain),
    ScreenState('Gravando', _planWriting),
    ScreenState('Migrado, com reversão', _planDone),
    ScreenState('Carteira mudou', _planOutdated),
    ScreenState('Falha', _planFailed),
    ScreenState('Valores ocultos', _planMigration, masked: true),
  ]),
  ScreenStory('Análise e resumo por IA', [
    ScreenState('Pronto', _aiReady),
    ScreenState('Antes de pedir', _aiIdle),
    ScreenState('Carregando', _aiLoading),
    ScreenState('Falha', _aiFailed),
    ScreenState('Dado antigo', _aiStale),
    ScreenState('Sem conexão', _aiNoNetwork),
    ScreenState('Valores ocultos', _aiReady, masked: true),
  ]),
  ScreenStory('Barra de comandos', [
    ScreenState('Pronto', _commandBar),
    ScreenState('Valores ocultos', _commandBar, masked: true),
  ]),
  ScreenStory('Página não encontrada', [ScreenState('Pronto', _missing)]),
];

Widget _adminOnline(BuildContext _) =>
    const CatalogAdmin(health: HealthLoadStatus.online);
Widget _adminChecking(BuildContext _) =>
    const CatalogAdmin(access: AdminAccess.checking);
Widget _adminRestricted(BuildContext _) =>
    const CatalogAdmin(access: AdminAccess.restricted);
Widget _adminOffline(BuildContext _) =>
    const CatalogAdmin(health: HealthLoadStatus.offline);
Widget _adminNoNetwork(BuildContext _) => const ConnectionScope(
  signal: FixedConnection(offline: true),
  child: CatalogAdmin(health: HealthLoadStatus.offline),
);

Widget _filesIdle(BuildContext _) => const CatalogFiles(SmartImportIdle());
Widget _filesReading(BuildContext _) =>
    const CatalogFiles(SmartImportReadingFile('extrato.csv'));
Widget _filesReview(BuildContext _) => const CatalogFiles(catalogImportReview);
Widget _filesWriting(BuildContext _) => const CatalogFiles(
  SmartImportApplyingBatch(820, currentChunk: 2, totalChunks: 3),
);
Widget _filesDone(BuildContext _) =>
    const CatalogFiles(SmartImportCompleted(importedCount: 2, ignoredCount: 1));
Widget _filesEmpty(BuildContext _) => const CatalogFiles(
  SmartImportReviewingProposal(
    fileName: 'extrato.csv',
    sourceLabel: 'CSV',
    usedAi: false,
    usedFallback: false,
    rows: [],
  ),
);
Widget _filesFailed(BuildContext _) =>
    const CatalogFiles(SmartImportError.fromFailure(NetworkFailure()));
Widget _filesAiFailed(BuildContext _) => const CatalogFiles(
  SmartImportAiFailed(
    fileName: 'extrato.csv',
    fileType: 'csv',
    sheets: [],
    failure: AiQuotaOrTimeoutFailure(),
  ),
);

Widget _planIdle(BuildContext _) => const CatalogPlan(PlanIdle());
Widget _planLoading(BuildContext _) => const CatalogPlan(
  PlanPreviewing('historico-ficticio.pdf', PlanStatementMode.append),
);
Widget _planReview(BuildContext _) => CatalogPlan(catalogPlanReview());
Widget _planBlocked(BuildContext _) =>
    CatalogPlan(catalogPlanReview(blocked: true));
Widget _planMigration(BuildContext _) =>
    CatalogPlan(catalogPlanReview(migrating: true));
Widget _planUncertain(BuildContext _) => CatalogPlan(
  catalogPlanReview(migrating: true).withFailure(
    const NetworkFailure(
      message: PlanStatementCopy.uncertain,
      code: PlanFailure.uncertain,
    ),
  ),
);
Widget _planWriting(BuildContext _) =>
    CatalogPlan(PlanImporting(catalogPlanReview(migrating: true)));
Widget _planDone(BuildContext _) => const CatalogPlan(
  PlanImported(
    PlanImportReceipt(imported: 24, quotes: 24, removed: 24),
    PlanStatementMode.migrate,
  ),
  revert: PlanRevertAvailable([PlanMigration(id: 'demo', ticker: 'PLANO-A')]),
);
Widget _planOutdated(BuildContext _) => const CatalogPlan(
  PlanOutdated(ConflictFailure(message: PlanStatementCopy.outdated)),
);
Widget _planFailed(BuildContext _) =>
    const CatalogPlan(PlanFailed(NetworkFailure(), canRetry: true));

Widget _aiReady(BuildContext _) => CatalogAi(catalogAiState());
Widget _aiIdle(BuildContext _) => const CatalogAi(AiAnalystState());
Widget _aiLoading(BuildContext _) => const CatalogAi(
  AiAnalystState(
    assetStatus: AiLoadStatus.loading,
    briefingStatus: AiLoadStatus.loading,
  ),
);
Widget _aiFailed(BuildContext _) => const CatalogAi(
  AiAnalystState(
    assetStatus: AiLoadStatus.failure,
    assetError: AiQuotaOrTimeoutFailure(),
    briefingStatus: AiLoadStatus.failure,
    briefingError: AiQuotaOrTimeoutFailure(),
  ),
);
Widget _aiStale(BuildContext _) => CatalogAi(catalogAiState(failed: true));
Widget _aiNoNetwork(BuildContext _) => ConnectionScope(
  signal: const FixedConnection(offline: true),
  child: CatalogAi(catalogAiState(failed: true)),
);

Widget _commandBar(BuildContext _) =>
    const _CatalogPortfolio(child: CntCommandBar());
Widget _missing(BuildContext _) => const MissingPage();

/// A página de administração com uma resposta fixa da API.
class CatalogAdmin extends StatelessWidget {
  const CatalogAdmin({
    super.key,
    this.access = AdminAccess.allowed,
    this.health = HealthLoadStatus.initial,
  });

  final AdminAccess access;
  final HealthLoadStatus health;

  @override
  Widget build(BuildContext context) => BlocProvider<ApiHealthCubit>(
    key: ValueKey((access, health)),
    create: (_) => _Health(health),
    child: AdminPanelPage(access: access),
  );
}

/// O diálogo de Arquivos parado em [state], no tamanho do app.
class CatalogFiles extends StatelessWidget {
  const CatalogFiles(this.state, {super.key});

  final SmartImportState state;

  @override
  Widget build(BuildContext context) => _CatalogPortfolio(
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints.loose(SmartImportExportSheet.dialogSize),
        child: CntGround(
          CntGroundTone.surface,
          child: SmartImportExportSheet(
            key: ValueKey(state),
            importFactory: () => _Import(state),
            exportFactory: _Export.new,
          ),
        ),
      ),
    ),
  );
}

/// O extrato da previdência parado em [state], no tamanho do app.
class CatalogPlan extends StatelessWidget {
  const CatalogPlan(
    this.state, {
    super.key,
    this.revert = const PlanRevertUnavailable(),
  });

  final PlanStatementState state;
  final PlanRevertState revert;

  @override
  Widget build(BuildContext context) => _CatalogPortfolio(
    snapshot: const PortfolioSnapshot(revision: 7),
    child: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints.loose(SmartImportExportSheet.dialogSize),
        child: CntGround(
          CntGroundTone.surface,
          child: PlanStatementSheet(
            key: ValueKey((state, revert)),
            statementFactory: () => _Plan(state),
            revertFactory: () => _Revert(revert),
            exportFactory: _Export.new,
          ),
        ),
      ),
    ),
  );
}

/// Dois anos de um plano fictício: aporte mensal de R\$ 500 e cota crescente.
PlanReviewing catalogPlanReview({
  bool migrating = false,
  bool blocked = false,
}) {
  final months = <PlanStatementMonth>[];
  final rows = <PlanStatementRow>[];
  var units = 0.0;
  for (var i = 0; i < 24; i++) {
    final month =
        '${2025 + i ~/ 12}-${(i % 12 + 1).toString().padLeft(2, '0')}';
    final quote = 1 + i * .01;
    units += 500 / quote;
    months.add(
      PlanStatementMonth(
        month: month,
        profile: 'Perfil A',
        quote: quote,
        balanceBrl: units * quote,
        units: units,
        reconciled: true,
      ),
    );
    rows.add(
      PlanStatementRow(
        date: '$month-28',
        type: 'Aporte',
        ticker: 'PLANO-A',
        totalBrl: 500,
        quantity: 500 / quote,
        unitPrice: quote,
        status: migrating || i > 21
            ? PlanRowStatus.fresh
            : PlanRowStatus.recorded,
      ),
    );
  }
  return PlanReviewing(
    fileName: 'historico-ficticio.pdf',
    mode: migrating ? PlanStatementMode.migrate : PlanStatementMode.append,
    revision: 7,
    preview: PlanStatementPreview(
      source: planStatementSource,
      writable: !blocked,
      months: months,
      rows: rows,
      quoteCount: 24,
      through: months.last.month,
      ticker: 'PLANO-A',
      units: units,
      balanceBrl: months.last.balanceBrl,
      issues: [
        if (blocked) ...const [
          PlanStatementIssue(code: 'legacy_rows', period: '2025-01'),
          PlanStatementIssue(code: 'quote_conflict', period: '2026-03'),
          PlanStatementIssue(code: 'migration_mismatch', period: '2026'),
        ],
      ],
      swap: migrating
          ? const PlanStatementSwap(
              removedCount: 25,
              pending: [
                PlanStatementRow(
                  date: '2027-01-15',
                  type: 'Aporte',
                  ticker: 'PLANO-A',
                  totalBrl: 500,
                ),
              ],
              removedBrl: 12000,
              contributedBrl: 12000,
            )
          : null,
    ),
  );
}

/// Os dois textos da IA, um abaixo do outro, parados em [state].
class CatalogAi extends StatelessWidget {
  const CatalogAi(this.state, {super.key});

  final AiAnalystState state;

  @override
  Widget build(BuildContext context) => _CatalogPortfolio(
    child: CntPageScaffold(
      fill: true,
      notice: const CntOfflineNotice(),
      body: [
        AiMarketBriefingCard(
          key: ValueKey(('resumo', state)),
          headlines: const [],
          focusIndicators: const [],
          analyst: () => _Analyst(state),
        ),
        AiAssetAnalysisCard(
          key: ValueKey(('análise', state)),
          asset: _asset,
          analyst: () => _Analyst(state),
        ),
      ],
    ),
  );
}

/// As duas respostas prontas. Com [failed], a atualização seguinte falhou.
AiAnalystState catalogAiState({bool failed = false}) {
  final at = DateTime(2026, 12, 28, 9, 30);
  final status = failed ? AiLoadStatus.failure : AiLoadStatus.ready;
  final error = failed ? const NetworkFailure() : null;
  return AiAnalystState(
    assetStatus: status,
    assetError: error,
    assetAnalysis: AiAssetAnalysisEntity(
      summary: 'A empresa fictícia mantém margens estáveis há oito trimestres, com caixa maior que a dívida e receita distribuída entre três regiões, o que reduz a dependência de um só mercado.',
      strengths: const [
        'Receita distribuída entre três regiões e nenhum cliente com mais de um décimo do total vendido no ano.',
      ],
      risks: const ['Custo da matéria-prima acima da média dos últimos anos.'],
      valuationRead: '',
      dividendRead: '',
      verdictLabel: 'Resultados estáveis',
      generatedAt: at,
      model: 'modelo-ficticio',
      usedFallback: false,
      cached: false,
    ),
    briefingStatus: status,
    briefingError: error,
    briefing: AiMarketBriefingEntity(
      headline: 'Juros estáveis e bolsa sem direção única',
      summary: 'O dia fictício começa com juros futuros estáveis, dólar em leve queda e bolsa sem direção única, enquanto o mercado espera a divulgação do índice de preços no fim da manhã.',
      sentiment: 'Neutro',
      macroHighlights: const ['A inflação esperada para o ano não mudou.'],
      portfolioImpact: 'Fundos imobiliários sentem mais as mudanças nos juros longos, e eles são uma parte importante desta carteira fictícia.',
      watchToday: const ['Índice de preços, às 9 h.'],
      generatedAt: at,
      model: 'modelo-ficticio',
      usedFallback: false,
      cached: false,
    ),
  );
}

const catalogImportReview = SmartImportReviewingProposal(
  fileName: 'extrato.csv',
  sourceLabel: 'CSV',
  usedAi: false,
  usedFallback: false,
  rows: [
    ImportPreviewRowEntity(
      rowId: '1',
      sheetName: 'Extrato',
      category: 'Compra',
      ticker: 'WEGE3',
      name: 'WEG',
      date: '2026-03-02',
      type: TransactionType.compra,
      assetClass: AssetClass.acoesBr,
      quantity: 10,
      unitPrice: 38.4,
      totalBrl: 384,
      feesBrl: 0,
      notes: '',
      matchStatus: ImportMatchStatus.novo,
      action: ImportRowAction.importar,
      reason: 'Não existe no extrato.',
    ),
    ImportPreviewRowEntity(
      rowId: '2',
      sheetName: 'Extrato',
      category: 'Compra',
      ticker: 'HGLG11',
      name: 'CSHG Logística',
      date: '2026-03-03',
      type: TransactionType.compra,
      assetClass: AssetClass.fiis,
      quantity: 5,
      unitPrice: 157,
      totalBrl: 785,
      feesBrl: 0,
      notes: '',
      matchStatus: ImportMatchStatus.duplicado,
      action: ImportRowAction.ignorar,
      reason: 'Mesma data, quantidade e valor de uma compra já registrada.',
    ),
    ImportPreviewRowEntity(
      rowId: '3',
      sheetName: 'Extrato',
      category: 'Compra',
      ticker: 'WEGE3',
      name: 'WEG',
      date: '',
      type: TransactionType.compra,
      assetClass: AssetClass.acoesBr,
      quantity: 1,
      unitPrice: 38,
      totalBrl: 38,
      feesBrl: 0,
      notes: '',
      matchStatus: ImportMatchStatus.conflito,
      action: ImportRowAction.revisar,
      reason: 'A data não foi reconhecida.',
    ),
  ],
);

final _asset = PortfolioAssetEntity(
  id: 'WEGE3',
  ownerId: 'catalogo',
  ticker: 'WEGE3',
  name: 'WEG',
  assetClass: AssetClass.acoesBr,
  sector: 'Bens industriais',
  currency: CurrencyCode.brl,
  quantity: 10,
  avgPrice: 32,
  currentPrice: 38.4,
  fxRate: 1,
  balanceBrl: 384,
  investedBrl: 320,
  createdAt: _day,
  updatedAt: _day,
);
final _day = DateTime(2026, 12, 28);

/// Carteira sem ativos. Nada é consultado.
class _CatalogPortfolio extends StatefulWidget {
  const _CatalogPortfolio({
    required this.child,
    this.snapshot = const PortfolioSnapshot(),
  });
  final PortfolioSnapshot snapshot;
  final Widget child;

  @override
  State<_CatalogPortfolio> createState() => _CatalogPortfolioState();
}

class _CatalogPortfolioState extends State<_CatalogPortfolio> {
  late final _portfolio = _EmptyPortfolio(widget.snapshot);

  @override
  void dispose() {
    _portfolio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AppPortfolioScope.value(value: _portfolio, child: widget.child);
}

class _EmptyPortfolio extends Cubit<PortfolioState> implements PortfolioBloc {
  _EmptyPortfolio(PortfolioSnapshot snapshot)
    : super(
        PortfolioState(
          isAuthenticated: true,
          status: PortfolioLoadStatus.ready,
          snapshot: snapshot,
        ),
      );

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _Health extends Cubit<ApiHealthState> implements ApiHealthCubit {
  _Health(HealthLoadStatus status) : super(ApiHealthState(status: status));

  @override
  Future<void> checkHealth() async {}
}

class _Analyst extends Cubit<AiAnalystState> implements AiAnalystBloc {
  _Analyst(super.initialState);

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _Import extends Cubit<SmartImportState> implements SmartImportBloc {
  _Import(super.initialState);

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _Plan extends Cubit<PlanStatementState> implements PlanStatementBloc {
  _Plan(super.initialState);

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _Revert extends Cubit<PlanRevertState> implements PlanRevertBloc {
  _Revert(super.initialState);

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}

class _Export extends Cubit<FileExportState> implements FileExportBloc {
  _Export() : super(const FileExportState(FileExportStatus.idle));

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}
