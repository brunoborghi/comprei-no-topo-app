import 'dart:async';

import 'package:comprei_no_topo_app/app/journey_narration.dart';
import 'package:comprei_no_topo_app/core/contracts/journey_digest.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/a11y_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/ai_analyst_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_market_briefing_card.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/open_portfolio_position.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_trades.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/market_intelligence_entities.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/market_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// As ações do Mercado e a narração da Travessia, que passa do cartão do
/// boletim à página sem que uma funcionalidade conheça a outra.
class AppMarketActions extends StatefulWidget {
  const AppMarketActions({
    super.key,
    required this.child,
    this.now = DateTime.now,
  });

  final Widget child;
  final DateTime Function() now;

  @override
  State<AppMarketActions> createState() => _AppMarketActionsState();
}

class _AppMarketActionsState extends State<AppMarketActions> {
  late final _narration = JourneyNarration(
    context.read<PortfolioFeed?>(),
    now: widget.now,
  );

  @override
  void initState() {
    super.initState();
    // Acompanha a sessão desde já, e não só a partir do primeiro boletim.
    _narration;
  }

  @override
  void dispose() {
    _narration.close();
    super.dispose();
  }

  Widget _briefing({
    required List<String> headlines,
    required List<FocusIndicatorEntity> focusIndicators,
  }) => _BriefingCard(
    headlines: headlines,
    focusIndicators: focusIndicators,
    narrator: (sentTickers) => _narration.begin(
      sentTickers,
      playful: context.read<A11yCubit?>()?.state.playfulTone ?? false,
    ),
  );

  static Future<void> _openDetails(
    BuildContext context, {
    required String ticker,
    PortfolioAssetEntity? position,
    double? price,
  }) => openPortfolioPosition(
    context,
    position ?? marketReferenceAsset(ticker, price: price),
  );

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _narration,
    child: MarketActions(
      compose: QuickComposerSheet.show,
      openDetails: _openDetails,
      briefing: _briefing,
      trades: PositionTrades.new,
      child: widget.child,
    ),
  );
}

/// O cartão do resumo do dia, que conta à página qual manchete está à vista. A
/// página do Panorama abre com ela sem conhecer a funcionalidade de IA.
class _BriefingCard extends StatefulWidget {
  const _BriefingCard({
    required this.headlines,
    required this.focusIndicators,
    required this.narrator,
  });

  final List<String> headlines;
  final List<FocusIndicatorEntity> focusIndicators;
  final JourneyNarrator narrator;

  @override
  State<_BriefingCard> createState() => _BriefingCardState();
}

class _BriefingCardState extends State<_BriefingCard> {
  StreamSubscription<void>? _changes;
  String? _headline;

  /// O cartão pede outro bloc quando a carteira ou as manchetes mudam, e o
  /// resumo do anterior sai da tela.
  AiAnalystBloc _analyst() {
    unawaited(_changes?.cancel());
    final analyst = ScreenFactory.aiAnalystBloc();
    _changes = analyst.stream.listen(
      (state) => _tell(state.briefing?.headline),
    );
    // Chamado durante a construção: a página só pode mudar depois dela.
    scheduleMicrotask(() => _tell(analyst.state.briefing?.headline));
    return analyst;
  }

  void _tell(String? headline) {
    if (!mounted || headline == _headline) return;
    _headline = headline;
    BriefingHeadlineChanged(headline).dispatch(context);
  }

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Desligada a IA, a manchete dela também sai da página.
    if (!context.settings.aiEnabled && _headline != null) {
      scheduleMicrotask(() => _tell(null));
    }
    return AiMarketBriefingCard(
      headlines: widget.headlines,
      focusIndicators: widget.focusIndicators,
      narrator: widget.narrator,
      analyst: _analyst,
      headlineShown: false,
    );
  }
}
