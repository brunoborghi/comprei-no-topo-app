import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/management_report.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Pendências com dados fictícios: o provento sem data há mais de 90 dias fica
/// em "A conferir" e o recente, nas atualizações automáticas.
class CatalogIssues extends StatefulWidget {
  const CatalogIssues({super.key, this.review = true});

  /// Sem o provento antigo, a tela mostra só o grupo automático.
  final bool review;

  @override
  State<CatalogIssues> createState() => _CatalogIssuesState();
}

class _CatalogIssuesState extends State<CatalogIssues> {
  // Os atalhos da tela precisam de um roteador. Aqui eles não levam a nada.
  final _router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const SizedBox())],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => InheritedGoRouter(
    goRouter: _router,
    child: ColoredBox(
      color: context.cnt.canvas,
      child: IssuesView(data: _snapshot(review: widget.review)),
    ),
  );
}

PortfolioSnapshot _snapshot({required bool review}) => PortfolioSnapshot(
  sourceNotices: const [
    SourceNotice(
      ticker: 'ABCD3',
      reason: 'source_divergence',
      count: 2,
      lastExDate: '2026-11-23',
    ),
  ],
  returnReport: ReturnReport(
    revision: 'catalogo',
    through: '2026-12-23',
    legacy: false,
    management: ManagementReport(
      ManagementWindow(
        revision: 'catalogo',
        through: '2026-12-23',
        daily: true,
        rdbSource: null,
        lastQuoteDate: '2026-12-22',
        lastCdiDate: '2026-12-18',
        lastPtaxDate: null,
        referencePaymentsThrough: null,
        fromOrigin: true,
        months: [
          ManagementMonth(
            month: '2026-12',
            quality: 'estimated',
            returnPct: .8,
            linkedPct: .8,
            estimates: const {'missing_cdi': 3, 'carried_price': 1},
            missingCdiDates: const ['2026-12-21', '2026-12-22', '2026-12-23'],
          ),
        ],
      ),
      null,
      true,
    ),
  ),
  dividendsSummary: DividendsConsolidatedSummaryEntity(
    totalAllTimeBrl: 0,
    total12mBrl: 0,
    monthlyAverage12mBrl: 0,
    yoyGrowthPct: 0,
    projectedAnnualBrl: 0,
    monthlySeries: const [],
    byTicker: const [],
    entries: const [],
    incomeBook: IncomeBook(
      through: '2026-12-23',
      complete: false,
      unresolved: [
        if (review)
          for (final (ticker, date) in const [
            ('ABCD3', '2025-08-14'),
            ('EFGH4', '2026-06-05'),
          ])
            IncomeRight(
              ticker: ticker,
              type: 'Dividendo',
              status: 'missing_payment',
              recordDate: date,
              exDate: date,
            ),
        const IncomeRight(
          ticker: 'IJKL11',
          type: 'Rendimento',
          status: 'missing_payment',
          recordDate: '2026-11-30',
          exDate: '2026-12-01',
        ),
      ],
    ),
  ),
);
