import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/business_years.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:flutter_test/flutter_test.dart';

CvmFinancialsEntity _data(
  List<CvmIncomeRowEntity> incomes, {
  Map<String, String> reasons = const {},
}) => CvmFinancialsEntity(
  ticker: 'CNTA3',
  companyName: '',
  source: 'brapi',
  updatedAt: '',
  ratios: CvmRatiosEntity(reasons: reasons),
  incomes: incomes,
  balances: const [],
  cashFlows: const [],
  documents: const [],
);

CvmIncomeRowEntity _row(
  DateTime end, {
  String period = 'Anual',
  double? revenue = 1,
  double? eps,
}) => CvmIncomeRowEntity(
  year: end.year,
  period: period,
  revenueBn: revenue,
  netIncomeBn: 0,
  epsBrl: eps,
  endDate: end,
);

void main() {
  test('trimestres do mesmo ano não se sobrepõem, e a falta fica vazia', () {
    final points = resultPoints(
      _data([
        _row(DateTime(2025, 3, 31), period: '1T25', revenue: 2),
        _row(DateTime(2025, 6, 30), period: '2T25', revenue: null),
        _row(DateTime(2025, 12, 31), period: '4T25', revenue: 4),
        _row(DateTime(2026, 3, 31), period: '1T26', revenue: 5),
      ]),
      StatementPeriod.quarterly,
    );
    expect(
      [for (final p in points) p.label],
      ['1T25', '2T25', '3T25', '4T25', '1T26'],
    );
    expect([for (final p in points) p.revenue], [2e9, null, null, 4e9, 5e9]);
    // Zero é valor; a falta, não.
    expect([for (final p in points) p.netIncome], [0, 0, null, 0, 0]);
  });

  test('no máximo doze trimestres e dez exercícios', () {
    final quarters = resultPoints(
      _data([for (var i = 0; i < 15; i++) _row(DateTime(2022, 4 + i * 3, 0))]),
      StatementPeriod.quarterly,
    );
    expect(quarters, hasLength(12));
    expect((quarters.first.label, quarters.last.label), ('4T22', '3T25'));
    final years = resultPoints(
      _data([for (var y = 2012; y <= 2025; y++) _row(DateTime(y, 12, 31))]),
      StatementPeriod.annual,
    );
    expect((years.first.label, years.last.label), ('2016', '2025'));
    expect(resultPoints(_data(const []), StatementPeriod.quarterly), isEmpty);
  });

  test('o nome da linha vem do fim do período', () {
    final end = DateTime(2025, 9, 30);
    expect(statementLabel(2025, end, StatementPeriod.quarterly), '3T25');
    expect(statementLabel(2025, end, StatementPeriod.annual), '2025');
    expect(statementLabel(2025, null, StatementPeriod.quarterly), '2025');
  });

  group('provento e lucro por ação', () {
    const paid = [CntDividendYear(2024, 1), CntDividendYear(2025, 1.2)];
    final full = [
      _row(DateTime(2024, 12, 31), eps: 2),
      _row(DateTime(2025, 12, 31), eps: 3),
    ];

    test('são do último exercício e do mesmo ano', () {
      expect(payoutYear(_data(full), paid), (
        year: 2025,
        dividends: 1.2,
        earnings: 3.0,
        gap: null,
      ));
    });

    test('ano sem provento é zero, e não ausência', () {
      final year = payoutYear(_data(full), const [CntDividendYear(2025, 0)]);
      expect((year?.dividends, year?.gap), (0.0, null));
    });

    test('sem par comparável, diz o motivo e não o número', () {
      PayoutGap? gap(
        List<CvmIncomeRowEntity> rows, [
        List<CntDividendYear> years = paid,
        Map<String, String> reasons = const {},
      ]) {
        final year = payoutYear(_data(rows, reasons: reasons), years)!;
        expect((year.dividends, year.earnings), (null, null));
        return year.gap;
      }

      expect(gap(full, paid.take(1).toList()), PayoutGap.noDividends);
      expect(
        gap(full, const [CntDividendYear(2025, 1, open: true)]),
        PayoutGap.noDividends,
      );
      expect(
        gap([full.first, _row(DateTime(2025, 12, 31))]),
        PayoutGap.noEarnings,
      );
      expect(gap([_row(DateTime(2025, 3, 31), eps: 2)]), PayoutGap.fiscalYear);
      expect(
        gap([_row(DateTime(2025, 12, 31))], paid, {'epsBrl': 'restricted'}),
        PayoutGap.withheld,
      );
    });

    test('fonte sem lucro por ação não mostra o bloco', () {
      expect(payoutYear(_data([_row(DateTime(2025, 12, 31))]), paid), isNull);
      expect(payoutYear(_data(const []), paid), isNull);
    });
  });
}
