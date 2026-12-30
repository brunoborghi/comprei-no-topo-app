import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_paths.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/asset_class_summary_service.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:equatable/equatable.dart';

/// O que abre Meus ativos: a frase da maior classe e o caminho da maior posição.
/// Os dois falam da carteira inteira, seja qual for o filtro.
final class AssetsOpening extends Equatable {
  const AssetsOpening({this.lead = CntReadout.none, this.topPosition});

  factory AssetsOpening.of(List<PortfolioAssetEntity> assets) {
    final classes = const AssetClassSummaryService().groupByClass(assets);
    final held = [
      for (final group in classes)
        if (group.hasValue && group.portfolioWeightPct > 0)
          (name: group.assetClass.label, weightPct: group.portfolioWeightPct),
    ];
    // Com outra classe sem preço, a carteira não está toda em uma só.
    final partial = held.length == 1 && classes.any((group) => !group.hasValue);
    return AssetsOpening(
      lead: partial ? CntReadout.none : positionsLead(held),
      topPosition: topPositionPath([
        for (final asset in assets)
          if (!asset.lacksValuation)
            (ticker: asset.ticker, weightPct: asset.weightPct),
      ]),
    );
  }

  final CntReadout lead;
  final CntPath? topPosition;

  @override
  List<Object?> get props => [lead, topPosition];
}
