import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/formatters.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_asset_entity.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_snapshot.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/position_sparkline.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Section 3: Maiores Altas e Baixas + Principais Posições (Top 5)
/// (1:1 with `MoversAndTopPositionsGrid` in `OverviewWidgets.tsx`).
class MoversAndTopPositionsGrid extends StatelessWidget {
  const MoversAndTopPositionsGrid({
    super.key,
    required this.summary,
    required this.isWide,
  });

  final PortfolioSummaryEntity? summary;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    const movers = CntSectionCard(
      embedded: true,
      title: 'Maiores Altas e Baixas da Carteira',
      subtitle: 'Variação desde o último fechamento, na moeda do ativo.',
      child: SizedBox.shrink(),
    );
    const positions = CntSectionCard(
      embedded: true,
      title: 'Principais Posições (Top 5)',
      subtitle: 'Maior representatividade patrimonial',
      child: SizedBox.shrink(),
    );
    final all = CntActionLink(
      label: 'Ver todos',
      onTap: () => context.go(AppDestination.ativos.path),
    );
    List<Widget> moversList(bool gains) {
      final title = gains ? 'Maiores altas' : 'Maiores quedas';
      final items = (gains ? summary?.topGainers : summary?.topLosers)
          ?.where(
            (a) =>
                a.dailyChangePct != null &&
                (gains
                    ? a.effectiveDailyChangePct > 0
                    : a.effectiveDailyChangePct < 0),
          )
          .take(5)
          .toList(growable: false);
      return [
        CntTableHeader(
          inset: 12,
          child: Row(
            spacing: 6,
            children: [
              Icon(
                gains ? LucideIcons.arrowUpRight : LucideIcons.arrowDownRight,
                size: 14,
                color: gains ? c.positive : c.negative,
              ),
              Flexible(child: Text(title)),
            ],
          ),
        ),
        if (items == null)
          CntAreaSkeleton.custom(
            label: 'Carregando $title',
            child: const _PositionRows(),
          )
        else if (items.isEmpty)
          _RankingEmpty(
            gains ? 'Sem altas confirmadas' : 'Sem quedas confirmadas',
          )
        else
          for (final asset in items) _MoverItemTile(asset: asset),
      ];
    }

    final gainers = moversList(true);
    final losers = moversList(false);
    final assets = summary?.topPositions;
    final top = [
      const CntTableHeader(
        inset: 12,
        child: Row(
          spacing: 8,
          children: [
            Expanded(child: Text('Ativo e peso')),
            Expanded(child: Text('Saldo e retorno', textAlign: TextAlign.end)),
          ],
        ),
      ),
      if (assets == null)
        const CntAreaSkeleton.custom(
          label: 'Carregando principais posições',
          child: _PositionRows(),
        )
      else if (assets.isEmpty)
        const _RankingEmpty(
          'Adicione ativos para acompanhar suas maiores posições.',
        )
      else
        for (final asset in assets.take(5)) _TopPositionRow(asset: asset),
    ];

    // Every rank, including the column headings, shares one measured height.
    Widget rows(List<List<Widget>> columns) {
      final count = columns.map((list) => list.length).reduce(math.max);
      return Column(
        children: [
          for (var i = 0; i < count; i++)
            CntEqualHeightRow(
              gap: 16,
              flexes: columns.length == 3 ? const [1, 1, 2] : null,
              children: [
                for (final list in columns)
                  i < list.length ? list[i] : const SizedBox.shrink(),
              ],
            ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        final topHeader = width < 410
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [positions, all],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  const Expanded(child: positions),
                  all,
                ],
              );
        if (isWide && width >= 1000) {
          return Column(
            children: [
              CntEqualHeightRow(gap: 32, children: [movers, topHeader]),
              rows([gainers, losers, top]),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            movers,
            if (width >= 500)
              rows([gainers, losers])
            else ...[
              ...gainers,
              const SizedBox(height: 16),
              ...losers,
            ],
            Divider(height: 40, color: c.borderSubtle),
            topHeader,
            ...top,
          ],
        );
      },
    );
  }
}

class _RankingEmpty extends StatelessWidget {
  const _RankingEmpty(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: Text(message, style: context.cntText.label),
  );
}

class _MoverItemTile extends StatelessWidget {
  const _MoverItemTile({required this.asset});

  final PortfolioAssetEntity asset;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final change = asset.effectiveDailyChangePct;
    final color = change >= 0 ? c.positive : c.negative;
    return CntDataRow(
      inset: 12,
      onTap: () => context.go(
        '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(asset.ticker)}',
      ),
      child: CntRecord(
        minInlineWidth: 218,
        leading: CntAssetMonogram(
          ticker: asset.ticker,
          brandCode: asset.brandCode,
          accentColor: c.assetClassColor(asset.assetClass.label),
          size: 32,
        ),
        title: Text(asset.ticker),
        subtitle: asset.sector.isEmpty
            ? null
            : Text(asset.sector, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Text(
          AppFormatters.percent(change),
          style: context.cntText.tableValue.copyWith(color: color),
        ),
      ),
    );
  }
}

class _PositionRows extends StatelessWidget {
  const _PositionRows();
  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      for (var i = 0; i < 5; i++)
        const SizedBox(
          height: 52,
          child: Row(
            spacing: 10,
            children: [
              SizedBox(width: 30, child: CntBone(1, 30)),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [CntBone(.68, 14), CntBone(.48, 10)],
                ),
              ),
              SizedBox(width: 54, child: CntBone(1, 14)),
            ],
          ),
        ),
    ],
  );
}

class _TopPositionRow extends StatelessWidget {
  const _TopPositionRow({required this.asset});

  final PortfolioAssetEntity asset;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final positive = asset.profitPct >= 0;
    final masked = context.select<PrivacyCubit, bool>((c) => c.state);
    final t = context.cntText;
    return CntDataRow(
      inset: 12,
      onTap: () => context.go(
        '${AppDestination.ativos.path}?ticker=${Uri.encodeComponent(asset.ticker)}',
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact =
              box.maxWidth < 420 * MediaQuery.textScalerOf(context).scale(1);
          return CntRecord(
            leading: CntAssetMonogram(
              ticker: asset.ticker,
              brandCode: asset.brandCode,
              accentColor: c.assetClassColor(asset.assetClass.label),
              size: 34,
            ),
            title: Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(asset.ticker),
                CntMaskedValue(
                  CntFormat.percent(asset.weightPct, decimals: 1),
                  placeholder: '•••%',
                  style: t.micro,
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(asset.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (compact && !masked)
                  PositionSparkline(asset: asset, hideMissing: true),
              ],
            ),
            trailing: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              children: [
                if (!compact && !masked) PositionSparkline(asset: asset),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 2,
                  children: [
                    CntMaskedValue(
                      AppFormatters.brl(asset.balanceBrl),
                      placeholder: 'R\$ •••',
                      style: t.tableValue,
                      maxLines: null,
                      overflow: TextOverflow.clip,
                    ),
                    Text(
                      AppFormatters.percent(asset.profitPct),
                      style: t.labelSemiBold.copyWith(
                        color: positive ? c.positive : c.negative,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

