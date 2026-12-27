import 'package:comprei_no_topo_app/features/portfolio/data/models/portfolio_reports_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('seletor e séries rejeitam cortes cruzados sem trocar o método', () {
    final adjustments = {'ABC': 1.5};
    final daily = {
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'managementOnly': true,
      'months': [
        {
          'month': '2026-12',
          'closingBalanceBrl': 0,
          'performanceBalanceBrl': 20,
        },
      ],
      'closingAdjustmentsBrl': adjustments,
    };
    final selector = {
      'series': 'dailyTwr',
      'method': 'daily_twr',
      'scope': 'portfolio_including_rdb',
      'month': '2026-12',
      'comparisonPct': 0,
    };
    final raw = {
      'revision': 'r1',
      'through': '2026-12-22',
      'dailyTwr': daily,
      'primaryManagement': selector,
      'managementScope': {
        'managementOnly': true,
        'scope': 'portfolio_ex_rdb',
        'months': [
          {
            'month': '2026-12',
            'instruments': 2,
            'deferredRdb': 0,
            'commonCdiPct': 0,
          },
        ],
      },
    };
    final report = decodeReturnReport(raw)!;
    final management = report.management;
    adjustments.clear();
    expect(management.primary!.closingAdjustmentsBrl, {'ABC': 1.5});
    expect(
      () => management.primary!.closingAdjustmentsBrl!.clear(),
      throwsUnsupportedError,
    );
    expect(management.primary!.months.single.closingBalanceBrl, 0);
    expect(management.primary!.months.single.performanceBalanceBrl, 20);
    expect(management.dietz!.months.single.commonCdiPct, 0);
    expect(management.dietz!.months.single.instruments, 2);
    expect(management.selector!.comparisonPct, 0);
    for (final invalid in [
      {'through': '2026-12-21'},
      {'revision': 'r2'},
    ]) {
      for (final key in ['dailyTwr', 'primaryManagement']) {
        final rejected = decodeReturnReport({
          ...raw,
          key: {...(key == 'dailyTwr' ? daily : selector), ...invalid},
        })!;
        expect(rejected.management.primary, isNull);
        expect(rejected.management.dietz, isNotNull);
        expect(rejected.legacy, isFalse);
      }
    }
  });
  test(
    'ausência e lista vazia de meses brutos têm significados diferentes',
    () {
      expect(decodeIncomeEvidence({})!.estimatedGrossMonths, isNull);
      expect(
        decodeIncomeEvidence({'estimatedGrossMonths': <Object?>[]})!
            .estimatedGrossMonths,
        isEmpty,
      );
    },
  );

  test(
    'risco mensal acompanha somente a revisão textual, sem igualar cortes',
    () {
      final raw = {
        'revision': 'r7',
        'through': '2026-12-26',
        'risk': {'revision': 'r7'},
        'incomeEvidence': {'revision': 7},
      };
      final risk = {'revision': 'r7', 'through': '2026-11'};
      final report = decodeReturnReport(raw, risk: risk)!;
      expect(report.risk!.through, '2026-11');
      expect(report.through, '2026-12-26');
      expect(report.incomeEvidence, isNull);
      expect(decodeReturnReport(raw)!.risk, isNull);
      for (final revision in [null, ' ', 7, 'r8']) {
        expect(
          decodeReturnReport(
            {'revision': revision},
            risk: {'revision': revision == 'r8' ? 'r7' : revision},
          )!.risk,
          isNull,
        );
      }
    },
  );
  test(
    'retorno e gestão imutáveis distinguem zero, lacuna e valor não finito',
    () {
      final point = {
        'input': {'month': '2026-12', 'capital': 0},
        'returnPct': double.nan,
      };
      final raw = {
        'revision': 'r',
        'through': '2026-12-26',
        'portfolio': {
          'points': [point],
        },
        'dailyTwr': {
          'scope': 'portfolio_including_rdb',
          'managementOnly': true,
          'method': 'daily_twr',
          'months': [
            {
              'month': '2026-11',
              'returnPct': 0,
              'ipcaPct': 0.5,
              'estimates': {'ptax': 1},
            },
          ],
        },
      };
      final a = decodeReturnReport(raw)!;
      expect(a, decodeReturnReport(raw));
      point.clear();
      final p = a.portfolio!.points.single;
      expect(p.input.capital, 0);
      expect(p.returnPct, isNull);
      final months = a.management.daily!.months;
      expect(months.first.ipcaPct, 0.5);
      expect(months.last.blockers['missing_month'], 1);
      expect(() => a.portfolio!.points.clear(), throwsUnsupportedError);
      expect(() => months.first.estimates.clear(), throwsUnsupportedError);
      expect(() => months.clear(), throwsUnsupportedError);
    },
  );
  test('evidências, parcelas, origens e direitos não retêm o JSON mutável', () {
    final sources = ['B3'];
    final evidence = decodeIncomeEvidence({
      'evidence': [
        {'sources': sources},
      ],
      'paymentHistory': {
        'symbols': ['X'],
        'days': [
          {
            'installments': [0, '1'],
          },
        ],
      },
    })!;
    final book = decodeIncomeBook({
      'rights': [
        {'revision': 10, 'netBrl': 0},
      ],
    })!;
    sources.clear();
    expect(evidence.evidence.single.sources, ['B3']);
    expect(evidence.paymentHistory!.days.single.installments, [0, null]);
    expect(
      () => evidence.evidence.single.sources.clear(),
      throwsUnsupportedError,
    );
    expect(book.rights.single.netBrl, 0);
    expect(() => book.rights.clear(), throwsUnsupportedError);
  });
  test('meta FIRE tem revisão própria e renda incompleta preserva zero', () {
    final fire = decodeFireReference({
      'goal': {'monthlyIncomeBrl': 800, 'swrPct': 4, 'revision': 42},
      'income': {'complete': false, 'receivedBrl': 0},
    })!;
    expect(fire.goal!.revision, 42);
    expect(fire.income!.receivedBrl, 0);
    expect(fire.income!.announcedBrl, isNull);
    expect(
      decodeFireReference({
        'goal': {'monthlyIncomeBrl': 800, 'swrPct': 4, 'revision': 0},
      })!.goal,
      isNull,
    );
  });
}
