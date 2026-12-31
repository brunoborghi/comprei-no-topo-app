import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/exposure_view.dart';
import 'package:flutter_test/flutter_test.dart';

PortfolioExposure _data({
  double? coverage = 82.4,
  List<CompanyExposure> companies = const [],
  List<ExposureSlice> sectors = const [],
  List<ExposureFund> funds = const [
    ExposureFund(symbol: 'CNTE11', covered: true),
  ],
  List<String> reasons = const [],
}) => PortfolioExposure(
  asOf: DateTime(2026, 12, 30),
  source: 'brapi',
  coveragePct: coverage,
  companies: companies,
  sectors: sectors,
  funds: funds,
  reasons: reasons,
);

CompanyExposure _company(double direct, double indirect, {String? name}) =>
    CompanyExposure(
      name: name ?? 'Companhia Fictícia',
      symbol: 'CNTA3',
      weightPct: direct + indirect,
      directPct: direct,
      indirectPct: indirect,
      via: indirect == 0 ? const [] : const ['CNTE11'],
    );

void main() {
  test('direta e por fundo: soma no texto e duas partes na barra', () {
    final bar = ExposureView.of(
      _data(companies: [_company(10, 1), _company(5.5, 0)]),
    ).companies;
    expect(bar.first.weight, '11,0%');
    expect((bar.first.direct, bar.first.indirect), ('10,0%', '1,0%'));
    expect(bar.first.directShare, closeTo(10 / 11, 1e-9));
    expect(bar.first.indirectShare, closeTo(1 / 11, 1e-9));
    expect(bar.last.directShare, closeTo(.5, 1e-9));
    expect(bar.last.indirectShare, 0);
    expect(
      bar.first.spoken,
      'Companhia Fictícia, CNTA3, 11,0% da carteira, '
      '10,0% direto e 1,0% por fundos',
    );
    expect(bar.last.spoken, 'Companhia Fictícia, CNTA3, 5,5% da carteira');
  });

  test('a parte vendida de um fundo reduz a barra, sem passar dela', () {
    final bar = ExposureView.of(_data(companies: [_company(5, -1)]))
        .companies
        .single;
    expect((bar.weight, bar.directShare, bar.indirectShare), ('4,0%', 1, 0));
  });

  test('só as dez maiores, na ordem da API', () {
    final view = ExposureView.of(
      _data(
        companies: [
          for (var i = 0; i < 30; i++) _company(30.0 - i, 0, name: '$i'),
        ],
      ),
    );
    expect(view.companies.map((c) => c.name), [
      for (var i = 0; i < 10; i++) '$i',
    ]);
  });

  test('a cobertura não arredonda para tudo nem para nada', () {
    String? of(double? pct) => ExposureView.of(_data(coverage: pct)).subtitle;
    expect(of(82.4), 'Cobre 82% da carteira');
    expect(of(99.7), 'Cobre 99% da carteira');
    expect(of(100), 'Cobre 100% da carteira');
    expect(of(.3), 'Cobre menos de 1% da carteira');
    expect(of(0), 'Cobre 0% da carteira');
    expect(of(null), isNull);
  });

  test('sem fundos, não fala em cobertura', () {
    final view = ExposureView.of(_data(funds: const [], coverage: 100));
    expect(view.subtitle, 'Só posições diretas');
    expect(view.references, isEmpty);
    expect(view.uncovered, isEmpty);
  });

  test('fundos fechados pelo nome e datas agrupadas por mês', () {
    final view = ExposureView.of(
      _data(
        funds: [
          ExposureFund(
            symbol: 'CNTE11',
            covered: true,
            referenceDate: DateTime(2026, 11, 30),
          ),
          ExposureFund(
            symbol: 'CNTF11',
            covered: true,
            referenceDate: DateTime(2026, 11, 28),
          ),
          const ExposureFund(symbol: 'CNTG11', covered: true),
          const ExposureFund(symbol: 'CNTZ11', covered: false),
        ],
        reasons: const ['holdings_unavailable', 'holdings_stale', 'novo'],
      ),
    );
    expect(view.uncovered, ['CNTZ11']);
    expect(view.references, ['nov/2026 (CNTE11, CNTF11)', 'sem data (CNTG11)']);
    expect(view.notes, [
      'Há composição de fundo com mais de 180 dias',
      'Dado indisponível',
    ]);
  });

  test('peso pequeno não vira zero, e o negativo não tem barra', () {
    final view = ExposureView.of(
      _data(
        companies: [_company(0, .02)],
        sectors: const [
          ExposureSlice('Energia', 8),
          ExposureSlice('Caixa', -1),
        ],
      ),
    );
    expect(view.companies.single.weight, '< 0,1%');
    final debt = view.sectors.last;
    expect((debt.share, debt.negative), (0, true));
    expect(debt.weight, '−1,0%');
  });
}
