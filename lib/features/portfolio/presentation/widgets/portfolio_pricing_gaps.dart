import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/portfolio_asset_entity.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_state.dart';

typedef OpenPricingGapPosition = void Function(
  BuildContext,
  PortfolioAssetEntity,
);

/// Actionable notice. Only the position identifier and pricing status are
/// rendered, so neither the visible nor the spoken copy exposes balances.
class PortfolioPricingGaps extends StatelessWidget {
  const PortfolioPricingGaps({
    super.key,
    required this.assets,
    required this.onOpenPosition,
    this.portfolio,
  });

  final List<PortfolioAssetEntity> assets;
  final OpenPricingGapPosition onOpenPosition;
  final PortfolioBloc? portfolio;

  void _showPositions(BuildContext context) {
    final bloc = portfolio;
    showCntRightDrawer<void>(
      context: context,
      title: 'Pendências de avaliação',
      subtitle: 'Abra o Raio-X de uma posição para conferir os dados.',
      scrollBody: false,
      body: bloc == null
          ? _GapList(assets: assets, onOpenPosition: onOpenPosition)
          : BlocBuilder<PortfolioBloc, PortfolioState>(
              bloc: bloc,
              builder: (_, state) => _GapList(
                assets: state.snapshot.assets,
                stale: state.readFailed,
                onOpenPosition: onOpenPosition,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = assets.where((a) => a.hasPricingGap).length;
    if (count == 0) return const SizedBox.shrink();
    final color = context.cnt.warning;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        liveRegion: true,
        button: true,
        child: CntPressable(
          onTap: () => _showPositions(context),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .08),
              borderRadius: CntRadius.panels,
              border: Border.all(color: color.withValues(alpha: .38)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.triangleAlert, size: 20, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        count == 1
                            ? 'Faltam dados para avaliar 1 posição.'
                            : 'Faltam dados para avaliar $count posições.',
                        style: context.cntText.body,
                      ),
                      Text(
                        'Ver pendências',
                        style: context.cntText.bodySemiBold.copyWith(
                          color: context.cnt.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GapList extends StatefulWidget {
  const _GapList({
    required this.assets,
    required this.onOpenPosition,
    this.stale = false,
  });

  final List<PortfolioAssetEntity> assets;
  final OpenPricingGapPosition onOpenPosition;
  final bool stale;

  @override
  State<_GapList> createState() => _GapListState();
}

class _GapListState extends State<_GapList> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final pending = widget.assets.where((a) => a.hasPricingGap).toList();
    final c = context.cnt;
    final t = context.cntText;
    return ListView.builder(
      itemCount: pending.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                widget.stale
                    ? 'Falha ao atualizar. Exibindo a última carteira confirmada.'
                    : pending.isEmpty
                    ? 'Nenhuma pendência de avaliação.'
                    : pending.length == 1
                    ? '1 posição afetada'
                    : '${pending.length} posições afetadas',
                style: t.body,
              ),
            ),
          );
        }
        final asset = pending[index - 1];
        final selected = asset.id == _selected;
        return CntPressable(
          key: ValueKey(asset.id),
          selected: selected,
          onTap: () {
            setState(() => _selected = asset.id);
            widget.onOpenPosition(context, asset);
          },
          child: Container(
            decoration: BoxDecoration(
              color: selected ? c.primarySoft : null,
              border: Border(top: BorderSide(color: c.borderSubtle)),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(asset.ticker, style: t.bodySemiBold),
                      Text(asset.pricingLabel, style: t.body),
                    ],
                  ),
                ),
                Icon(
                  LucideIcons.chevronRight,
                  semanticLabel: 'Abrir Raio-X',
                  color: c.accent,
                  size: 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
