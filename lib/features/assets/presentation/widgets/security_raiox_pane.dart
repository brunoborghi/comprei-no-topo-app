import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/navigation/cnt_insight_signals.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/contracts/reading.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/navigation/leave_to.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/copy/cnt_voice.dart';
import 'package:comprei_no_topo_app/core/copy/reading_reasons.dart';
import 'package:comprei_no_topo_app/core/copy/return_reasons.dart';
import 'package:comprei_no_topo_app/core/preferences/app_lens_preference.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/lens_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/presentation/settings_context.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_dividend_years.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_dividend_ladder.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_magic_number.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_valuation_strip.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/dividend_history.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_crossing.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/benchmark_months_cubit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/cvm_financials_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_price_view.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/purchase_reading_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_flow_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lens_switch.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_meter.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_range_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
import 'package:comprei_no_topo_app/core/widgets/charts/cnt_sparkline.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/load_security_profile.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/cvm_financials_section.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/fund_valuation.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/fii_insight_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/fii_insight_section.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/next_earnings_badge.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/options_section.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/ownership_section.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/position_summit.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/security_news_section.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/transaction_actions.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/fundamentals_readings.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_fundamentals.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/usecases/load_market_candles.dart';
import 'package:comprei_no_topo_app/features/portfolio/application/portfolio_actions.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/benchmark_history.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_reports.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/wealth_history.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_destinations.dart';
import 'package:comprei_no_topo_app/shared/portfolio/asset_insights.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_feed.dart';
import 'package:comprei_no_topo_app/shared/portfolio/portfolio_read_status.dart';
import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/assets_surfaces.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/options_bloc.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/ownership_bloc.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/purchase_reading_cubit.dart';
import '../bloc/security_profile_bloc.dart';
import '../bloc/ticker_fundamentals_cubit.dart';

part 'security_raiox_pane_layout.dart';
part 'security_raiox_pane_lead.dart';
part 'security_raiox_pane_valuation_editor.dart';
part 'security_raiox_pane_position.dart';
part 'security_raiox_pane_body.dart';
part 'security_raiox_pane_business.dart';
part 'security_raiox_pane_valuation.dart';
part 'security_raiox_pane_income.dart';
part 'security_raiox_pane_checklist.dart';

/// Supplied by the app so that the asset pane never owns the analyst BLoC.
typedef AssetAnalysisBuilder = Widget Function({
  required PortfolioAssetEntity asset,
});

/// Tudo sobre um ativo: preço, posição, análise, resultados e movimentações.
class SecurityRaioXPane extends StatefulWidget {
  const SecurityRaioXPane({
    super.key,
    required this.asset,
    this.showBackHeader = false,
    this.embedInDrawer = false,
    this.marketOnly = false,
    this.valuation = ScreenFactory.computeValuationUseCase,
    this.profile = ScreenFactory.loadSecurityProfile,
    this.fundamentals = ScreenFactory.loadTickerFundamentals,
    this.candles = ScreenFactory.loadMarketCandles,
    this.statements = ScreenFactory.cvmFinancialsBloc,
    this.benchmark = ScreenFactory.loadBenchmarkHistory,
    this.onAlert,
    this.onChart,
  });

  final ComputeValuationUseCase? Function() valuation;
  final LoadSecurityProfile? Function() profile;
  final LoadTickerFundamentals? Function() fundamentals;
  final LoadMarketCandles? Function() candles;
  final CvmFinancialsBloc Function() statements;
  final LoadBenchmarkHistory? Function() benchmark;
  final PortfolioAssetEntity asset;
  final bool showBackHeader;
  final bool embedInDrawer, marketOnly;
  final VoidCallback? onAlert, onChart;

  @override
  State<SecurityRaioXPane> createState() => _SecurityRaioXPaneState();
}

class _SecurityRaioXPaneState extends State<SecurityRaioXPane> {
  late final SecurityProfileBloc _bloc;
  late final _indicators = TickerFundamentalsCubit(widget.fundamentals());

  @override
  void initState() {
    super.initState();
    final settings = context.settingsNow;
    // Isolated previews have no network binding.
    _bloc = SecurityProfileBloc(
      widget.asset,
      widget.valuation() ??
          const ComputeValuationUseCase(SecurityValuationService()),
      widget.profile(),
      desiredDyPct: settings.desiredDyPct,
      grahamFactor: settings.grahamFactor,
    );
  }

  /// Desligados na plataforma, os fundamentos nem são pedidos.
  bool? _fundamentals;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = context.settings.fundamentalsEnabled;
    if (enabled == _fundamentals) return;
    _fundamentals = enabled;
    _loadIndicators();
  }

  void _loadIndicators() {
    final asset = widget.asset;
    unawaited(
      _indicators.load(
        _fundamentals! && asset.effectiveDisplayProfile.hasMultiples
            ? asset.ticker
            : null,
      ),
    );
  }

  void _retry() {
    _bloc.add(ProfileRequested(widget.asset));
    if (_indicators.state.failed) _loadIndicators();
  }

  @override
  void didUpdateWidget(covariant SecurityRaioXPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset.ticker != widget.asset.ticker) {
      _bloc.add(ProfileRequested(widget.asset));
      _loadIndicators();
    } else if (oldWidget.asset != widget.asset) {
      _bloc.add(PositionUpdated(widget.asset));
    }
  }

  /// A aba aberta, dita por [_RaioXTabs].
  final _tab = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _tab.dispose();
    _bloc.close();
    _indicators.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SecurityProfileBloc, SecurityProfileState>(
        bloc: _bloc,
        builder: (context, state) => state.asset.ticker == widget.asset.ticker
            ? BlocBuilder<TickerFundamentalsCubit, TickerFundamentalsState>(
                bloc: _indicators,
                builder: (context, indicators) =>
                    _buildPane(context, state, indicators),
              )
            : const SizedBox.shrink(),
      );
}

String _returnNote(PortfolioAssetEntity asset) => returnNote(
  missing: asset.observedReturn == null,
  estimated: asset.estimatedReturn,
  blocker: asset.profitabilityBlocker,
);
