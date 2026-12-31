import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_issues.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/pages/portfolio_issues_page.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/overview_sections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../widgetbook/catalog_nodes.dart';

const _through = '2026-12-23';

PortfolioSnapshot _income(Map<String, Object?> book) => PortfolioSnapshot(
  dividendsSummary: DividendsConsolidatedSummaryEntity(
    totalAllTimeBrl: 0,
    total12mBrl: 0,
    monthlyAverage12mBrl: 0,
    yoyGrowthPct: 0,
    projectedAnnualBrl: 0,
    monthlySeries: const [],
    byTicker: const [],
    entries: const [],
    incomeBook: decodeIncomeBook({
      'through': _through,
      'complete': false,
      ...book,
    }),
  ),
);

Map<String, Object?> _right(String ticker, String? exDate, {String? record}) =>
    {
      'ticker': ticker,
      'status': 'missing_payment',
      'exDate': exDate,
      'recordDate': record,
    };

PortfolioSnapshot _daily({
  String through = _through,
  String? quote,
  String? cdi,
  List<String> missing = const [],
  Map<String, int> estimates = const {'carried_price': 1, 'missing_cdi': 1},
  Map<String, Object?>? evidence,
  List<PortfolioAssetEntity> assets = const [],
}) => PortfolioSnapshot(
  assets: assets,
  returnReport: decodeReturnReport({
    'revision': 'demo',
    'through': through,
    'dailyTwr': {
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'managementOnly': true,
      'lastQuoteDate': quote,
      'lastCdiDate': cdi,
      'months': [
        {
          'month': through.substring(0, 7),
          'returnPct': 0,
          'linkedPct': 0,
          'quality': 'estimated',
          'estimates': estimates,
          'missingCdiDates': missing,
          'evidence': ?evidence,
        },
      ],
    },
  }),
);

PortfolioAssetEntity _asset(Map<String, dynamic> pricing) =>
    PortfolioAssetEntity(
      id: 'a',
      ownerId: 'o',
      ticker: 'RENDA',
      name: 'Aplicação',
      assetClass: AssetClass.rendaFixa,
      sector: 'Outros',
      quantity: 1,
      avgPrice: 1,
      currentPrice: 1,
      currency: CurrencyCode.brl,
      fxRate: 1,
      balanceBrl: 1,
      investedBrl: 1,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
      pricing: {'method': 'curve', 'valueBrl': 1, 'costBrl': 1, ...pricing},
    );

Iterable<String?> _tickers(PortfolioIssues issues, IssueKind kind) =>
    (issues.groups[kind] ?? const {}).map((item) => item.ticker);

