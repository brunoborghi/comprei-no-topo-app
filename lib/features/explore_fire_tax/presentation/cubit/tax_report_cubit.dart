import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_calculator_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

@injectable
class TaxReportCubit extends Cubit<TaxReportResult> {
  TaxReportCubit(this._computeTaxReport)
      : super(
          const TaxReportResult(
            monthlyRows: [],
            totalDarfYearBrl: 0.0,
            accumulatedLossByClass: {},
            bensEDireitos: [],
          ),
        );

  final ComputeTaxReportUseCase _computeTaxReport;

  int selectedYear = DateTime.now().year;

  void syncPortfolio({
    required List<PortfolioAssetEntity> assets,
    required List<PortfolioTransactionEntity> transactions,
    int? year,
  }) {
    selectedYear = year ?? selectedYear;
    emit(
      _computeTaxReport(
        assets: assets,
        transactions: transactions,
        year: selectedYear,
      ),
    );
  }
}
