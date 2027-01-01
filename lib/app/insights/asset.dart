import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:flutter/widgets.dart';

/// As peças da Bússola no Raio-X e no registro. Ainda não ligadas: nenhuma ocupa
/// espaço.
const assetInsights = AssetInsightBuilders(
  thesis: _thesis,
  earningsNote: _earningsNote,
  purchasePreview: _purchasePreview,
);

Widget? _thesis(BuildContext _, {required PortfolioAssetEntity asset}) => null;

Widget? _earningsNote(BuildContext _, {required PortfolioAssetEntity asset}) =>
    null;

Widget? _purchasePreview(
  BuildContext _, {
  required String ticker,
  required AssetClass assetClass,
  required double quantity,
  required double priceBrl,
}) => null;