void main() {
  group('Proventos sem data de pagamento', () {
    test('até 90 dias aguardam a fonte e depois disso pedem conferência', () {
      final issues = PortfolioIssues(
        _income({
          'rights': [
            _right('DIAS30', '2026-11-23'),
            _right('DIAS90', '2026-09-24'),
            _right('DIAS91', '2026-09-23'),
            _right('DIAS200', '2026-06-06'),
          ],
        }),
      );
      expect(_tickers(issues, IssueKind.incomeDate), ['DIAS30', 'DIAS90']);
      expect(_tickers(issues, IssueKind.paymentReview), ['DIAS91', 'DIAS200']);
      expect(IssueKind.incomeDate.automatic, isTrue);
      expect(IssueKind.paymentReview.automatic, isFalse);
    });

    test(
      'sem data ex vale a de registro e sem nenhuma continua automático',
      () {
        final issues = PortfolioIssues(
          _income({
            'rights': [
              _right('REGISTRO', '', record: '2026-01-05'),
              _right('NENHUMA', null),
            ],
          }),
        );
        expect(_tickers(issues, IssueKind.paymentReview), ['REGISTRO']);
        final waiting = issues.groups[IssueKind.incomeDate]!.single;
        expect(waiting.label, 'NENHUMA · Data a confirmar');
      },
    );

    test('a lista do histórico inteiro substitui a cortada', () {
      final rights = [_right('RECENTE', '2026-12-01')];
      final old = _right('ANTIGO', '2023-05-10');
      final whole = PortfolioIssues(
        _income({
          'rights': rights,
          'rightsTotal': 700,
          'unresolved': [...rights, old],
        }),
      );
      expect(_tickers(whole, IssueKind.incomeDate), ['RECENTE']);
      expect(_tickers(whole, IssueKind.paymentReview), ['ANTIGO']);
      expect(
        whole.groups[IssueKind.paymentReview]!.single.label,
        contains('10/05/2023'),
      );

      // Vazia quer dizer que nada falta. Ausente mantém a leitura anterior.
      final none = PortfolioIssues(
        _income({'rights': rights, 'unresolved': <Object>[], 'complete': true}),
      );
      expect(none.groups, isEmpty);
      for (final absent in [
        {'rights': rights},
        {'rights': rights, 'unresolved': null},
      ]) {
        final issues = PortfolioIssues(_income(absent));
        expect(_tickers(issues, IssueKind.incomeDate), ['RECENTE']);
      }
    });

    test('o atalho da Visão geral segue a mesma lista', () {
      List<String> banner(String exDate) => OverviewReviewBanner.of(
        PortfolioState(
          snapshot: _income({
            'unresolved': [_right('X', exDate)],
          }),
        ),
      );
      expect(banner('2026-12-01'), isEmpty);
      expect(banner('2026-01-05'), [IssueKind.paymentReview.title]);
    });
  });

  group('Atraso normal das fontes', () {
    test('um dia útil não vira item, nem com feriado e fim de semana', () {
      for (final (last, through) in [
        ('2026-12-22', '2026-12-23'),
        ('2026-12-18', '2026-12-21'),
        ('2026-12-24', '2026-12-28'),
      ]) {
        for (final cdi in [last, null]) {
          final issues = PortfolioIssues(
            _daily(through: through, quote: last, cdi: cdi, missing: [through]),
          );
          expect(issues.groups, isEmpty, reason: '$last, $through, $cdi');
        }
      }
    });

    test('mais de um dia útil aparece com as datas', () {
      for (final cdi in ['2026-12-21', null]) {
        final issues = PortfolioIssues(
          _daily(
            quote: '2026-12-21',
            cdi: cdi,
            missing: ['2026-12-22', '2026-12-23'],
          ),
        );
        expect(issues.groups[IssueKind.cdi]!.map((i) => i.label), [
          '22/12/2026',
          '23/12/2026',
        ]);
        expect(
          issues.groups[IssueKind.quoteDate]!.single.label,
          'Cotação de 21/12/2026 · Carteira até 23/12/2026',
        );
      }
    });

    test('lacuna antiga do CDI continua na lista e o dia corrente não', () {
      final issues = PortfolioIssues(
        _daily(cdi: '2026-12-22', missing: ['2026-12-10', '2026-12-23']),
      );
      expect(issues.groups[IssueKind.cdi]!.single.label, '10/12/2026');
    });

    test('mês sem as datas segue o último CDI publicado', () {
      Set<IssueKind> kinds(String? cdi) =>
          PortfolioIssues(_daily(cdi: cdi)).groups.keys.toSet();
      expect(kinds('2026-12-22'), isEmpty);
      expect(kinds('2026-12-18'), {IssueKind.cdi});
      expect(kinds(null), {IssueKind.cdi});
    });

    test('taxa estimada só vira item depois de um dia útil', () {
      Map<IssueKind, Set<IssueDetail>> groups(Map<String, dynamic> pricing) =>
          PortfolioIssues(PortfolioSnapshot(assets: [_asset(pricing)])).groups;
      expect(
        groups({'estimatedAfter': '2026-12-22', 'asOf': _through}),
        isEmpty,
      );
      for (final pricing in [
        {'estimatedAfter': '2026-12-21', 'asOf': _through},
        // A cota de plano repete a própria data: não prova que está em dia.
        {'estimatedAfter': '2026-09-30', 'asOf': '2026-09-30'},
        {'estimatedAfter': '2026-12-22'},
        // Sem saldo não é atraso, é falta de dado.
        {
          'estimatedAfter': '2026-12-22',
          'asOf': _through,
          'valueBrl': null,
          'reason': 'missing_rate',
        },
      ]) {
        expect(groups(pricing).keys, [IssueKind.price], reason: '$pricing');
      }
    });
  });

  test('evidence é lido, não marca estimativa e não gera item', () {
    final data = _daily(
      estimates: const {},
      evidence: {'income_proof': 2, 'bank_statement': 1, 'ruim': 'x'},
    );
    final month = data.managementReturns.daily!.months.single;
    expect(month.evidence, {'income_proof': 2, 'bank_statement': 1});
    expect(PortfolioIssues(data).groups, isEmpty);
    final absent = _daily(estimates: const {});
    expect(absent.managementReturns.daily!.months.single.evidence, isEmpty);
  });

  test('direitos: ausente, vazio e formato inválido não se confundem', () {
    final absent = decodeIncomeBook({'rights': <Object>[]})!;
    expect(absent.unresolved, isNull);
    expect(absent.rightsTotal, isNull);
    final book = decodeIncomeBook({
      'rightsTotal': 700,
      'unresolved': [_right('X', '2026-01-05'), 'ruim'],
    })!;
    expect(book.rightsTotal, 700);
    expect(book.unresolved!.single.ticker, 'X');
    expect(() => book.unresolved!.clear(), throwsUnsupportedError);
    expect(decodeIncomeBook({'unresolved': <Object>[]})!.unresolved, isEmpty);
    expect(decodeIncomeBook({'unresolved': 'x'})!.unresolved, isNull);
    expect(book, isNot(absent));
  });

  group('divergência de fonte', () {
    SourceNotice notice(String ticker, {int count = 2, String? reason}) =>
        SourceNotice(
          ticker: ticker,
          reason: reason ?? 'source_divergence',
          count: count,
          lastExDate: '2026-11-23',
        );

    test('vira um aviso automático por ativo, mesmo sem série diária', () {
      final issues = PortfolioIssues(
        PortfolioSnapshot(
          sourceNotices: [
            notice('TESTE3'),
            notice('TESTE4', count: 1),
            // Um motivo que o app não conhece não vira divergência.
            notice('TESTE11', reason: 'outro'),
          ],
        ),
      );
      expect(issues.groups.keys, [IssueKind.sourceDivergence]);
      expect(issues.groups[IssueKind.sourceDivergence]!.map((i) => i.label), [
        'TESTE3 · 2 proventos · Última data-ex 23/11/2026',
        'TESTE4 · 1 provento · Última data-ex 23/11/2026',
      ]);
      expect((issues.toCheck, issues.automatic), (0, 2));
    });

    for (final playful in [false, true]) {
      testWidgets('Pendências mostra o texto, descontraído=$playful', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CntTheme.dark(),
            home: CntVoice(
              playful: playful,
              child: Scaffold(
                body: IssuesView(
                  data: PortfolioSnapshot(sourceNotices: [notice('TESTE3')]),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text(IssueKind.sourceDivergence.title));
        await tester.pumpAndSettle();
        expect(
          find.text(sourceDivergenceText(playful: playful)),
          findsOneWidget,
        );
        expect(find.text('Ver proventos'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  test('códigos da data de pagamento têm texto', () {
    expect(
      returnReasonLabel('payment_date_evidence'),
      'Data de pagamento do comunicado da empresa',
    );
    expect(
      returnReasonLabel('reference_payment_date'),
      'Data de pagamento do seu arquivo importado',
    );
  });

  for (final width in [390.0, 1200.0]) {
    for (final dark in [true, false]) {
      testWidgets('Catálogo mostra os dois grupos em $width dark=$dark', (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = Size(width, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Future<void> show(String name) async {
          final entry = catalogCases()
              .singleWhere(
                (c) => c.component == 'Pendências' && c.entry.name == name,
              )
              .entry;
          await tester.pumpWidget(
            MaterialApp(
              key: ValueKey(name),
              theme: dark ? CntTheme.dark() : CntTheme.light(),
              home: Builder(builder: entry.builder),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        await show('A conferir e automáticas');
        expect(find.text('A conferir'), findsOneWidget);
        expect(find.text(IssueKind.paymentReview.title), findsOneWidget);
        expect(find.text('Atualizações automáticas'), findsOneWidget);
        expect(find.text(IssueKind.incomeDate.title), findsOneWidget);
        expect(find.text(IssueKind.cdi.title), findsOneWidget);
        expect(find.text(IssueKind.quoteDate.title), findsNothing);
        await tester.tap(find.text('Ver proventos').first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await show('Só automáticas');
        expect(find.text('A conferir'), findsNothing);
        expect(find.text('Tudo em dia'), findsOneWidget);
        expect(find.text(IssueKind.incomeDate.title), findsOneWidget);
      });
    }
  }
}
