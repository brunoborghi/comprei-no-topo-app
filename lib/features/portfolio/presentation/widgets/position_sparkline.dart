import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Keep market history separate from the saved position and its cost basis.
class PositionSparkline extends StatelessWidget {
  const PositionSparkline({
    super.key,
    required this.asset,
    this.width = 56,
    this.hideMissing = false,
  });

  final PortfolioAssetEntity asset;
  final double width;
  final bool hideMissing;

  @override
  Widget build(BuildContext context) {
    final ticker = asset.ticker.trim().toUpperCase();
    final history = context.select<PortfolioBloc?, List<double>>((bloc) {
      if (asset.isCustomCurveAsset ||
          asset.assetClass == AssetClass.rendaFixa ||
          asset.assetClass == AssetClass.tesouro) {
        return const [];
      }
      final quotes = bloc?.state.liveQuotes;
      final quote = quotes?[ticker] ?? quotes?['$ticker.SA'];
      return quote?.sparkline ?? const [];
    });
    final values = history.length >= 2 ? history : asset.sparkline;
    if (hideMissing && values.length < 2) return const SizedBox.shrink();
    final chart = CntMicroSparkline(
      values: values,
      positive: values.length >= 2 && values.last >= values.first,
      width: width,
    );
    if (history.length < 2) return chart;
    return Tooltip(
      message: '$ticker · ${history.length} cotações diárias recentes',
      child: chart,
    );
  }
}
