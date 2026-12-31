import 'dart:async';

import 'package:comprei_no_topo_app/core/contracts/market/market_read.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/next_earnings_badge.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/ownership_section.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/follow_up_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/live_market_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_intelligence_repository.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_follow_up.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Controle e próximo resultado no Raio-X. Da Onda 2 de `brapi-acompanhamento`.
const raioXControleScreens = <ScreenStory>[
  ScreenStory('Raio-X, Controle', [
    ScreenState('Acionistas e administradores', _full),
    ScreenState('Período e valores incompletos', _partial),
    ScreenState('Sem negociação em 24 meses', _quiet),
    ScreenState('Só acionistas', _noInsiders),
    ScreenState('Só administradores', _noShareholders),
    ScreenState('Carregando', _loading),
    ScreenState('Falha', _failed),
    ScreenState('Sem dado na fonte', _missing),
    ScreenState('Valores ocultos', _full, masked: true),
  ]),
  ScreenStory('Raio-X, Próximo resultado', [
    ScreenState('Data confirmada', _confirmed),
    ScreenState('Data estimada', _estimated),
    ScreenState('Data a confirmar', _unconfirmed),
  ]),
];

Widget _full(BuildContext _) => const OwnershipPreview(
  OwnershipPreviewKind.full,
  key: ValueKey('completo'),
);
Widget _partial(BuildContext _) => const OwnershipPreview(
  OwnershipPreviewKind.partial,
  key: ValueKey('incompleto'),
);
Widget _quiet(BuildContext _) => const OwnershipPreview(
  OwnershipPreviewKind.quiet,
  key: ValueKey('sem-negociacao'),
);
Widget _noInsiders(BuildContext _) => const OwnershipPreview(
  OwnershipPreviewKind.noInsiders,
  key: ValueKey('so-acionistas'),
);
Widget _noShareholders(BuildContext _) => const OwnershipPreview(
  OwnershipPreviewKind.noShareholders,
  key: ValueKey('so-administradores'),
);
Widget _loading(BuildContext _) => const OwnershipPreview(
  OwnershipPreviewKind.loading,
  key: ValueKey('carregando'),
);
Widget _failed(BuildContext _) =>
    const OwnershipPreview(OwnershipPreviewKind.failed, key: ValueKey('falha'));
Widget _missing(BuildContext _) => const OwnershipPreview(
  OwnershipPreviewKind.missing,
  key: ValueKey('sem-dado'),
);
Widget _confirmed(BuildContext _) =>
    const _NextEarnings('confirmed', key: ValueKey('confirmada'));
Widget _estimated(BuildContext _) =>
    const _NextEarnings('estimated', key: ValueKey('estimada'));
Widget _unconfirmed(BuildContext _) =>
    const _NextEarnings('unknown', key: ValueKey('a-confirmar'));

enum OwnershipPreviewKind {
  full,

  /// Falta o mês mais antigo e o valor de uma das somas.
  partial,

  /// A fonte respondeu, e ninguém negociou.
  quiet,
  noInsiders,
  noShareholders,
  loading,
  failed,
  missing,
  notApplicable,
}

const _company = 'CNTA3';

/// A largura do celular e, a partir do tablet, a do painel do Raio-X.
class _Pane extends StatelessWidget {
  const _Pane(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      padding: EdgeInsets.all(CntPageScaffold.marginFor(width)),
      child: Align(
        alignment: Alignment.topRight,
        child: SizedBox(
          width: width < CntBreakpoint.tablet.min
              ? null
              : AppLayoutTokens.drawerWidth(
                  width,
                  minimum: CntPanelSize.lg.width,
                ),
          child: child,
        ),
      ),
    );
  }
}

/// A seção com uma empresa fictícia, sem rede.
class OwnershipPreview extends StatelessWidget {
  const OwnershipPreview(this.kind, {super.key});

  final OwnershipPreviewKind kind;

  @override
  Widget build(BuildContext context) => _Pane(
    OwnershipScope(
      ticker: _company,
      load: LoadOwnership(_Companies(kind)),
      child: const OwnershipSection(),
    ),
  );
}

class _NextEarnings extends StatelessWidget {
  const _NextEarnings(this.confirmation, {super.key});

  final String confirmation;

  @override
  Widget build(BuildContext context) => _Pane(
    Align(
      alignment: Alignment.topLeft,
      child: NextEarningsBadge(
        ticker: _company,
        load: LoadNextEarnings(
          _Agenda(confirmation),
          now: () => DateTime(2026, 12, 30),
        ),
      ),
    ),
  );
}

class _Agenda implements LiveMarketRepository {
  const _Agenda(this.confirmation);
  final String confirmation;

