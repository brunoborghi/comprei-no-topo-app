import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/contracts/market/live_quote_entity.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/features/market_news/domain/services/quote_validity.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/bloc/market_indices_bloc.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/quote_freshness.dart';
import 'package:comprei_no_topo_app/features/market_news/presentation/widgets/tradingview/cnt_tradingview_types.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Isolated macro strip. The price rolls and flashes inside its own tile so the chart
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
                padding: const EdgeInsets.only(bottom: CntSpace.x2),
                child: CntNotice(
                  type: data.failed
                      ? CntNoticeType.warning
                      : CntNoticeType.info,
                  message: data.failed
                      ? (data.quotes.isEmpty
                            ? 'Falha ao consultar índices'
                            : 'Falha ao atualizar · valores anteriores')
                      : 'Índices com dados indisponíveis',
                  action: CntButton.ghost(
                    label: 'Atualizar índices',
                    icon: CntIcons.refresh,
                    size: CntControlSize.sm,
                    onPressed: () => context.read<MarketIndicesBloc>().add(
                      const LiveMarketIndicesRequested(),
                    ),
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
  /// Largura da telha quando a faixa rola.
  static const _tile = 208.0;

  /// Quantidade de telhas a partir da qual elas ocupam a linha toda. É a da
  /// faixa padrão, e exceção ao limite por indicador (`padroes.md` 1.5).
  static final _fillFrom = MacroStripPreviewDefaults.symbols.length;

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
          onTap: () => widget.onSelectSymbol(spec.symbol),
        ),
    ];

    final customize = CntButton.ghost(
      label: 'Personalizar faixa',
      icon: CntIcons.filter,
      size: CntControlSize.sm,
      onPressed: () => _openPicker(context),
    );
    return LayoutBuilder(
      builder: (context, box) {
        final scaler = MediaQuery.textScalerOf(context);
        final inline = !widget.isMobile && box.maxWidth >= scaler.scale(580);
        final scroll =
            widget.isMobile || box.maxWidth < tiles.length * scaler.scale(184);
        final gaps = CntSpace.x2 * (tiles.length - 1);
        final even = (box.maxWidth - gaps) / tiles.length;
        // Com poucas telhas, cada uma para no limite, e a sobra fica à direita.
        final share = tiles.length >= _fillFrom
            ? even
            : math.min(scaler.scale(CntStatStrip.itemMax), even);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (inline && widget.search != null)
              Row(
                children: [
                  Expanded(child: widget.search!),
                  const SizedBox(width: CntSpace.x4),
                  customize,
                ],
              )
            else ...[
              if (widget.search != null) widget.search!,
              Wrap(
                spacing: CntSpace.x2,
                runSpacing: CntSpace.x1,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Referências', style: context.cntText.sectionTitle),
                  customize,
                ],
              ),
            ],
            const SizedBox(height: CntSpace.x3),
            if (scroll)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: CntSpace.x2,
                  children: [
                    for (final tile in tiles)
                      SizedBox(width: scaler.scale(_tile), child: tile),
                  ],
                ),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CntSpace.x2,
                children: [
                  for (final tile in tiles) SizedBox(width: share, child: tile),
                ],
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
                spacing: CntSpace.x2,
                runSpacing: CntSpace.x2,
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
              const SizedBox(height: CntSpace.x4),
              CntButton(
                label: 'Aplicar',
                icon: LucideIcons.check,
                expand: true,
                onPressed: () {
                  final next = [
                    for (final spec in GlobalIndexSpec.catalog)
                      if (selected.contains(spec.symbol)) spec.symbol,
                  ];
                  if (!mounted || bloc.isClosed) return;
                  bloc.add(LiveMarketMacroStripChanged(next));
                  Navigator.of(sheetCtx).pop();
                },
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
    required this.onTap,
  });

  final GlobalIndexSpec spec;
  final LiveQuoteEntity? quote;
  final bool loading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final raw = quote?.price;
    final price =
        raw != null && CntFormat.isPlausibleMarketPrice(spec.symbol, raw)
        ? raw
        : null;
    return CntQuoteTile(
      label: spec.shortLabel,
      name: spec.sublabel,
      price: price,
      format: (value) =>
          CntLiveMarketHelpers.formatBenchmarkPrice(spec.symbol, value),
      change: quote?.changePct,
      freshness: price == null
          ? null
          : QuoteFreshness(
              QuoteValidity.fromClock(quote?.clock, received: quote?.updatedAt),
            ),
      loading: loading && price == null,
      selected: selected,
      onTap: onTap,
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
