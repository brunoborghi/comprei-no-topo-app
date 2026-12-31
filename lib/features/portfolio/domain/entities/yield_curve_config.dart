import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:equatable/equatable.dart';

/// Annualized yield curve configuration for fixed-income / Previdência / Outros assets.
final class YieldCurveConfig extends Equatable {
  const YieldCurveConfig({
    required this.curveType,
    required this.rateValue,
    required this.cdiReferencePct,
    required this.ipcaReferencePct,
  });

  final YieldCurveType curveType;

  /// Rate value in percentage points:
  /// - `prefixado`: annual nominal rate (e.g. `12.5` = 12.5% a.a.)
  /// - `pct_cdi`: percentage of CDI (e.g. `110` = 110% CDI)
  /// - `ipca_plus`: real spread over IPCA (e.g. `6.5` = IPCA + 6.5% a.a.)
  /// - `cdi_plus`: spread over CDI (e.g. `2.0` = CDI + 2.0% a.a.)
  final double rateValue;

  /// Reference annual CDI rate (%) used when accruing `pct_cdi` or `cdi_plus`.
  final double cdiReferencePct;

  /// Reference annual IPCA rate (%) used when accruing `ipca_plus`.
  final double ipcaReferencePct;

  String get displayLabel {
    final rateStr = rateValue.toStringAsFixed(
      rateValue == rateValue.roundToDouble() ? 0 : 2,
    );
    return switch (curveType) {
      YieldCurveType.prefixado => '$rateStr% a.a. (Prefixado)',
      YieldCurveType.pctCdi => '$rateStr% do CDI',
      YieldCurveType.ipcaPlus => 'IPCA + $rateStr% a.a.',
      YieldCurveType.cdiPlus => 'CDI + $rateStr% a.a.',
    };
  }

  @override
  List<Object?> get props => [
        curveType,
        rateValue,
        cdiReferencePct,
        ipcaReferencePct,
      ];
}