  @override
  Future<Result<List<MarketEventEntity>>> fetchMarketCalendar({
    MarketRead? read,
    List<String> tickers = const [],
    String? from,
    String? to,
    String? category,
  }) async => Success([
    MarketEventEntity(
      id: 'resultado',
      date: '2027-02-24',
      title: 'Balanço $_company',
      category: 'Balanços',
      ticker: _company,
      confirmation: confirmation,
      status: EarningsStatus.scheduled,
    ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Companies implements MarketIntelligenceRepository {
  const _Companies(this.kind);
  final OwnershipPreviewKind kind;

  @override
  Future<Result<Reading<CompanyOwnership>>> getOwnership(
    String ticker, {
    MarketRead? read,
  }) => switch (kind) {
    OwnershipPreviewKind.loading =>
      Completer<Result<Reading<CompanyOwnership>>>().future,
    OwnershipPreviewKind.failed => Future.value(const Err(NetworkFailure())),
    OwnershipPreviewKind.missing => Future.value(
      const Success(ReadingMissing(ReadingGap.notAvailable)),
    ),
    OwnershipPreviewKind.notApplicable => Future.value(
      const Success(ReadingMissing(ReadingGap.notApplicable)),
    ),
    _ => Future.value(Success(ReadingReady(catalogOwnership(kind)!))),
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Uma empresa fictícia, com 24 meses até dezembro de 2026. Nula nos estados sem
/// leitura.
CompanyOwnership? catalogOwnership(OwnershipPreviewKind kind) => switch (kind) {
  OwnershipPreviewKind.loading ||
  OwnershipPreviewKind.failed ||
  OwnershipPreviewKind.missing ||
  OwnershipPreviewKind.notApplicable => null,
  _ => CompanyOwnership(
    ticker: _company,
    companyName: 'Companhia fictícia',
    source: 'brapi',
    fetchedAt: DateTime.utc(2026, 12, 30, 9),
    reasons: [
      if (kind == OwnershipPreviewKind.partial) 'insiders_partial',
      if (kind == OwnershipPreviewKind.noInsiders ||
          kind == OwnershipPreviewKind.noShareholders)
        'not_available',
    ],
    insiders: kind == OwnershipPreviewKind.noInsiders
        ? null
        : InsiderActivity(
            latestReportDate: DateTime(2026, 11),
            months: [
              if (kind != OwnershipPreviewKind.quiet)
                for (final (year, month, role, direction, quantity, volume)
                    in _trades)
                  if (kind != OwnershipPreviewKind.partial || year == 2026)
                    InsiderMonth(
                      month: DateTime(year, month),
                      role: role,
                      direction: direction,
                      quantity: quantity,
                      volumeBrl: volume,
                    ),
              if (kind == OwnershipPreviewKind.partial)
                InsiderMonth(
                  month: DateTime(2026, 10),
                  role: InsiderRole.unknown,
                  direction: InsiderDirection.buy,
                  quantity: 8000,
                ),
            ],
          ),
    shareholders: kind == OwnershipPreviewKind.noShareholders
        ? null
        : OwnershipStructure(
            referenceDate: DateTime(2026, 11, 30),
            freeFloatPct: 38.5,
            holderCounts: const OwnershipCounts(
              individuals: 184320,
              companies: 1260,
              institutions: 418,
            ),
            holders: [
              const OwnershipHolder(
                name: 'Holding fictícia de participações e investimentos',
                isController: true,
                totalPct: 41.2,
                commonPct: 62.4,
                preferredPct: 0,
              ),
              for (var i = 2; i <= 15; i++)
                OwnershipHolder(
                  name: 'Acionista fictício $i',
                  kind: i == 2
                      ? 'government'
                      : i.isEven
                      ? 'foreign'
                      : null,
                  isController: false,
                  totalPct: 9.6 - i * .6,
                  commonPct: 8.8 - i * .5,
                  preferredPct: i == 15 ? null : 11.2 - i * .7,
                ),
            ],
          ),
  ),
};

const _buy = InsiderDirection.buy, _sell = InsiderDirection.sell;
const _trades = [
  (2025, 2, InsiderRole.controller, _buy, 120000.0, 2160000.0),
  (2025, 4, InsiderRole.director, _sell, 45000.0, 855000.0),
  (2025, 7, InsiderRole.board, _buy, 30000.0, 612000.0),
  (2025, 9, InsiderRole.statutoryBody, _buy, 6000.0, 126000.0),
  (2025, 11, InsiderRole.controller, _sell, 80000.0, 1720000.0),
  (2026, 1, InsiderRole.fiscalCouncil, _buy, 4000.0, 88000.0),
  (2026, 3, InsiderRole.director, _buy, 52000.0, 1196000.0),
  (2026, 5, InsiderRole.board, _sell, 26000.0, 624000.0),
  (2026, 9, InsiderRole.director, _buy, 40000.0, 1000000.0),
  (2026, 9, InsiderRole.board, _sell, 61000.0, 1525000.0),
  (2026, 11, InsiderRole.controller, _buy, 35000.0, 910000.0),
];
