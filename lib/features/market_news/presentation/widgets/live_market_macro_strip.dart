import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/quote_status_text.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Isolated macro strip. Price flashes stay inside this widget so the chart
/// does not rebuild when a quote ticks.
class LiveMarketMacroStrip extends StatelessWidget {
  const LiveMarketMacroStrip({
    super.key,
    required this.isMobile,
    required this.onSelectSymbol,
    this.onPickerVisibilityChanged,
    this.search,
    this.selectedSymbol = '',
  });

  final String selectedSymbol;
  final bool isMobile;
  final ValueChanged<String> onSelectSymbol;
  final Widget? search;
  final ValueChanged<bool>? onPickerVisibilityChanged;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      MarketIndicesBloc,
      MarketIndicesState,
      ({
        List<String> symbols,
        Map<String, LiveQuoteEntity> quotes,
        bool loading,
        bool failed,
      })
    >(
      selector: (state) => (
        symbols: state.macroStripSymbols,
        quotes: state.indexQuotes,

        loading: state.indicesLoading,
        failed: state.indicesFailed,
      ),
      builder: (context, data) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (data.loading)
              const CntRefreshMark()
            else if (data.failed ||
                data.symbols.any(
                  (s) =>
                      !data.quotes.containsKey(s) &&
                      !data.quotes.containsKey(s.toUpperCase()),
                ))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CntNotice(
                  type: data.failed
                      ? CntNoticeType.warning
                      : CntNoticeType.info,
                  message: data.failed
                      ? (data.quotes.isEmpty
                            ? 'Falha ao consultar índices'
                            : 'Falha ao atualizar · valores anteriores')
                      : 'Índices com dados indisponíveis',
                  action: TextButton.icon(
                    icon: const Icon(LucideIcons.refreshCw, size: 14),
                    onPressed: () => context.read<MarketIndicesBloc>().add(
                      const LiveMarketIndicesRequested(),
                    ),
                    label: const Text('Atualizar índices'),
                  ),
                ),
              ),
            _MacroStripBody(
              loading: data.loading,
              symbols: data.symbols,
              quotes: data.quotes,
              selectedSymbol: selectedSymbol,
              isMobile: isMobile,
              onSelectSymbol: onSelectSymbol,
              onPickerVisibilityChanged: onPickerVisibilityChanged,
              search: search,
            ),
          ],
        );
      },
    );
  }
}

class _MacroStripBody extends StatefulWidget {
  const _MacroStripBody({
    required this.loading,
    required this.symbols,
    required this.quotes,
    this.search,
    required this.selectedSymbol,
    required this.isMobile,
    required this.onSelectSymbol,
    this.onPickerVisibilityChanged,
  });

  final List<String> symbols;
  final Widget? search;
  final Map<String, LiveQuoteEntity> quotes;
  final bool loading;
  final String selectedSymbol;
  final bool isMobile;
  final ValueChanged<String> onSelectSymbol;
  final ValueChanged<bool>? onPickerVisibilityChanged;

  @override
  State<_MacroStripBody> createState() => _MacroStripBodyState();
}

class _MacroStripBodyState extends State<_MacroStripBody> {
  final Map<String, double> _lastPrices = {};
  final Map<String, int> _flashDir = {};

  @override
  void initState() {
    super.initState();
    for (final entry in widget.quotes.entries) {
      _lastPrices[entry.key] = entry.value.price;
    }
  }

  @override
  void didUpdateWidget(covariant _MacroStripBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    for (final symbol in widget.symbols) {
      final next = widget.quotes[symbol]?.price;
      final prev = _lastPrices[symbol];
      if (next != null && prev != null && next != prev) {
        _flashDir[symbol] = next > prev ? 1 : -1;
      }
      if (next != null) _lastPrices[symbol] = next;
    }
  }

  @override
  Widget build(BuildContext context) {
    final specs = [
      for (final symbol in widget.symbols)
        GlobalIndexSpec.bySymbol(symbol) ??
            GlobalIndexSpec(
              symbol: symbol,
              shortLabel: symbol,
              sublabel: symbol,
              currency: 'BRL',
              fallbackPrice: 0,
              fallbackChangePct: 0,
            ),
    ];

    final tiles = [
      for (final spec in specs)
        _MacroStripTile(
          loading: widget.loading,
          spec: spec,
          quote:
              widget.quotes[spec.symbol] ??
              widget.quotes[spec.symbol.toUpperCase()],
          selected:
              widget.selectedSymbol.toUpperCase() == spec.symbol.toUpperCase(),
          flashDir: _flashDir[spec.symbol] ?? 0,
          onTap: () => widget.onSelectSymbol(spec.symbol),
        ),
    ];

    final customize = TextButton.icon(
      onPressed: () {
        CntHaptics.selection();
        _openPicker(context);
      },
      icon: const Icon(LucideIcons.slidersHorizontal, size: 16),
      label: const Text('Personalizar faixa'),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final scaler = MediaQuery.textScalerOf(context);
        final inline = !widget.isMobile && box.maxWidth >= scaler.scale(580);
        final scroll =
            widget.isMobile || box.maxWidth < tiles.length * scaler.scale(184);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (inline && widget.search != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: widget.search!),
                  const SizedBox(width: 16),
                  customize,
                ],
              )
            else ...[
              if (widget.search != null) widget.search!,
              Wrap(
                spacing: 8,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Referências', style: context.cntText.sectionTitle),
                  customize,
                ],
              ),
            ],
            const SizedBox(height: 8),
            if (scroll)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    for (final tile in tiles)
                      SizedBox(width: scaler.scale(208), child: tile),
                  ],
                ),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [for (final tile in tiles) Expanded(child: tile)],
              ),
          ],
        );
      },
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final selected = {...widget.symbols};
    final notifyVisibility = widget.onPickerVisibilityChanged;
    final bloc = context.read<MarketIndicesBloc>();
    notifyVisibility?.call(true);
    try {
      await showCntRightDrawer<void>(
        context: context,
        title: 'Faixa de referência',
        useRootNavigator: false,
        body: StatefulBuilder(
          builder: (sheetCtx, setSheet) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final spec in GlobalIndexSpec.catalog)
                    CntFilterChip(
                      label: spec.shortLabel,
                      selected: selected.contains(spec.symbol),
                      multi: true,
                      onTap: () {
                        setSheet(() {
                          if (selected.contains(spec.symbol)) {
                            if (selected.length > 1) {
                              selected.remove(spec.symbol);
                            }
                          } else {
                            selected.add(spec.symbol);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () {
                  final next = [
                    for (final spec in GlobalIndexSpec.catalog)
                      if (selected.contains(spec.symbol)) spec.symbol,
                  ];
                  if (!mounted || bloc.isClosed) return;
                  bloc.add(LiveMarketMacroStripChanged(next));
                  Navigator.of(sheetCtx).pop();
                },
                icon: const Icon(LucideIcons.check),
                label: const Text('Aplicar'),
              ),
            ],
          ),
        ),
      );
    } finally {
      notifyVisibility?.call(false);
    }
  }
}

