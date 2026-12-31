import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_empty_state.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:comprei_no_topo_app/features/risk_cerrado/presentation/models/exposure_view.dart';
import 'package:material_ui/material_ui.dart';

/// As empresas, os setores e os países do bloco "Exposição".
class ExposureBars extends StatelessWidget {
  const ExposureBars(this.view, {super.key});
  final ExposureView view;

  /// Larguras, sem a escala do texto, em que as listas dividem a linha.
  static const _wide = 720.0, _pair = 400.0;

  @override
  Widget build(BuildContext context) {
    if (view.isEmpty) {
      return const CntEmptyState(
        kind: CntEmptyKind.unavailable,
        size: CntStateSize.inline,
        title: 'Nenhuma posição com composição conhecida',
      );
    }
    final companies = _Companies(view);
    final sectors = view.sectors.isEmpty
        ? null
        : _Slices(title: 'Setores', slices: view.sectors);
    final countries = view.countries.isEmpty
        ? null
        : _Slices(title: 'Países', slices: view.countries);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        Widget stack(List<Widget> children) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: CntSpace.x5,
          children: children,
        );
        Widget beside(List<Widget> children) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: CntSpace.x6,
          children: [for (final child in children) Expanded(child: child)],
        );
        final slices = [?sectors, ?countries];
        if (width >= _wide && slices.isNotEmpty) {
          return beside([companies, stack(slices)]);
        }
        return stack([
          companies,
          if (width >= _pair && slices.length == 2)
            beside(slices)
          else
            ...slices,
        ]);
      },
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: context.cntText.labelStrong),
  );
}

class _Companies extends StatelessWidget {
  const _Companies(this.view);
  final ExposureView view;

  @override
  Widget build(BuildContext context) {
    final opens = view.hasIndirect;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: CntSpace.x4,
          runSpacing: CntSpace.x1,
          children: [
            const _Title('Empresas'),
            if (opens)
              CntLegend(
                items: [
                  CntLegendItem(
                    label: 'Direto',
                    color: _WeightBar.directColor(context),
                  ),
                  CntLegendItem(
                    label: 'Por fundos',
                    color: _WeightBar.fundsColor(context),
                  ),
                ],
              ),
          ],
        ),
        const SizedBox(height: CntSpace.x1),
        if (view.companies.isEmpty)
          Text('Nenhuma empresa identificada', style: context.cntText.caption),
        for (final (i, company) in view.companies.indexed)
          _CompanyRow(
            company,
            divider: i < view.companies.length - 1,
            opens: opens,
          ),
      ],
    );
  }
}

class _CompanyRow extends StatelessWidget {
  const _CompanyRow(this.company, {required this.divider, required this.opens});

  final CompanyBar company;
  final bool divider;

  /// Alguma linha da lista abre: todas guardam o lugar da seta.
  final bool opens;

  @override
  Widget build(BuildContext context) {
    final tappable = company.funds.isNotEmpty;
    return MergeSemantics(
      child: Semantics(
        label: company.spoken,
        button: tappable ? true : null,
        hint: tappable ? 'Ver os fundos de origem' : null,
        child: CntDataRow(
          dense: true,
          divider: divider,
          arrow: false,
          onTap: tappable ? () => _open(context) : null,
          child: ExcludeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: _BarLine(
                    name: company.name,
                    note: company.symbol,
                    weight: company.weight,
                    direct: company.directShare,
                    funds: company.indirectShare,
                  ),
                ),
                if (opens) ...[
                  const SizedBox(width: CntSpace.x2),
                  tappable
                      ? const CntIcon(
                          CntIcons.expand,
                          size: CntIconSize.xs,
                          tone: CntTone.neutral,
                        )
                      : const SizedBox(width: CntSize.iconXs),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context) => showCntRightDrawer<void>(
    context: context,
    title: company.name,
    subtitle: '${company.weight} da carteira',
    body: Builder(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CntSpace.x5,
        children: [
          CntKeyValueList(
            children: [
              CntKeyValue(label: 'Direto', value: Text(company.direct)),
              CntKeyValue(label: 'Por fundos', value: Text(company.indirect)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CntSpace.x1,
            children: [
              const _Title('Fundos de origem'),
              CntKeyValueList(
                children: [
                  for (final fund in company.funds)
                    CntKeyValue(
                      label: fund.symbol,
                      value: Text('Referência: ${fund.reference}'),
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _Slices extends StatelessWidget {
  const _Slices({required this.title, required this.slices});

  static const _shown = 5;
  final String title;
  final List<SliceBar> slices;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: CntSpace.x3,
    children: [
      _Title(title),
      _SliceList(slices.take(_shown).toList()),
      if (slices.length > _shown)
        CntButton.quiet(
          label: 'Ver todos (${slices.length})',
          size: CntControlSize.sm,
          onPressed: () => showCntRightDrawer<void>(
            context: context,
            title: title,
            subtitle: 'Parte da carteira',
            body: _SliceList(slices),
          ),
        ),
    ],
  );
}

class _SliceList extends StatelessWidget {
  const _SliceList(this.slices);
  final List<SliceBar> slices;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: CntSpace.x3,
    children: [
      for (final slice in slices)
        Semantics(
          label: '${slice.name}, ${slice.weight} da carteira',
          excludeSemantics: true,
          child: _BarLine(
            name: slice.name,
            weight: slice.weight,
            direct: slice.share,
          ),
        ),
      if (slices.any((slice) => slice.negative))
        Text(
          'O valor negativo é a dívida ou o ajuste dentro de um fundo.',
          style: context.cntText.caption,
        ),
    ],
  );
}

/// Nome e percentual em cima, a barra embaixo.
class _BarLine extends StatelessWidget {
  const _BarLine({
    required this.name,
    required this.weight,
    required this.direct,
    this.funds = 0,
    this.note,
  });

  final String name, weight;
  final String? note;
  final double direct, funds;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CntSpace.x1_5,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: CntSpace.x3,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: name,
                  children: [
                    if (note != null)
                      TextSpan(text: '  $note', style: t.caption),
                  ],
                ),
                style: t.body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(weight, style: t.bodyStrong),
          ],
        ),
        _WeightBar(direct: direct, funds: funds),
      ],
    );
  }
}

/// Peso contra o maior da lista, em um ou dois tons. O texto da linha já diz os
/// números.
class _WeightBar extends StatelessWidget {
  const _WeightBar({required this.direct, required this.funds});
  final double direct, funds;

  static Color directColor(BuildContext context) => context.cnt.primary;
  static Color fundsColor(BuildContext context) => context.cnt.textTertiary;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipRRect(
      borderRadius: CntRadius.pills,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.cnt.highContrast
              ? context.cnt.card
              : context.cnt.elevated,
          borderRadius: CntRadius.pills,
          // O contorno mostra onde o trilho termina, como em `CntProgress`.
          border: Border.all(color: context.cnt.borderControl),
        ),
        child: SizedBox(
          height: CntSpace.x1_5,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, box) {
              final both = direct > 0 && funds > 0;
              final gap = both ? CntChartTheme.stackGap : 0.0;
              final room = box.maxWidth - gap;
              Widget part(double share, Color color) => SizedBox(
                width: room * share,
                child: ColoredBox(color: color),
              );
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: [
                  if (direct > 0) part(direct, directColor(context)),
                  if (funds > 0) part(funds, fundsColor(context)),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
