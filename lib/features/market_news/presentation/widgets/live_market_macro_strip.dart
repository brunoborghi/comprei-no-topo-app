import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/entities/live_quote_entity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/live_market_bloc.dart';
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
  });

  final bool isMobile;
  final ValueChanged<String> onSelectSymbol;
  final ValueChanged<bool>? onPickerVisibilityChanged;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      LiveMarketBloc,
      LiveMarketState,
      ({
        List<String> symbols,
        Map<String, LiveQuoteEntity> quotes,
        String selected,
        bool loading,
        bool failed,
      })
    >(
      selector: (state) => (
        symbols: state.macroStripSymbols,
        quotes: state.indexQuotes,
        selected: state.symbol,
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
                    onPressed: () => context.read<LiveMarketBloc>().add(
                      const LiveMarketIndicesRequested(),
                    ),
                    label: const Text('Atualizar índices'),
                  ),
                ),
              ),
            _MacroStripBody(
              symbols: data.symbols,
              quotes: data.quotes,
              selectedSymbol: data.selected,
              isMobile: isMobile,
              onSelectSymbol: onSelectSymbol,
              onPickerVisibilityChanged: onPickerVisibilityChanged,
            ),
          ],
        );
      },
    );
  }
}

class _MacroStripBody extends StatefulWidget {
  const _MacroStripBody({
    required this.symbols,
    required this.quotes,
    required this.selectedSymbol,
    required this.isMobile,
    required this.onSelectSymbol,
    this.onPickerVisibilityChanged,
  });

  final List<String> symbols;
  final Map<String, LiveQuoteEntity> quotes;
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: CntPressable(
            borderRadius: BorderRadius.circular(8),
            haptic: CntHapticLevel.selection,
            onTap: () => _openPicker(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.slidersHorizontal,
                    size: 14,
                    color: context.cnt.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text('Personalizar faixa', style: context.cntText.micro),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (widget.isMobile)
          SizedBox(
            height: 40 + MediaQuery.textScalerOf(context).scale(60),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: tiles.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) => SizedBox(width: 196, child: tiles[i]),
            ),
          )
        else
          Row(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                Expanded(child: tiles[i]),
                if (i < tiles.length - 1) const SizedBox(width: 10),
              ],
            ],
          ),
      ],
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final selected = {...widget.symbols};
    widget.onPickerVisibilityChanged?.call(true);
    try {
      await showModalBottomSheet<void>(
        context: context,
        backgroundColor: context.cnt.card,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetCtx) {
          return StatefulBuilder(
            builder: (ctx, setSheet) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Faixa de referência',
                      style: context.cntText.sectionTitle,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final spec in GlobalIndexSpec.catalog)
                          CntPressable(
                            borderRadius: BorderRadius.circular(8),
                            haptic: CntHapticLevel.selection,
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
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected.contains(spec.symbol)
                                    ? context.cnt.primarySoft
                                    : context.cnt.elevated.withValues(
                                        alpha: 0.45,
                                      ),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selected.contains(spec.symbol)
                                      ? context.cnt.primary
                                      : context.cnt.borderSubtle,
                                ),
                              ),
                              child: Text(
                                spec.shortLabel,
                                style: context.cntText.micro,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () {
                        final next = [
                          for (final spec in GlobalIndexSpec.catalog)
                            if (selected.contains(spec.symbol)) spec.symbol,
                        ];
                        context.read<LiveMarketBloc>().add(
                          LiveMarketMacroStripChanged(next),
                        );
                        Navigator.of(sheetCtx).pop();
                      },
                      child: const Text('Aplicar'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } finally {
      widget.onPickerVisibilityChanged?.call(false);
    }
  }
}

class _MacroStripTile extends StatelessWidget {
  const _MacroStripTile({
    required this.spec,
    required this.quote,
    required this.selected,
    required this.flashDir,
    required this.onTap,
  });

  final GlobalIndexSpec spec;
  final LiveQuoteEntity? quote;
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
    final deltaColor = change == null || change == 0
        ? c.textSecondary
        : change > 0
        ? c.positive
        : c.negative;
    final flashColor = flashDir > 0
        ? c.positive.withValues(alpha: 0.16)
        : flashDir < 0
        ? c.negative.withValues(alpha: 0.16)
        : (selected ? c.primarySoft : c.card);
    final formattedPrice =
        price == null || !CntFormat.isPlausibleMarketPrice(spec.symbol, price)
        ? '—'
        : CntLiveMarketHelpers.formatBenchmarkPrice(spec.symbol, price);

    return AnimatedContainer(
      key: ValueKey('macro-flash-${spec.symbol}-$flashDir-${price ?? 0}'),
      duration: const Duration(milliseconds: 420),
      decoration: BoxDecoration(
        color: flashDir == 0 ? (selected ? c.primarySoft : c.card) : flashColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? c.primary : c.borderSubtle,
          width: 1,
        ),
      ),
      child: CntPressable(
        borderRadius: BorderRadius.circular(14),
        haptic: CntHapticLevel.selection,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(spec.shortLabel, style: t.labelSemiBold),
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
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      formattedPrice,
                      style: t.tableValue.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      change == null ? '—' : AppFormatters.percent(change),
                      style: t.micro.copyWith(
                        fontWeight: FontWeight.w600,
                        color: deltaColor,
                      ),
                    ),
                  ],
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
  });

  final Map<String, LiveQuoteEntity> quotes;
  final Widget chart;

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
