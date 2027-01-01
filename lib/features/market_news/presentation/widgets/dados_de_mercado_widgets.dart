import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/investor_flow_insights.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_series_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/market_news_surfaces.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/panorama_blocks.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/panorama_split.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

part 'bcb_macro_section.dart';
part 'treasury_flow_tab.dart';

String formatMarketSourceLabel(String source) {
  return switch (source) {
    'mixed' => 'Fontes por série',
    'b3_bdi' => 'B3 · Boletim Diário do Mercado',
    'b3_di1' => 'B3 · Contratos de DI',
    'unavailable' => 'Indisponível',
    'tesouro_transparente' => 'Tesouro Transparente',
    'brapi' => 'BRAPI',
    'dump' => 'Cópia local',
    'dadosdemercado_api' => 'Dados de Mercado',
    'bcb_public' => 'Banco Central e Tesouro Nacional',
    'reference' => 'Série de referência local',
    _ => source.trim().isEmpty ? 'Fonte não informada' : source,
  };
}

/// Dia e hora da última leitura, para o aviso de dado antigo. Nulo quando a
/// fonte não informa.
String? marketReadAt(String updatedAt) =>
    DateTime.tryParse(updatedAt.trim()) == null
    ? null
    : CntFormat.dateTimeBr(updatedAt);

/// Fonte, data e cobertura no topo de uma seção. Em vez do `subtitle` do card,
/// que não tem limite de largura, para no limite de leitura.
class MarketSourceLine extends StatelessWidget {
  const MarketSourceLine(this.text, {super.key, this.child});
  final String text;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: context.cntDensity.titleGap,
    children: [
      CntReadingWidth(child: Text(text, style: context.cntText.caption)),
      ?child,
    ],
  );
}
