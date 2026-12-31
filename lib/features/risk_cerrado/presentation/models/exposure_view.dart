import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/domain/entities/portfolio_exposure.dart';
import 'package:equatable/equatable.dart';

/// O que o bloco "Exposição" escreve e desenha. Os percentuais são os da API:
/// aqui só há texto e largura de barra.
final class ExposureView extends Equatable {
  const ExposureView._({
    required this.subtitle,
    required this.hasFunds,
    required this.companies,
    required this.sectors,
    required this.countries,
    required this.uncovered,
    required this.references,
    required this.notes,
  });

  factory ExposureView.of(PortfolioExposure data) {
    final hasFunds = data.funds.isNotEmpty;
    final companies = data.companies.take(maxCompanies).toList();
    final top = _top(companies.map((company) => company.weightPct));
    final dates = {
      for (final fund in data.funds) fund.symbol: fund.referenceDate,
    };
    final covered = data.funds.where((fund) => fund.covered);
    final uncovered = [
      for (final fund in data.funds)
        if (!fund.covered) fund.symbol,
    ];
    final months = <String, List<String>>{};
    for (final fund in covered) {
      (months[_reference(fund.referenceDate)] ??= []).add(fund.symbol);
    }
    return ExposureView._(
      hasFunds: hasFunds,
      subtitle: !hasFunds
          ? 'Só posições diretas'
          : switch (data.coveragePct) {
              final pct? => 'Cobre ${_coverage(pct)} da carteira',
              null => null,
            },
      companies: [
        for (final company in companies)
          CompanyBar._of(company, top: top, dates: dates),
      ],
      sectors: SliceBar._all(data.sectors),
      countries: SliceBar._all(data.countries),
      uncovered: uncovered,
      references: [
        for (final MapEntry(:key, :value) in months.entries)
          '$key (${value.join(', ')})',
      ],
      notes: {
        for (final code in data.reasons)
          // Os fundos sem composição já estão na lista, pelo nome.
          if (code != 'holdings_unavailable' || uncovered.isEmpty)
            readingReasonLabel(code),
      }.toList(),
    );
  }

  static const maxCompanies = 10;

  /// Nulo quando há fundo e a API não soube a cobertura.
  final String? subtitle;
  final bool hasFunds;
  final List<CompanyBar> companies;
  final List<SliceBar> sectors, countries;

  /// Fundos que ficaram fechados.
  final List<String> uncovered;

  /// Mês de cada composição, com os fundos dele.
  final List<String> references;
  final List<String> notes;

  bool get isEmpty => companies.isEmpty && sectors.isEmpty && countries.isEmpty;

  /// Cor sozinha não distingue: as duas partes têm legenda quando aparecem.
  bool get hasIndirect => companies.any((company) => company.funds.isNotEmpty);

  static double _top(Iterable<double> weights) => weights.fold(0.0, math.max);

  /// Nunca arredonda para "100%" o que não é tudo, nem para "0%" o que existe.
  static String _coverage(double pct) => pct > 0 && pct < 1
      ? 'menos de 1%'
      : CntFormat.percent(
          pct < 100 ? math.min(pct.roundToDouble(), 99) : pct,
          decimals: 0,
        );

  static String percent(double pct) => pct > 0 && pct < .05
      ? '< ${CntFormat.percent(.1, decimals: 1)}'
      : CntFormat.percent(pct, decimals: 1);

  static String _reference(DateTime? date) =>
      date == null ? 'sem data' : CntFormat.month(date);

  @override
  List<Object?> get props => [
    subtitle,
    hasFunds,
    companies,
    sectors,
    countries,
    uncovered,
    references,
    notes,
  ];
}

/// Uma empresa: as partes da barra vão de 0 a 1, contra a maior da lista.
final class CompanyBar extends Equatable {
  const CompanyBar._({
    required this.name,
    required this.symbol,
    required this.weight,
    required this.direct,
    required this.indirect,
    required this.directShare,
    required this.indirectShare,
    required this.funds,
  });

  factory CompanyBar._of(
    CompanyExposure company, {
    required double top,
    required Map<String, DateTime?> dates,
  }) {
    double share(double pct) => top > 0 ? (pct / top).clamp(0.0, 1.0) : 0;
    final whole = share(company.weightPct);
    // A parte vendida de um fundo é negativa e reduz o total.
    final direct = math.min(share(company.directPct), whole);
    return CompanyBar._(
      name: company.name,
      symbol: company.symbol == company.name ? null : company.symbol,
      weight: ExposureView.percent(company.weightPct),
      direct: ExposureView.percent(company.directPct),
      indirect: ExposureView.percent(company.indirectPct),
      directShare: direct,
      indirectShare: company.indirectPct > 0 ? whole - direct : 0,
      funds: [
        for (final fund in company.via)
          (symbol: fund, reference: ExposureView._reference(dates[fund])),
      ],
    );
  }

  final String name, weight, direct, indirect;
  final String? symbol;
  final double directShare, indirectShare;

  /// Os fundos de origem, do que mais pesa ao que menos pesa.
  final List<({String symbol, String reference})> funds;

  String get spoken => [
    name,
    ?symbol,
    '$weight da carteira',
    if (funds.isNotEmpty) '$direct direto e $indirect por fundos',
  ].join(', ');

  @override
  List<Object?> get props => [
    name,
    symbol,
    weight,
    direct,
    indirect,
    directShare,
    indirectShare,
    funds,
  ];
}

/// Um setor ou um país. A parte negativa, como a dívida de um fundo, tem número
/// e não tem barra.
final class SliceBar extends Equatable {
  const SliceBar._(this.name, this.weight, this.share, this.negative);

  static List<SliceBar> _all(List<ExposureSlice> slices) {
    final top = ExposureView._top(slices.map((slice) => slice.weightPct));
    return [
      for (final slice in slices)
        SliceBar._(
          slice.name,
          ExposureView.percent(slice.weightPct),
          top > 0 ? (slice.weightPct / top).clamp(0.0, 1.0) : 0,
          slice.weightPct < 0,
        ),
    ];
  }

  final String name, weight;
  final double share;
  final bool negative;

  @override
  List<Object?> get props => [name, weight, share, negative];
}
