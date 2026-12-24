import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/di/injection.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/widgets/ai_asset_analysis_card.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/security_valuation_service.dart';
import 'package:comprei_no_topo_app/features/assets/domain/usecases/compute_valuation_usecase.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/cvm_financials_section.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/widgets/quick_composer_sheet.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/repositories/market_quotes_repository.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/position_reference.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_transaction_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/yield_curve_config.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _RaioXTab { valuation, indicadores, proventos }

/// Full Security Raio-X Pane aligned 1:1 with `SecurityRaioXPane` in `AtivosView.tsx`.
class SecurityRaioXPane extends StatefulWidget {
  const SecurityRaioXPane({
    super.key,
    required this.asset,
    this.showBackHeader = false,
    this.embedInDrawer = false,
    this.marketOnly = false,
    this.onAlert,
    this.onChart,
  });

  final PortfolioAssetEntity asset;
  final bool showBackHeader;
  final bool embedInDrawer, marketOnly;
  final VoidCallback? onAlert, onChart;

  @override
  State<SecurityRaioXPane> createState() => _SecurityRaioXPaneState();
}

class _SecurityRaioXPaneState extends State<SecurityRaioXPane> {
  _RaioXTab _subTab = _RaioXTab.valuation;
  int _desiredDyPct = 6;
  DynamicAssetProfileEntity? _marketProfile;
  bool _pending = false, _failed = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _loadMarketProfile();
  }

  @override
  void didUpdateWidget(covariant SecurityRaioXPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.asset.ticker != widget.asset.ticker) {
      _marketProfile = null;
      _loadMarketProfile();
    }
  }

  Future<void> _loadMarketProfile() async {
    if (!getIt.isRegistered<MarketQuotesRepository>()) return;
    final ticker = widget.asset.ticker;
    final generation = ++_generation;
    _pending = true;
    _failed = false;
    final result = await getIt<MarketQuotesRepository>().fetchAssetProfile(
      ticker,
    );
    if (!mounted || generation != _generation) return;
    setState(() {
      _pending = false;
      _failed = result.dataOrNull == null;
      _marketProfile = result.dataOrNull;
    });
  }

  double? get _resolvedPrice {
    if (!widget.asset.lacksValuation && widget.asset.currentPrice > 0) return widget.asset.currentPrice;
    final profilePrice = _marketProfile?.price;
    if (profilePrice != null && profilePrice > 0) return profilePrice;
    return null;
  }

  double? get _resolvedDy {
    final assetDy = widget.asset.dy12m;
    if (assetDy != null && assetDy > 0) return assetDy;
    final profileDy =
        _marketProfile?.dy12m ?? _marketProfile?.fundamentals.dividendYieldPct;
    if (profileDy != null && profileDy > 0) return profileDy;
    return null;
  }

  double? get _resolvedLpa {
    final lpa = _marketProfile?.fundamentals.lpa;
    if (lpa != null && lpa > 0) return lpa;
    return null;
  }

  double? get _resolvedVpa {
    final vpa = _marketProfile?.fundamentals.vpa;
    if (vpa != null && vpa > 0) return vpa;
    return null;
  }

  double? get _resolvedAvgDps5y {
    final series = _marketProfile?.annualDps5y ?? const <double>[];
    final positive = series.where((value) => value > 0).toList();
    if (positive.isEmpty) return null;
    return positive.reduce((a, b) => a + b) / positive.length;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final asset = widget.asset;
    final profile = asset.effectiveDisplayProfile;
    final classColor =
        CntColors.assetClassColors[asset.assetClass.label] ?? c.primary;
    final isFii = profile.isFii;

    final price = _resolvedPrice;
    final dy = _resolvedDy;
    final lpa = _resolvedLpa;
    final vpa = _resolvedVpa;
    final avgDps5y = _resolvedAvgDps5y;

    final valuation = profile.hasValuation && price != null
        ? getIt<ComputeValuationUseCase>()(
            currentPrice: price,
            lpa: lpa,
            vpa: vpa,
            avgDps5y: avgDps5y,
            desiredDyPct: _desiredDyPct.toDouble(),
          )
        : null;

    final privatePosition =
        !widget.marketOnly && context.watch<PrivacyCubit>().state;
    final checklist =
        !privatePosition &&
            !widget.marketOnly &&
            profile.hasScore &&
            valuation != null &&
            valuation.bazinMarginPct != null &&
            valuation.grahamMarginPct != null &&
            dy != null
        ? _buildChecklist(asset, valuation, dy)
        : null;
    final scoreColor = checklist == null
        ? c.textSecondary
        : checklist.score >= 82
        ? c.positive
        : checklist.score >= 62
        ? c.info
        : c.warning;

    final transactions = context
        .select<PortfolioBloc, List<PortfolioTransactionEntity>>(
          (b) => b.state.snapshot.transactions
              .where(
                (tx) =>
                    (tx.ticker ?? '').toUpperCase() ==
                    asset.ticker.toUpperCase(),
              )
              .toList(),
        );

    final availableTabs = <({_RaioXTab id, String label, int? count})>[
      if (profile.hasValuation)
        (
          id: _RaioXTab.valuation,
          label: widget.marketOnly ? 'Valuation' : 'Valuation, Checklist & IA',
          count: null,
        ),
      if (profile.hasMultiples)
        (
          id: _RaioXTab.indicadores,
          label: isFii ? 'Raio-X FII' : 'Múltiplos & DRE 5 Anos',
          count: null,
        ),
      (
        id: _RaioXTab.proventos,
        label: profile.hasDividends
            ? 'Proventos & Extrato'
            : 'Extrato de Movimentações',
        count: transactions.length,
      ),
    ];

    final effectiveSubTab = availableTabs.any((t) => t.id == _subTab)
        ? _subTab
        : availableTabs.first.id;
    final dailyChange = asset.dailyChangePct;
    final dailyPositive = dailyChange != null && dailyChange >= 0;
    final curveBadge = _formatCurveBadge(asset);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showBackHeader) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(LucideIcons.arrowLeft, size: 16),
              label: const Text('Voltar'),
            ),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: CntRadius.dialogs,
            border: Border.all(color: c.borderSubtle, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // HEADER
              Wrap(
                spacing: 16,
                runSpacing: 12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CntAssetMonogram(
                        ticker: asset.ticker,
                        brandCode: asset.brandCode,
                        accentColor: classColor,
                        size: 46,
                      ),
                      const SizedBox(width: 14),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 2,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  asset.ticker,
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                Text(
                                  [
                                    '·',
                                    asset.assetClass.label,
                                    if (asset.sector !=
                                            asset.assetClass.label &&
                                        asset.sector.isNotEmpty) ...[
                                      '·',
                                      asset.sector,
                                    ],
                                  ].join(' '),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              asset.name,
                              style: TextStyle(
                                fontSize: 13,
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (profile.hasUnitPrice)
                                  Text(
                                    price == null
                                        ? '—'
                                        : profile.isTreasury
                                        ? 'PU ${_formatNative(asset, price)}'
                                        : _formatNative(asset, price),
                                    style: CntTheme.monoNum(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                if (profile.hasDailyChange &&
                                    !widget.marketOnly &&
                                    dailyChange != null)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        dailyPositive
                                            ? LucideIcons.trendingUp
                                            : LucideIcons.trendingDown,
                                        size: 13,
                                        color: dailyPositive
                                            ? c.positive
                                            : c.negative,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        AppFormatters.percent(dailyChange),
                                        key: const Key(
                                          'raiox_header_daily_change',
                                        ),
                                        style: CntTheme.monoNum(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: dailyPositive
                                              ? c.positive
                                              : c.negative,
                                        ),
                                      ),
                                    ],
                                  ),
                                if (asset.currency == CurrencyCode.usd &&
                                    asset.fxRate > 0)
                                  Text(
                                    '· USD/BRL ${asset.fxRate.toStringAsFixed(2)}',
                                    style: CntTheme.monoNum(
                                      fontSize: 12,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                if (profile.isFixedIncome)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.primarySoft,
                                      borderRadius: CntRadius.controls,
                                      border: Border.all(
                                        color: c.primary.withValues(
                                          alpha: 0.35,
                                        ),
                                      ),
                                    ),
                                    child: Text(
                                      curveBadge,
                                      style: CntTheme.monoNum(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: c.primary,
                                      ),
                                    ),
                                  ),
                                if (profile.hasScore && checklist != null)
                                  Text(
                                    '· Score ${checklist.score}/100 (${checklist.label})',
                                    style: CntTheme.monoNum(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: scoreColor,
                                    ),
                                  ),
                                if (profile.hasDividends && asset.dy12m != null)
                                  Text(
                                    '· DY 12m: ${CntFormat.percent(asset.dy12m!, decimals: 2)}',
                                    style: CntTheme.monoNum(
                                      fontSize: 12,
                                      color: c.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (profile.isFixedIncome || profile.isTreasury)
                        OutlinedButton.icon(
                          key: const Key('configure_valuation_button'),
                          onPressed: () => _openValuationEditor(context, asset),
                          icon: const Icon(
                            LucideIcons.slidersHorizontal,
                            size: 15,
                          ),
                          label: Text(
                            profile.isFixedIncome
                                ? 'Configurar Curva'
                                : 'Curva / Saldo',
                          ),
                        ),
                      if (profile.hasLiveChart)
                        OutlinedButton.icon(
                          onPressed:
                              widget.onChart ??
                              () {
                                CntHaptics.light();
                                context.go(
                                  '${AppDestination.mercado.path}?symbol=${Uri.encodeComponent(asset.ticker)}',
                                );
                              },
                          icon: const Icon(
                            LucideIcons.chartCandlestick,
                            size: 15,
                          ),
                          label: const Text('Gráfico ao Vivo'),
                        ),
                      if (profile.hasUnitPrice)
                        OutlinedButton.icon(
                          onPressed:
                              widget.onAlert ??
                              () {
                                CntHaptics.light();
                                context.go(
                                  '${AppDestination.explorar.path}?tab=alertas&ticker=${Uri.encodeComponent(asset.ticker)}',
                                );
                              },
                          icon: const Icon(LucideIcons.bell, size: 15),
                          label: const Text('Alerta'),
                        ),
                      FilledButton.icon(
                        onPressed: () => QuickComposerSheet.show(
                          context,
                          initialTicker: asset.ticker,
                          initialAssetClass: asset.assetClass,
                        ),
                        icon: const Icon(LucideIcons.plus, size: 15),
                        label: const Text('Lançar'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // OWNED POSITION STRIP
              if (!widget.marketOnly && asset.pricing != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    asset.pricingLabel,
                    style: context.cntText.label.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
              if (privatePosition)
                const CntNotice(
                  type: CntNoticeType.info,
                  message:
                      'Posição e resultados ocultos pelo modo de privacidade.',
                )
              else if (!widget.marketOnly && asset.hasPricingGap)
                CntNotice(
                  type: CntNoticeType.info,
                  message: [
                    'Quantidade: ${asset.quantity}',
                    if (asset.referenceBrl case final value?)
                      asset.lacksValuation
                          ? 'Custo: ${AppFormatters.brl(value)}'
                          : 'Saldo: ${AppFormatters.brl(value)}',
                    if (asset.profitabilityPct case final result?)
                      'Rentabilidade: ${AppFormatters.percent(result)}',
                  ].join(' · '),
                )
              else if (!widget.marketOnly)
                _buildOwnedPositionStrip(context, asset)
              else
                Text(
                  'Consulta de mercado · Sem posição na carteira',
                  style: context.cntText.label.copyWith(color: c.textSecondary),
                ),
              const SizedBox(height: 18),

              // SUB-TABS
              CntUnderlineTabs<_RaioXTab>(
                selected: effectiveSubTab,
                onChanged: (tab) => setState(() => _subTab = tab),
                items: availableTabs,
                wrap: true,
              ),
              const SizedBox(height: 18),

              if (_failed)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    const Text('Não foi possível atualizar o perfil.'),
                    TextButton(
                      onPressed: () {
                        _loadMarketProfile();
                        setState(() {});
                      },
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              if (effectiveSubTab == _RaioXTab.valuation &&
                  (_pending ||
                      (valuation != null &&
                          (checklist != null ||
                              (widget.marketOnly || privatePosition) &&
                                  (avgDps5y != null ||
                                      (lpa != null && vpa != null))))))
                _buildValuationTab(
                  context,
                  asset: asset,
                  valuation: valuation,
                  checklist: checklist,
                  isFii: isFii,
                  price: price,
                  vpa: vpa,
                  avgDps5y: avgDps5y,
                )
              else if (effectiveSubTab == _RaioXTab.valuation &&
                  profile.hasValuation)
                Text(
                  'Valuation indisponível: faltam preço, LPA, VPA ou DPA reais.',
                  style: TextStyle(fontSize: 13, color: c.textSecondary),
                )
              else if (effectiveSubTab == _RaioXTab.indicadores &&
                  profile.hasMultiples)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildIndicadoresTab(context, asset, isFii: isFii),
                    const SizedBox(height: 16),
                    if (profile.profileKind == 'equities_br')
                      CvmFinancialsSection(ticker: asset.ticker),
                  ],
                )
              else if (privatePosition)
                const CntNotice(
                  type: CntNoticeType.info,
                  message: 'Histórico oculto pelo modo de privacidade.',
                )
              else
                _buildProventosTab(
                  context,
                  asset: asset,
                  transactions: transactions,
                  showDividendChart: profile.hasDividends,
                ),
            ],
          ),
        ),
      ],
    );

    if (widget.embedInDrawer) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: content,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: content,
    );
  }

  Future<void> _openValuationEditor(
    BuildContext context,
    PortfolioAssetEntity asset,
  ) async {
    final c = context.cnt;
    final t = context.cntText;
    final bloc = context.read<PortfolioBloc>();

    var selectedCurve = asset.yieldCurve?.curveType ?? YieldCurveType.pctCdi;
    final rateCtrl = TextEditingController(
      text: asset.yieldCurve != null
          ? asset.yieldCurve!.rateValue.toStringAsFixed(2).replaceAll('.', ',')
          : '',
    );
    final balanceCtrl = TextEditingController(
      text: asset.manualBalanceBrl != null
          ? asset.manualBalanceBrl!.toStringAsFixed(2).replaceAll('.', ',')
          : '',
    );

    await showCntRightDrawer<void>(
      context: context,
      title: 'Curva / Saldo · ${asset.ticker}',
      useRootNavigator: false,
      body: StatefulBuilder(
        builder: (sheetCtx, setModalState) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Configure a curva anual contratada ou informe o saldo atual real (útil para Previdência e Renda Fixa).',
                style: t.micro.copyWith(color: c.textSecondary),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final ct in YieldCurveType.values)
                    CntPressable(
                      borderRadius: CntRadius.panels,
                      onTap: () => setModalState(() => selectedCurve = ct),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selectedCurve == ct
                              ? c.primarySoft
                              : c.surface,
                          borderRadius: CntRadius.panels,
                          border: Border.all(
                            color: selectedCurve == ct
                                ? c.primary
                                : c.borderSubtle,
                          ),
                        ),
                        child: Text(
                          ct.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selectedCurve == ct
                                ? c.primary
                                : c.textSecondary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Taxa da curva (ex.: 100 para 100% CDI ou 12,5)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: balanceCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Saldo atual manual em R\$ (opcional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final parsedRate = double.tryParse(
                    rateCtrl.text
                        .trim()
                        .replaceAll('.', '')
                        .replaceAll(',', '.'),
                  );
                  final parsedBal = double.tryParse(
                    balanceCtrl.text
                        .trim()
                        .replaceAll('.', '')
                        .replaceAll(',', '.'),
                  );
                  if ((balanceCtrl.text.trim().isNotEmpty &&
                          (parsedBal == null ||
                              !parsedBal.isFinite ||
                              parsedBal < 0)) ||
                      (rateCtrl.text.trim().isNotEmpty &&
                          (parsedRate == null ||
                              !parsedRate.isFinite ||
                              parsedRate < 0))) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Revise o saldo e a taxa antes de salvar.',
                        ),
                      ),
                    );
                    return;
                  }
                  final hasManualBal = parsedBal != null;
                  bloc.add(
                    PortfolioAssetValuationUpdated(
                      ticker: asset.ticker,
                      manualBalanceBrl: hasManualBal ? parsedBal : null,
                      clearManualBalance: !hasManualBal,
                      yieldCurve:
                          parsedRate != null &&
                              parsedRate >= 0 &&
                              !asset.effectiveDisplayProfile.isTreasury
                          ? YieldCurveConfig(
                              curveType: selectedCurve,
                              rateValue: parsedRate,
                            )
                          : null,
                    ),
                  );
                  Navigator.of(sheetCtx).pop();
                },
                icon: const Icon(LucideIcons.check, size: 16),
                label: const Text('Salvar e Recalcular'),
              ),
            ],
          );
        },
      ),
    );

    rateCtrl.dispose();
    balanceCtrl.dispose();
  }

  String _formatNative(PortfolioAssetEntity asset, double value) =>
      asset.currency == CurrencyCode.usd
      ? AppFormatters.usd(value)
      : AppFormatters.brl(value);

  String _formatCurveBadge(PortfolioAssetEntity asset) {
    final curve = asset.yieldCurve;
    if (curve == null) {
      return asset.manualBalanceBrl != null
          ? 'Saldo manual'
          : 'Sem curva configurada';
    }
    final rateStr = curve.rateValue
        .toStringAsFixed(
          curve.rateValue == curve.rateValue.roundToDouble() ? 0 : 2,
        )
        .replaceAll('.', ',');
    return switch (curve.curveType) {
      YieldCurveType.pctCdi => '$rateStr% CDI',
      YieldCurveType.cdiPlus => 'CDI + $rateStr%',
      YieldCurveType.ipcaPlus => 'IPCA + $rateStr%',
      YieldCurveType.prefixado => '$rateStr% a.a.',
    };
  }

  Widget _buildOwnedPositionStrip(
    BuildContext context,
    PortfolioAssetEntity asset,
  ) {
    final c = context.cnt;
    final profile = asset.effectiveDisplayProfile;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.elevated.withValues(alpha: 0.52),
        borderRadius: CntRadius.cards,
        border: Border.all(color: c.borderSubtle, width: 1),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth >= 560 ? 4 : 2;
          final cells = profile.isFixedIncome
              ? _buildFixedIncomeStripCells(context, asset)
              : profile.isTreasury
              ? _buildTreasuryStripCells(context, asset, cols: cols)
              : _buildListedStripCells(context, asset, cols: cols);

          if (cols == 4) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < cells.length; i++) ...[
                  Expanded(child: cells[i]),
                  if (i < cells.length - 1) const SizedBox(width: 14),
                ],
              ],
            );
          }

          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cells[0]),
                  const SizedBox(width: 12),
                  Expanded(child: cells[1]),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cells[2]),
                  const SizedBox(width: 12),
                  Expanded(child: cells[3]),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildFixedIncomeStripCells(
    BuildContext context,
    PortfolioAssetEntity asset,
  ) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final grossProfit = asset.grossProfitBrl ?? asset.profitBrl;
    final grossProfitPct = asset.grossProfitPct ?? asset.profitPct;
    final netBalance = asset.netBalanceBrl ?? asset.balanceBrl;
    final netProfit = asset.netProfitBrl ?? grossProfit;
    final netProfitPct = asset.netProfitPct ?? grossProfitPct;
    final irRate = asset.estimatedIrRatePct;
    final irLabel = irRate == null
        ? 'Estimado'
        : irRate <= 0
        ? 'Isento de IR'
        : 'IR est. ${irRate.toStringAsFixed(1).replaceAll('.', ',')}%';

    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saldo bruto',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          CntMaskedValue(
            AppFormatters.brl(asset.balanceBrl),
            style: CntTheme.monoNum(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Peso ${isMasked ? '•••%' : CntFormat.percent(asset.weightPct, decimals: 1)} · Líq. ${isMasked ? 'R\$ •••' : AppFormatters.brl(netBalance)}',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Valor aplicado',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          CntMaskedValue(
            AppFormatters.brl(asset.investedBrl),
            style: CntTheme.monoNum(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _formatCurveBadge(asset),
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rentabilidade (TWR)',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            (asset.missingObservedReturn
                ? '—'
                : AppFormatters.percent(asset.effectiveProfitabilityPct)),
            key: const Key('raiox_twr_profitability'),
            style: CntTheme.monoNum(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: asset.effectiveProfitabilityPct >= 0
                  ? c.positive
                  : c.negative,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Var. ${AppFormatters.percent(grossProfitPct)} · ${AppFormatters.brl(grossProfit)}',
            style: CntTheme.monoNum(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: grossProfit >= 0 ? c.positive : c.negative,
            ),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rendimento líquido',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          CntMaskedValue(
            AppFormatters.brl(netProfit),
            style: CntTheme.monoNum(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: netProfit >= 0 ? c.positive : c.negative,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${AppFormatters.percent(netProfitPct)} · $irLabel',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildTreasuryStripCells(
    BuildContext context,
    PortfolioAssetEntity asset, {
    required int cols,
  }) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final grossProfit = asset.grossProfitBrl ?? asset.profitBrl;
    final grossProfitPct = asset.grossProfitPct ?? asset.profitPct;
    final netBalance = asset.netBalanceBrl ?? asset.balanceBrl;
    final netProfit = asset.netProfitBrl ?? grossProfit;
    final irRate = asset.estimatedIrRatePct;
    final irLabel = irRate != null && irRate > 0
        ? 'IR est. ${irRate.toStringAsFixed(1).replaceAll('.', ',')}%'
        : 'Estimado';

    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Saldo bruto',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          CntMaskedValue(
            AppFormatters.brl(asset.balanceBrl),
            style: CntTheme.monoNum(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Peso ${isMasked ? '•••%' : CntFormat.percent(asset.weightPct, decimals: 1)} · Cotas ${isMasked ? '•••' : asset.quantity.toStringAsFixed(2)}',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PU médio vs Atual',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          if (cols == 2) ...[
            Text(
              'PU Médio ${AppFormatters.brl(asset.avgPrice)}',
              style: CntTheme.monoNum(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
            Text(
              'PU Atual ${AppFormatters.brl(asset.currentPrice)}',
              style: CntTheme.monoNum(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
          ] else
            Text(
              '${AppFormatters.brl(asset.avgPrice)} → ${AppFormatters.brl(asset.currentPrice)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CntTheme.monoNum(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
          const SizedBox(height: 2),
          Text(
            'Líq. est. ${AppFormatters.brl(netBalance)}',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rentabilidade (TWR)',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            (asset.missingObservedReturn
                ? '—'
                : AppFormatters.percent(asset.effectiveProfitabilityPct)),
            key: const Key('raiox_twr_profitability'),
            style: CntTheme.monoNum(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: asset.effectiveProfitabilityPct >= 0
                  ? c.positive
                  : c.negative,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Var. ${AppFormatters.percent(grossProfitPct)} · ${AppFormatters.brl(grossProfit)}',
            style: CntTheme.monoNum(
              fontSize: 12,
              color: grossProfit >= 0 ? c.positive : c.negative,
            ),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Valor aplicado',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          CntMaskedValue(
            AppFormatters.brl(asset.investedBrl),
            style: CntTheme.monoNum(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Líq. ${AppFormatters.brl(netProfit)} · $irLabel',
            style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildListedStripCells(
    BuildContext context,
    PortfolioAssetEntity asset, {
    required int cols,
  }) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);
    final profile = asset.effectiveDisplayProfile;
    final isUsd = asset.currency == CurrencyCode.usd;

    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Posição na carteira',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          CntMaskedValue(
            AppFormatters.brl(asset.balanceBrl),
            style: CntTheme.monoNum(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          if (isUsd && asset.balanceNative != null) ...[
            const SizedBox(height: 1),
            CntMaskedValue(
              AppFormatters.usd(asset.balanceNative!),
              style: CntTheme.monoNum(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: c.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Peso ${isMasked ? '•••%' : CntFormat.percent(asset.weightPct, decimals: 1)} · Qtd. ',
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
              CntMaskedValue(
                asset.quantity.toStringAsFixed(
                  asset.quantity == asset.quantity.roundToDouble() ? 0 : 2,
                ),
                placeholder: '•••',
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
            ],
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preço médio vs Atual',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          if (cols == 2) ...[
            Text(
              'PM ${_formatNative(asset, asset.avgPrice)}',
              key: const Key('raiox_pm_value'),
              style: CntTheme.monoNum(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: c.textSecondary,
              ),
            ),
            Text(
              'Atual ${_formatNative(asset, asset.currentPrice)}',
              key: const Key('raiox_atual_value'),
              style: CntTheme.monoNum(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
          ] else
            Text(
              '${_formatNative(asset, asset.avgPrice)} → ${_formatNative(asset, asset.currentPrice)}',
              key: const Key('raiox_pm_atual_inline'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CntTheme.monoNum(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
              ),
            ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Variação · Rentabilidade',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            'Var. ${AppFormatters.percent(asset.effectiveVariationPct)}',
            style: CntTheme.monoNum(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: asset.effectiveVariationPct >= 0 ? c.positive : c.negative,
            ),
          ),
          const SizedBox(height: 2),
          CntMaskedValue(
            'Rent. ${(asset.missingObservedReturn ? '—' : AppFormatters.percent(asset.effectiveProfitabilityPct))}',
            key: const Key('raiox_twr_profitability'),
            placeholder: 'Rent. •••',
            style: CntTheme.monoNum(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: asset.effectiveProfitabilityPct >= 0
                  ? c.positive
                  : c.negative,
            ),
          ),
        ],
      ),
      if (profile.hasDividends)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Yield on Cost (YoC)',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              asset.yoc12m != null
                  ? CntFormat.percent(asset.yoc12m!, decimals: 2)
                  : 'N/D',
              style: CntTheme.monoNum(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Text(
                  'Custo: ',
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
                Flexible(
                  child: CntMaskedValue(
                    AppFormatters.brl(asset.investedBrl),
                    placeholder: 'R\$ •••',
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        )
      else
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Custo total',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
            const SizedBox(height: 4),
            CntMaskedValue(
              AppFormatters.brl(asset.investedBrl),
              placeholder: 'R\$ •••',
              style: CntTheme.monoNum(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            if (isUsd && asset.investedNative != null) ...[
              const SizedBox(height: 2),
              CntMaskedValue(
                AppFormatters.usd(asset.investedNative!),
                style: CntTheme.monoNum(fontSize: 12, color: c.textSecondary),
              ),
            ],
          ],
        ),
    ];
  }

  Widget _buildValuationTab(
    BuildContext context, {
    required PortfolioAssetEntity asset,
    required SecurityValuationResult? valuation,
    required _ChecklistResult? checklist,
    required bool isFii,
    required double? price,
    required double? vpa,
    required double? avgDps5y,
  }) {
    final c = context.cnt;
    final isMasked = context.select<PrivacyCubit, bool>((c) => c.state);

    final bazinPrice = valuation?.bazinPrice;
    final grahamPrice = valuation?.grahamPrice;
    final bazinMargin = valuation?.bazinMarginPct;
    final grahamMargin = valuation?.grahamMarginPct;
    final bazinCard = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.elevated.withValues(alpha: 0.35),
        borderRadius: CntRadius.cards,
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Preço Teto — Método Décio Bazin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'DPA 5a (${avgDps5y != null ? AppFormatters.brl(avgDps5y) : '—'}) ÷ DY desejado',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: CntRadius.controls,
                  border: Border.all(color: c.borderSubtle),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final dy in const [6, 7, 8, 10])
                      CntPressable(
                        borderRadius: BorderRadius.circular(6),
                        haptic: CntHapticLevel.selection,
                        onTap: () => setState(() => _desiredDyPct = dy),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _desiredDyPct == dy
                                ? c.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$dy%',
                            style: CntTheme.monoNum(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _desiredDyPct == dy
                                  ? Colors.white
                                  : c.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_pending && bazinPrice == null)
            const CntAreaSkeleton.custom(
              label: 'Carregando preço teto',
              child: CntBone(.65, 24),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  bazinPrice != null ? AppFormatters.brl(bazinPrice) : '—',
                  style: CntTheme.monoNum(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                if (bazinMargin != null)
                  Text(
                    bazinMargin > 0
                        ? 'Margem ${CntFormat.percent(bazinMargin, decimals: 1, showPlusSign: true)} (Abaixo do teto)'
                        : '${CntFormat.percent(bazinMargin, decimals: 1)} (Acima do teto)',
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: bazinMargin > 0 ? c.positive : c.warning,
                    ),
                  )
                else
                  Text(
                    'Sem histórico DPA',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
              ],
            ),
        ],
      ),
    );

    final grahamCard = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.elevated.withValues(alpha: 0.35),
        borderRadius: CntRadius.cards,
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFii
                ? 'Valor Patrimonial (P/VP Justo 1,00)'
                : 'Valor Intrínseco — Benjamin Graham',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            isFii && vpa != null && price != null
                ? 'VP/cota ${AppFormatters.brl(vpa)} · P/VP ${CntFormat.decimal(price / vpa, decimals: 2)}'
                : '√(22,5 × LPA × VPA)',
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 12),
          if (_pending && (isFii ? vpa : grahamPrice) == null)
            const CntAreaSkeleton.custom(
              label: 'Carregando valor justo',
              child: CntBone(.65, 24),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  isFii && vpa != null
                      ? AppFormatters.brl(vpa)
                      : grahamPrice != null
                      ? AppFormatters.brl(grahamPrice)
                      : '—',
                  style: CntTheme.monoNum(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                if (grahamMargin != null)
                  Text(
                    grahamMargin > 0
                        ? 'Margem ${CntFormat.percent(grahamMargin, decimals: 1, showPlusSign: true)}'
                        : '${CntFormat.percent(grahamMargin, decimals: 1)} sobre valor justo',
                    style: CntTheme.monoNum(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: grahamMargin > 0 ? c.positive : c.warning,
                    ),
                  )
                else
                  Text(
                    'Não aplicável',
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
              ],
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 600) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: bazinCard),
                  const SizedBox(width: 14),
                  Expanded(child: grahamCard),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [bazinCard, const SizedBox(height: 12), grahamCard],
            );
          },
        ),
        const SizedBox(height: 20),

        if (checklist != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Checklist Fundamentalista Automático',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      '${checklist.passed} de ${checklist.items.length} critérios aprovados',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              Text(
                '${checklist.score}/100',
                style: CntTheme.monoNum(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: checklist.score >= 82
                      ? c.positive
                      : checklist.score >= 62
                      ? c.info
                      : c.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: CntRadius.cards,
              border: Border.all(color: c.borderSubtle),
            ),
            child: Column(
              children: [
                for (var i = 0; i < checklist.items.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          checklist.items[i].passed
                              ? LucideIcons.circleCheck
                              : LucideIcons.circleX,
                          size: 16,
                          color: checklist.items[i].passed
                              ? c.positive
                              : c.warning,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            checklist.items[i].label,
                            style: TextStyle(
                              fontSize: 12,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          isMasked &&
                                  (checklist.items[i].label.startsWith(
                                        'Rentabilidade',
                                      ) ||
                                      checklist.items[i].label.startsWith(
                                        'Concentração',
                                      ))
                              ? '•••'
                              : checklist.items[i].metric,
                          style: CntTheme.monoNum(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (i < checklist.items.length - 1)
                    Divider(height: 1, color: c.borderSubtle),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          AiAssetAnalysisCard(asset: asset),
        ],
      ],
    );
  }

  Widget _buildIndicadoresTab(
    BuildContext context,
    PortfolioAssetEntity asset, {
    required bool isFii,
  }) {
    final c = context.cnt;
    final fundamentals = _marketProfile?.fundamentals;
    final dy = _resolvedDy;

    String multipleOrDash(double? value, {int decimals = 2}) {
      if (value == null || !value.isFinite) return '—';
      return CntFormat.multiple(value, decimals: decimals);
    }

    String percentOrDash(double? value) {
      if (value == null) return '—';
      return CntFormat.percent(value, decimals: 1);
    }

    final multiples = [
      (
        label: 'P/L',
        value: isFii ? '—' : multipleOrDash(fundamentals?.pl, decimals: 1),
      ),
      (label: 'P/VP', value: multipleOrDash(fundamentals?.pvp)),
      (label: 'ROE', value: percentOrDash(fundamentals?.roePct)),
      if (fundamentals?.sessionVolumeUnits != null)
        (
          label: 'Volume da sessão (un.)',
          value: CntFormat.decimal(
            fundamentals!.sessionVolumeUnits!,
            decimals: 0,
          ),
        ),

      (
        label: 'DY 12m',
        value: dy == null ? '—' : CntFormat.percent(dy, decimals: 2),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (asset.yieldCurve != null) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: CntRadius.cards,
              border: Border.all(color: c.primary.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.landmark, size: 18, color: c.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Curva de Juros Anualizada (Produto Customizado)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${asset.yieldCurve!.curveType.label} · ${asset.yieldCurve!.rateValue.toStringAsFixed(2)}%',
                        style: CntTheme.monoNum(
                          fontSize: 12,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final m in multiples)
                Container(
                  width: box.maxWidth < 250
                      ? box.maxWidth
                      : (box.maxWidth - 10) / 2,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.elevated.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.label,
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                      const SizedBox(height: 5),
                      if (_pending && m.value == '—')
                        CntAreaSkeleton.custom(
                          label: 'Carregando ${m.label}',
                          child: const CntBone(.6, 19),
                        )
                      else
                        Text(
                          m.value,
                          style: CntTheme.monoNum(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (!isFii) ...[
          const SizedBox(height: 20),
          Text(
            'DRE 5 Anos — Receita vs Lucro Líquido (R\$ bi)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (_pending)
            const CntBone(.8, 14)
          else
            Text(
              'Sem série de DRE neste perfil. Os demonstrativos CVM aparecem abaixo quando existirem.',
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            ),
        ],
      ],
    );
  }

  Widget _buildProventosTab(
    BuildContext context, {
    required PortfolioAssetEntity asset,
    required List<PortfolioTransactionEntity> transactions,
    bool showDividendChart = true,
  }) {
    final c = context.cnt;
    final dpsSeries = _marketProfile?.annualDps5y ?? const <double>[];
    final dpsBars = [
      for (var i = 0; i < dpsSeries.length; i++)
        FundamentalBarItem(
          label: '${DateTime.now().year - dpsSeries.length + i + 1}',
          primaryValue: dpsSeries[i],
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showDividendChart) ...[
          Text(
            'Histórico de Proventos por Ação/Cota (DPA 5 Anos)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (_pending && dpsBars.isEmpty)
            const CntAreaSkeleton.custom(
              label: 'Carregando histórico de proventos',
              child: CntBone(1, 190),
            )
          else if (dpsBars.isEmpty)
            Text(
              'Histórico de proventos indisponível.',
              style: TextStyle(fontSize: 13, color: c.textSecondary),
            )
          else
            CntFundamentalsBarChart(
              data: dpsBars,
              primaryLabel: 'DPA (R\$)',
              height: 190,
            ),
          const SizedBox(height: 20),
        ],
        Text(
          'Movimentações em ${asset.ticker} (${transactions.length})',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        if (transactions.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: c.elevated.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Nenhum lançamento registrado para ${asset.ticker}.',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.borderSubtle),
            ),
            child: CntPagedList<PortfolioTransactionEntity>(
              items: transactions,
              filterKey: asset.ticker,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, tx, index) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${tx.type.label} · ${CntFormat.dateBr(tx.date)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.textPrimary,
                                  ),
                                ),
                                if (tx.notes.isNotEmpty)
                                  Text(
                                    tx.notes,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: c.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          CntMaskedValue(
                            AppFormatters.brl(tx.totalBrl),
                            placeholder: 'R\$ •••',
                            style: CntTheme.monoNum(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tx.type.isIncome
                                  ? c.positive
                                  : c.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (index < transactions.length - 1)
                      Divider(height: 1, color: c.borderSubtle),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}

class _ChecklistItem {
  const _ChecklistItem({
    required this.label,
    required this.metric,
    required this.passed,
  });

  final String label;
  final String metric;
  final bool passed;
}

class _ChecklistResult {
  const _ChecklistResult({
    required this.score,
    required this.label,
    required this.passed,
    required this.items,
  });

  final int score;
  final String label;
  final int passed;
  final List<_ChecklistItem> items;
}

_ChecklistResult _buildChecklist(
  PortfolioAssetEntity asset,
  SecurityValuationResult valuation,
  double dy,
) {
  final items = <_ChecklistItem>[
    _ChecklistItem(
      label: 'Dividend Yield 12m >= 5%',
      metric: CntFormat.percent(dy, decimals: 1),
      passed: dy >= 5.0,
    ),
    _ChecklistItem(
      label: 'Margem de segurança Bazin positiva',
      metric: valuation.bazinMarginPct != null
          ? AppFormatters.percent(valuation.bazinMarginPct!)
          : '—',
      passed: (valuation.bazinMarginPct ?? 0) > 0,
    ),
    _ChecklistItem(
      label: 'Preço abaixo do valor intrínseco Graham',
      metric: valuation.grahamMarginPct != null
          ? AppFormatters.percent(valuation.grahamMarginPct!)
          : '—',
      passed: (valuation.grahamMarginPct ?? 0) > 0,
    ),
    _ChecklistItem(
      label: 'Rentabilidade acumulada positiva',
      metric: AppFormatters.percent(asset.profitPct),
      passed: asset.profitPct >= 0,
    ),
    _ChecklistItem(
      label: 'Concentração controlada (peso <= 15%)',
      metric: CntFormat.percent(asset.weightPct, decimals: 1),
      passed: asset.weightPct <= 15.0,
    ),
  ];

  final passed = items.where((i) => i.passed).length;
  final score = ((passed / items.length) * 100).round().clamp(45, 96);
  final label = score >= 82
      ? 'Sólido'
      : score >= 62
      ? 'Equilibrado'
      : 'Atenção';
  return _ChecklistResult(
    score: score,
    label: label,
    passed: passed,
    items: items,
  );
}