class _MacroStripTile extends StatelessWidget {
  const _MacroStripTile({
    required this.loading,
    required this.spec,
    required this.quote,
    required this.selected,
    required this.flashDir,
    required this.onTap,
  });

  final GlobalIndexSpec spec;
  final LiveQuoteEntity? quote;
  final bool loading;
  final bool selected;
  final int flashDir;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final rawPrice = quote?.price;
    final price =
        rawPrice != null &&
            CntFormat.isPlausibleMarketPrice(spec.symbol, rawPrice)
        ? rawPrice
        : null;
    final change = price == null ? null : quote?.changePct;
    final surface = BoxDecoration(
      color: selected ? c.primarySoft : Colors.transparent,
      borderRadius: CntRadius.controls,
      border: c.highContrast
          ? Border.all(color: selected ? c.primary : c.borderStrong)
          : null,
    );
    final flashColor = flashDir > 0
        ? c.positive.withValues(alpha: 0.16)
        : flashDir < 0
        ? c.negative.withValues(alpha: 0.16)
        : surface.color;
    final formattedPrice =
        price == null || !CntFormat.isPlausibleMarketPrice(spec.symbol, price)
        ? '—'
        : CntLiveMarketHelpers.formatBenchmarkPrice(spec.symbol, price);

    return TweenAnimationBuilder<Color?>(
      key: ValueKey('macro-flash-${spec.symbol}-$flashDir-${price ?? 0}'),
      tween: ColorTween(begin: flashColor, end: surface.color),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 420),
      builder: (_, color, child) => DecoratedBox(
        decoration: surface.copyWith(color: color),
        child: child,
      ),
      child: CntPressable(
        borderRadius: CntRadius.controls,
        selected: selected,
        haptic: CntHapticLevel.selection,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    spec.shortLabel,
                    style: t.labelSemiBold.copyWith(
                      color: selected ? c.accent : c.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      spec.sublabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.micro,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: CntPending(
                  loading: loading && price == null,
                  label: 'Consultando ${spec.shortLabel}',
                  placeholder: const SizedBox(
                    height: 20,
                    child: Row(
                      children: [
                        Expanded(flex: 3, child: CntBone(.85, 14)),
                        Expanded(flex: 2, child: CntBone(.84, 12)),
                      ],
                    ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        formattedPrice,
                        style: t.tableValue.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (price != null)
                        QuoteStatusText(
                          QuoteValidity.fromClock(
                            quote?.clock,
                            received: quote?.updatedAt,
                          ),
                        ),
                      if (change == null)
                        const Text('—')
                      else
                        CntMetricChange(
                          change: change,
                          child: Text(AppFormatters.percent(change)),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Test-only host that flashes the strip without rebuilding [chart].
class LiveMarketMacroStripPreview extends StatefulWidget {
  const LiveMarketMacroStripPreview({
    super.key,
    required this.quotes,
    required this.chart,
    this.loading = false,
  });

  final Map<String, LiveQuoteEntity> quotes;
  final Widget chart;
  final bool loading;

  @override
  State<LiveMarketMacroStripPreview> createState() =>
      LiveMarketMacroStripPreviewState();
}

class LiveMarketMacroStripPreviewState
    extends State<LiveMarketMacroStripPreview> {
  late Map<String, LiveQuoteEntity> quotes = widget.quotes;

  void updateQuotes(Map<String, LiveQuoteEntity> next) {
    setState(() => quotes = next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MacroStripBody(
          symbols: MacroStripPreviewDefaults.symbols,
          loading: widget.loading,
          quotes: quotes,
          selectedSymbol: '^BVSP',
          isMobile: false,
          onSelectSymbol: (_) {},
        ),
        widget.chart,
      ],
    );
  }
}

final class MacroStripPreviewDefaults {
  const MacroStripPreviewDefaults._();
  static const symbols = ['^BVSP', '^GSPC', 'USDBRL=X', 'IFIX.SA', 'BTC-USD'];
}
