import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/widgets/portfolio_filters.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/entities/portfolio_enums.dart';
import 'package:material_ui/material_ui.dart';

class PortfolioFilterPreview extends StatefulWidget {
  const PortfolioFilterPreview({super.key, required this.area});
  final FilterArea area;
  @override
  State<PortfolioFilterPreview> createState() => _PortfolioFilterPreviewState();
}

class _PortfolioFilterPreviewState extends State<PortfolioFilterPreview> {
  final controller = TextEditingController();
  String query = '';
  late PortfolioCriteria filters = PortfolioCriteria(
    month: widget.area == FilterArea.ledger ? 'Jun/2026' : null,
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final area = widget.area;
    final rows = switch (area) {
      FilterArea.assets => [
        for (final cls in AssetClass.values)
          _Row(
            cls == AssetClass.acoesBr
                ? 'ALFA3 · Alfa Energia'
                : cls == AssetClass.fiis
                ? 'LUME11 · Lume Logística'
                : 'ATV${cls.index + 1} · Fundo Horizonte',
            cls.label,
            asset: cls,
            pricingGap: cls == AssetClass.fiis,
            margin: cls.index.isEven,
            pays: cls.index % 3 != 2,
          ),
      ],
      FilterArea.ledger => [
        const _Row(
          'ALFA3 · Dividendos',
          'Jun/2026 · Crédito em conta',
          group: TransactionGroup.renda,
          month: 'Jun/2026',
        ),
        const _Row(
          'LUME11 · Compra',
          'Jun/2026 · Ordem executada',
          group: TransactionGroup.negociacao,
          month: 'Jun/2026',
        ),
        const _Row(
          'Depósito em conta',
          'Jun/2026 · Aporte',
          group: TransactionGroup.fluxoExterno,
          month: 'Jun/2026',
        ),
        const _Row(
          'ALFA3 · Corretagem',
          'Mai/2026 · Taxa',
          group: TransactionGroup.custo,
          month: 'Mai/2026',
        ),
        const _Row(
          'ALFA3 · Desdobramento',
          'Mai/2026 · Evento corporativo',
          group: TransactionGroup.eventoCorporativo,
          month: 'Mai/2026',
        ),
      ],
      FilterArea.news => const [
        _Row(
          'Alfa Energia anuncia dividendos',
          'ALFA3 · Jornal do Mercado',
          mine: true,
        ),
        _Row('Fundo amplia galpão em Santos', 'LUME11 · Radar Imobiliário'),
        _Row(
          'Indústria revê projeções de produção',
          'CORA3 · Jornal do Mercado',
          mine: true,
        ),
        _Row('Copom divulga ata da reunião', 'Diário Econômico'),
      ],
      FilterArea.calendar => const [
        _Row(
          'Resultado trimestral · ALFA3',
          '04 jun',
          category: 'Balanços',
          mine: true,
        ),
        _Row('Resultado trimestral · LUME11', '05 jun', category: 'Balanços'),
        _Row('Reunião do Copom', '10 jun', category: 'Copom', macro: true),
        _Row('Decisão de juros do Fed', '11 jun', category: 'Fed', macro: true),
        _Row('Dividendos · CORA3', '14 jun', category: 'Datas-Com', mine: true),
      ],
    };
    final visible = rows.where((r) => r.matches(filters, query)).toList();
    final t = context.cntText, c = context.cnt;
    return Scaffold(
      backgroundColor: c.canvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 680 ? 12 : 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(area.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('Busca e filtros  /  Dados fictícios', style: t.label),
            const SizedBox(height: 16),
            CntSectionCard(
              title: switch (area) {
                FilterArea.assets => 'Posições',
                FilterArea.ledger => 'Extrato de lançamentos',
                FilterArea.news => 'Feed de notícias',
                FilterArea.calendar => 'Eventos de mercado',
              },
              subtitle: visible.length == 1
                  ? '1 resultado'
                  : '${visible.length} resultados',
              child: CntSearchRegion(
                query: query,
                children: [
                  PortfolioFilters(
                    area: area,
                    controller: controller,
                    applied: filters,
                    initiallyOpen: true,
                    onSearch: (q) => setState(() => query = q),
                    onApply: (next, q) => setState(() {
                      filters = next;
                      query = q;
                    }),
                  ),
                  const SizedBox(height: 12),
                  if (visible.isEmpty) ...[
                    Text('Nenhum resultado encontrado.', style: t.bodySemiBold),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        style: TextButton.styleFrom(foregroundColor: c.primary),
                        onPressed: () => setState(() {
                          controller.clear();
                          query = '';
                          filters = const PortfolioCriteria();
                        }),
                        child: const Text('Limpar busca e filtros'),
                      ),
                    ),
                  ],
                  for (final row in visible) ...[
                    Divider(color: c.borderSubtle),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.title, style: t.bodySemiBold),
                          const SizedBox(height: 4),
                          Text(row.details, style: t.label),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row {
  const _Row(
    this.title,
    this.subtitle, {
    this.asset,
    this.group,
    this.month,
    this.category,
    this.pricingGap = false,
    this.margin = false,
    this.pays = false,
    this.mine = false,
    this.macro = false,
  });
  final String title, subtitle;
  final AssetClass? asset;
  final TransactionGroup? group;
  final String? month, category;
  final bool margin, pays, mine, macro, pricingGap;
  String get details => [
    subtitle,
    ?category,
    if (margin) 'Com margem',
    if (pays) 'Pagador',
    if (pricingGap) 'Dados de avaliação ausentes',
    if (mine) 'Na carteira',
  ].join(' · ');
  bool matches(PortfolioCriteria f, String q) =>
      (f.assetClass == null || f.assetClass == asset) &&
      (f.group == null || f.group == group) &&
      (f.month == null || f.month == month) &&
      (f.category == null || f.category == category) &&
      (!f.flags.contains(PortfolioFlag.pricingGap) || pricingGap) &&
      (!f.flags.contains(PortfolioFlag.margin) || margin) &&
      (!f.flags.contains(PortfolioFlag.payers) || pays) &&
      (!f.flags.contains(PortfolioFlag.mine) || mine || macro) &&
      '$title $subtitle ${category ?? ""}'.toLowerCase().contains(
        q.toLowerCase(),
      );
}
