import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_asset_logo.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_high_water.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_leads.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_readouts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_badge.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_data_grid.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_freshness.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_lead_line.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_legend.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_numbers.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_progress.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_provenance.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_quote_tile.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_readout_text.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_stat_strip.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_table.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _positions = [
  ('WEGE3', 'WEG', 'R\$ 18.420,00', 4.2),
  ('LUME11', 'Lume Logística', 'R\$ 9.310,50', -1.8),
  ('IVVB11', 'iShares S&P 500', 'R\$ 6.044,10', 0.0),
];

/// Código, nome, hoje, rendimento e saldo.
const _bench = [
  ('WEGE3', 'WEG', 4.2, 1.84, 1184200.0),
  ('LUME11', 'Lume Logística', -1.8, 9.61, 65310.5),
  ('IVVB11', 'iShares S&P 500', 0.0, 0.0, 28044.1),
  ('ITUB4', 'Itaú Unibanco', .84, 6.84, 6835.8),
];

/// Largura de uma coluna de tabela.
const _column = 120.0;

Widget _columns(List<Widget> cells) => Row(
  children: [
    for (final (i, cell) in cells.indexed)
      Expanded(
        flex: i == 0 ? 2 : 1,
        child: Align(
          alignment: i == 0 ? Alignment.centerLeft : Alignment.centerRight,
          child: cell,
        ),
      ),
  ],
);

CntReadout _summit({double? peak = 189400, bool masked = false}) =>
    summitReadout(
      current: 184286,
      peak: peak,
      asOf: DateTime(2026, 12, 28),
      peakDate: DateTime(2026, 10, 28),
      masked: masked,
    );

Widget _record((String, String, String, double) position) => Builder(
  builder: (context) => CntRecord(
    leading: CntAssetLogo(ticker: position.$1),
    title: Text(position.$1, style: context.cntText.bodyStrong),
    subtitle: Text(position.$2, style: context.cntText.label),
    trailing: CntMaskedValue(position.$3, style: context.cntText.bodyStrong),
  ),
);

/// Uma origem por situação do dado.
final _origins = [
  CntOrigin(
    status: CntOriginStatus.current,
    source: 'CVM',
    period: 'Até 30/09/2026',
    published: DateTime(2026, 11, 12),
    collected: DateTime(2026, 12, 27),
    formula: 'Lucro líquido em 12 meses ÷ patrimônio líquido',
    onOpenDocument: storyNoop,
  ),
  CntOrigin(
    status: CntOriginStatus.stale,
    source: 'CVM',
    period: 'Até 30/06/2026',
    published: DateTime(2026, 8, 14),
    reason: 'O resultado do trimestre seguinte já foi publicado.',
  ),
  const CntOrigin(
    status: CntOriginStatus.estimated,
    source: 'Fundamentus',
    reason: 'Valor de referência, sem documento oficial.',
  ),
  const CntOrigin(
    status: CntOriginStatus.unavailable,
    source: 'CVM',
    reason: 'A empresa ainda não publicou o balanço deste ano.',
  ),
];

final dataStories = <CatalogStory>[
  CatalogStory(
    'CntProvenance',
    StoryFamily.data,
    'De onde vem o número. O ponto diz a situação do dado e abre a origem.\n'
        'Indisponível mostra um travessão e o motivo, nunca zero.',
    (_) => [
      (
        'Atual, defasado, estimado e indisponível',
        storyRow([
          for (final (i, origin) in _origins.indexed)
            SizedBox(
              width: _column,
              child: CntMetric.withProvenance(
                term: CntTerm.retornoPatrimonio,
                value: Text(['18,4%', '17,9%', '16,2%', '0,0%'][i]),
                origin: origin,
              ),
            ),
        ]),
      ),
      (
        'Só o ponto, ao lado de um rótulo',
        storyRow([
          for (final origin in _origins)
            CntProvenance(origin, label: 'Preço / lucro'),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntReadoutText',
    StoryFamily.data,
    'A resposta de um gráfico em uma frase, antes do desenho. Vem de cnt_readouts.dart.',
    (_) => [
      (
        'Normal',
        storyColumn([
          for (final readout in [
            _summit(),
            returnReadout(pct: 24.1, months: 16, benchmarkPct: 18.3),
            contributionReadout(const [
              (name: 'Ações BR', value: 4600),
              (name: 'FIIs', value: 2700),
              (name: 'ETFs', value: 2700),
            ]),
          ])
            CntReadoutText(readout),
        ]),
      ),
      (
        'Dados insuficientes',
        storyColumn([
          CntReadoutText(_summit(peak: null)),
          CntReadoutText(returnReadout(pct: null, months: 0)),
        ]),
      ),
      ('Valores ocultos', CntReadoutText(_summit(masked: true))),
    ],
  ),
  CatalogStory(
    'CntLeadLine',
    StoryFamily.data,
    'A frase que abre a página, calculada pelos dados. Vem de cnt_leads.dart.\n'
        'Aparece sempre. Sem frase, não ocupa espaço.',
    (_) => [
      (
        'Uma linha e duas frases',
        storyColumn([
          CntLeadLine(
            positionsLead(const [
              (name: 'Ações BR', weightPct: 43.5),
              (name: 'FIIs', weightPct: 21.8),
            ]),
          ),
          CntLeadLine(
            assetLead(
              CntHighWater.of(
                3,
                (i) => const [100.0, 95.0, 92.1][i],
                date: (i) => DateTime(2026, 9 + i, 28),
              ),
              crossingDays: 95,
            ),
          ),
        ]),
      ),
      (
        'Com rótulo',
        CntLeadLine(
          newsHeadlineLead('Juros em queda favorecem fundos imobiliários'),
          label: aiLeadLabel,
        ),
      ),
      (
        'Celular',
        StoryPhone(
          CntLeadLine(
            riskLead(
              diversification: 'Moderada',
              positions: 9,
              topThreePct: 67,
            ),
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntAmount',
    StoryFamily.data,
    'Valor em dinheiro como dado principal. Símbolo e centavos em segundo plano.\n'
        'Preço de mercado é público: use masked: false.',
    (_) => [
      (
        'Do maior ao menor',
        storyColumn([
          for (final size in CntAmountSize.values)
            CntAmount(184213.56, size: size),
        ]),
      ),
      (
        'Curto, sem centavos, em dólar e com oito casas',
        storyRow(const [
          CntAmount(184213.56, compact: true),
          CntAmount(1240000, compact: true),
          CntAmount(2100000000, compact: true),
          CntAmount(184213.56, showCents: false),
          CntAmount(-1240, currency: CntCurrency.usd),
          CntAmount(.0425, decimals: 8, size: CntAmountSize.body),
        ]),
      ),
      (
        'Com sinal e com cor',
        storyRow(const [
          CntAmount(1240, signed: true, tone: true),
          CntAmount(-1240, signed: true, tone: true),
          CntAmount(0, signed: true, tone: true),
        ]),
      ),
      (
        'Oculto, sem dado e carregando',
        storyRow(const [
          CntAmount(184213.56, masked: true),
          CntAmount(null),
          CntAmount(null, loading: true),
        ]),
      ),
      (
        'Sem largura: passa para a forma curta',
        storyNatural(
          const SizedBox(width: _column, child: CntAmount(12184213.56)),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntDelta',
    StoryFamily.data,
    'Variação com seta e sinal, para a cor nunca ser a única diferença.\n'
        'Peso de uma classe usa neutral: subir não é bom nem ruim.',
    (_) => [
      for (final (label, variant) in const [
        ('Texto', CntDeltaVariant.text),
        ('Sobre fundo suave', CntDeltaVariant.pill),
        ('Em tabela densa, sem seta', CntDeltaVariant.inline),
      ])
        (
          label,
          storyRow([
            CntDelta(2.14, variant: variant),
            CntDelta(-.82, variant: variant),
            CntDelta(0, variant: variant),
            CntDelta(2.14, variant: variant, neutral: true),
            CntDelta(null, variant: variant),
          ]),
        ),
      (
        'Pontos percentuais, dinheiro, os dois e com período',
        storyRow(const [
          CntDelta.points(5.8),
          CntDelta.money(-310.5),
          CntDelta.money(1240, percent: 2.14),
          CntDelta(.68, period: 'hoje'),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntRollingNumber',
    StoryFamily.data,
    'Só os algarismos que mudam rolam, e só com a tela já montada.\n'
        'Patrimônio e cotação. Em tabela, nunca.',
    (_) => [
      (
        'Toque para mudar o valor',
        storyNatural(
          StoryValue<double>(
            100,
            (value, set) => Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CntSpace.x4,
              children: [
                CntRollingNumber(
                  value,
                  format: (value) => CntFormat.decimal(value),
                  flash: true,
                ),
                CntButton.secondary(
                  label: 'Subir',
                  size: CntControlSize.sm,
                  onPressed: () => set(value + 7.35),
                ),
                CntButton.secondary(
                  label: 'Cair',
                  size: CntControlSize.sm,
                  onPressed: () => set(value - 3.18),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntMetric',
    StoryFamily.data,
    'Um número com nome, variação e apoio, solto ou dentro de um card.\n'
        'Sem dado, mostre um travessão e o motivo. Valor nulo é carregando.',
    (_) => const [
      (
        'Principal, um por tela',
        CntMetric.hero(
          label: 'Patrimônio',
          value: CntAmount(428750.42),
          change: CntDelta.money(2905.1, percent: .68, period: 'hoje'),
        ),
      ),
      (
        'Com variação e apoio',
        CntMetric(
          label: 'Resultado',
          value: CntAmount(67550.42, signed: true, tone: true),
          change: CntDelta(18.7, private: true),
          caption: Text('Sobre R\$ 361.200,00 investidos'),
        ),
      ),
      (
        'Com explicação do termo e percentual colorido',
        CntMetric(
          term: CntTerm.rentabilidade,
          value: Text('+21,3%'),
          valueTone: CntTone.positive,
          helpDetail: '21,3% em 12 meses.',
        ),
      ),
      (
        'Leva a uma tela',
        CntMetric(
          label: 'Renda em 12 meses',
          value: CntAmount(29840),
          onTap: storyNoop,
        ),
      ),
      (
        'Sem dado',
        CntMetric(
          label: 'Volat.',
          value: CntAmount(null),
          caption: Text('Sem cotação'),
        ),
      ),
      (
        'Carregando',
        CntMetric(
          label: 'Patrimônio',
          value: null,
          loadingArea: SkeletonArea.overview,
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntKpiCard',
    StoryFamily.data,
    'CntMetric dentro do próprio card, para a fileira de indicadores.\n'
        'Um destaque por fileira.',
    (_) => [
      for (final (label, tone, value) in const <(String, CntCardTone, Widget?)>[
        ('Normal', CntCardTone.standard, CntAmount(361200)),
        ('Destaque, com ícone', CntCardTone.featured, CntAmount(428750.42)),
        ('Dentro de outro card', CntCardTone.inset, CntAmount(361200)),
        ('Carregando', CntCardTone.standard, null),
      ])
        (
          label,
          CntKpiCard(
            label: 'Valor investido',
            icon: LucideIcons.landmark,
            tone: tone,
            value: value,
            loadingArea: SkeletonArea.overview,
            change: const CntDelta(2.4, period: 'no mês'),
            caption: const Text('18 ativos'),
          ),
        ),
      (
        'Leva a uma tela',
        const CntKpiCard(
          label: 'Valor investido',
          value: CntAmount(361200),
          onTap: storyNoop,
        ),
      ),
      (
        'Carregando dentro de outra superfície',
        const CntKpiCard(
          label: 'Valor investido',
          value: null,
          tone: CntCardTone.inset,
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntStatStrip',
    StoryFamily.data,
    'Indicadores numa faixa, separados por divisores, sem card próprio.\n'
        'Sem largura, vira duas colunas e depois uma.',
    (_) {
      const strip = CntStatStrip(
        children: [
          CntMetric(
            label: 'Recebido no mês',
            value: CntAmount(2486.4),
            change: CntDelta(12.4, private: true),
          ),
          CntMetric(label: 'A receber', value: CntAmount(918.2)),
          CntMetric(label: 'Média mensal', value: CntAmount(2210.07)),
        ],
      );
      return [
        ('Largo', strip),
        ('Celular', const StoryPhone(strip)),
        (
          'Em área larga, com limite por item',
          StoryStage(
            size: const Size(1600, 120),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(CntSpace.x6),
              child: CntStatStrip(
                maxItemWidth: CntStatStrip.itemMax,
                children: strip.children,
              ),
            ),
          ),
        ),
      ];
    },
  ),
  CatalogStory(
    'CntKeyValue',
    StoryFamily.data,
    'Rótulo e valor. Em grupo, use CntKeyValueList, que põe os divisores.\n'
        'Copiar é só para o que não é valor da carteira.',
    (_) => const [
      (
        'Grupo com ajuda, cópia, variação e total',
        CntKeyValueList(
          children: [
            CntKeyValue(
              label: 'Preço sobre lucro',
              term: CntTerm.precoLucro,
              value: Text('8,42'),
            ),
            CntKeyValue(
              label: 'CNPJ',
              value: Text('00.000.000/0001-91'),
              copyText: '00.000.000/0001-91',
            ),
            CntKeyValue(label: 'Resultado', value: CntDelta(4.2)),
            CntKeyValue(
              label: 'Total',
              value: CntAmount(18420.5),
              kind: CntKeyValueKind.emphasis,
            ),
          ],
        ),
      ),
      (
        'Com pontilhado',
        CntKeyValue(label: 'Corretagem', value: CntAmount(12.9), leader: true),
      ),
      (
        'Valor abaixo',
        CntKeyValue(
          label: 'Preço médio',
          value: CntAmount(38.4),
          kind: CntKeyValueKind.stacked,
        ),
      ),
    ],
    covers: ['CntKeyValueList'],
  ),
  CatalogStory(
    'CntCardIcon',
    StoryFamily.data,
    'Ícone de apoio no canto de um card.\n'
        'Não carrega sentido sozinho: o nome do card já diz tudo.',
    (context) => [
      (
        'Normal, destaque, pequeno e com cor',
        storyRow([
          const CntCardIcon(LucideIcons.wallet),
          const CntCardIcon(LucideIcons.wallet, featured: true),
          const CntCardIcon(LucideIcons.wallet, small: true),
          CntCardIcon(LucideIcons.wallet, color: context.cnt.positive),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntMetricGrid',
    StoryFamily.data,
    'Indicadores repetidos por linha no celular, sempre no mesmo ritmo.\n'
        'A coluna sem dado continua no lugar.',
    (context) {
      Widget grid({double? max}) => CntMetricGrid(
        maxItemWidth: max,
        children: [
          for (final (label, value) in [
            ('Saldo', 'R\$ 18.420'),
            ('Resultado', '+4,2%'),
            ('Peso', '12,1%'),
            ('Renda', '—'),
          ])
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.cntText.caption),
                Text(value, style: context.cntText.bodyStrong),
              ],
            ),
        ],
      );
      return [
        ('Largo', grid()),
        ('Celular', StoryPhone(grid())),
        ('Com limite por item, à esquerda', grid(max: 120)),
      ];
    },
  ),
  CatalogStory(
    'CntTableHeader',
    StoryFamily.data,
    'Cabeçalho de tabela, com o mesmo recuo das linhas.\n'
        'Textos à esquerda, números à direita.',
    (context) => [
      (
        'Três colunas',
        CntTableHeader(
          inset: CntSpace.x3,
          child: _columns([
            for (final label in ['Ativo', 'Saldo', 'Hoje'])
              Text(label, style: CntTableHeader.style(context)),
          ]),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntSortHeading',
    StoryFamily.data,
    'Título de coluna que ordena. A seta fica do lado de dentro.\n'
        'Só a coluna ativa mostra a direção.',
    (_) => [
      (
        'Inativa, crescente, decrescente e com explicação',
        storyRow([
          for (final heading in const [
            CntSortHeading(
              label: 'Saldo',
              active: false,
              ascending: false,
              onPressed: storyNoop,
            ),
            CntSortHeading(
              label: 'Saldo',
              active: true,
              ascending: true,
              onPressed: storyNoop,
            ),
            CntSortHeading(
              label: 'Saldo',
              active: true,
              ascending: false,
              onPressed: storyNoop,
            ),
            CntSortHeading(
              label: 'Resultado',
              term: CntTerm.resultadoSobreCusto,
              active: false,
              ascending: false,
              onPressed: storyNoop,
            ),
          ])
            SizedBox(width: _column, child: heading),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntDataGrid',
    StoryFamily.data,
    'Tabela densa do computador, com linhas de 32 px e uma parada de Tab.\n'
        'Mostra as colunas que cabem. As demais ficam no aviso do cabeçalho.',
    (_) {
      CntDataGrid<(String, String, double, double, double)> grid({
        bool masked = false,
        bool loading = false,
        String? selected,
        bool wide = false,
      }) => CntDataGrid(
        label: 'Posições',
        rows: _bench,
        rowId: (row) => row.$1,
        leadingLabel: 'Ativo',
        leading: (context, row) => Text.rich(
          TextSpan(
            text: row.$1,
            style: context.cntText.labelStrong,
            children: [
              TextSpan(text: '  ${row.$2}', style: context.cntText.label),
            ],
          ),
        ),
        leadingSpoken: (row) => '${row.$1}, ${row.$2}',
        leadingTotal: const Text('4 ativos'),
        columns: [
          CntGridColumn(
            id: 'hoje',
            label: 'Hoje',
            group: 'Preço',
            width: 88,
            cell: (context, row) => CntDelta(
              row.$3,
              variant: CntDeltaVariant.inline,
              style: DefaultTextStyle.of(context).style,
            ),
            spoken: (row) => '${row.$3}',
          ),
          CntGridColumn(
            id: 'rendimento',
            label: 'Rendimento',
            group: 'Fundamentos',
            width: 112,
            cell: (_, row) => Text(CntFormat.percent(row.$4)),
            spoken: (row) => CntFormat.percent(row.$4),
            bar: (row) => row.$4,
            total: Text(CntFormat.percent(7.42)),
          ),
          if (wide)
            for (final label in ['Custo', 'Proventos', 'Volat.'])
              CntGridColumn(
                id: label,
                label: label,
                group: 'Posição',
                width: 124,
                cell: (_, _) => const CntGridMissing(),
                spoken: (_) => 'sem dado',
              ),
          CntGridColumn(
            id: 'saldo',
            label: 'Saldo',
            group: 'Posição',
            width: 132,
            cell: (_, row) => CntGridMoney(row.$5, masked: masked),
            spoken: (row) => CntGridMoney.spoken(row.$5, masked: masked),
            total: CntGridMoney(1284390.4, masked: masked),
          ),
        ],
        sortedBy: 'saldo',
        selectedId: selected,
        loading: loading,
        onSort: storyNoop,
        onOpen: storyNoop,
      );
      Widget sized(Widget child) =>
          SizedBox(height: CntSize.benchRow * 7, child: child);
      return [
        ('Com a linha aberta ao lado', sized(grid(selected: 'LUME11'))),
        ('Valores ocultos', sized(grid(masked: true))),
        ('Mais colunas do que cabem', sized(grid(wide: true))),
        ('Carregando', sized(grid(loading: true))),
      ];
    },
    covers: ['CntGridMoney', 'CntGridMissing'],
  ),
  CatalogStory(
    'CntDataRow',
    StoryFamily.data,
    'Linha de tabela com o recuo do cabeçalho.\n'
        'A divisória fica dentro da linha, e a largura das colunas não muda.',
    (context) {
      final t = context.cntText;
      Widget line(int i) => _columns([
        Text(_positions[i].$1, style: t.bodyStrong),
        CntMaskedValue(_positions[i].$3, style: t.bodyStrong),
        CntDelta(_positions[i].$4, variant: CntDeltaVariant.pill, decimals: 1),
      ]);
      return [
        (
          'Normal, selecionada e última',
          Column(
            children: [
              for (final i in [0, 1, 2])
                CntDataRow(
                  inset: CntSpace.x3,
                  selected: i == 1,
                  divider: i < 2,
                  onTap: storyNoop,
                  child: line(i),
                ),
            ],
          ),
        ),
        (
          'Que abre: fechada e aberta',
          Column(
            children: [
              for (final i in [0, 1])
                CntDataRow(
                  inset: CntSpace.x3,
                  onTap: storyNoop,
                  expanded: i == 1,
                  detail: const CntKeyValue(
                    label: 'Preço médio',
                    value: CntAmount(38.4),
                  ),
                  child: line(i),
                ),
            ],
          ),
        ),
        (
          'Densa, sem clique',
          Column(
            children: [
              for (final i in [0, 1])
                CntDataRow(inset: CntSpace.x3, dense: true, child: line(i)),
            ],
          ),
        ),
      ];
    },
  ),
  CatalogStory(
    'CntRecord',
    StoryFamily.data,
    'Item de lista: imagem, nome, apoio e valor.\n'
        'O valor desce de linha antes de espremer o nome.',
    (context) => [
      ('Completo', _record(_positions[0])),
      ('Celular', StoryPhone(_record(_positions[1]))),
      (
        'Valor longo, sem espaço ao lado',
        StoryPhone(
          CntRecord(
            minInlineWidth: 400,
            title: Text(
              'Juros sobre capital próprio',
              style: context.cntText.bodyStrong,
            ),
            subtitle: Text('13 jun. 2025', style: context.cntText.label),
            trailing: Text(
              'R\$ 1.248.310,55',
              style: context.cntText.bodyStrong,
            ),
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntPagedList',
    StoryFamily.data,
    'Lista longa: páginas a partir de 768 px e lotes no celular.\n'
        'Filtro sem resultado mostra a saída, não uma lista vazia.',
    (_) {
      Widget list(List<int> items) => CntPagedList<int>(
        items: items,
        pageSize: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        onClearFilters: storyNoop,
        itemBuilder: (_, i, _) => _record(_positions[i % 3]),
      );
      final items = List.generate(8, (i) => i);
      return [
        ('Com páginas', list(items)),
        ('Celular, com lotes', StoryPhone(list(items))),
        ('Sem resultado', list(const [])),
        (
          'Carregando',
          CntPagedList<int>(
            items: const [],
            pageSize: 3,
            loading: true,
            itemBuilder: (_, i, _) => _record(_positions[i]),
          ),
        ),
        (
          'Falha',
          CntPagedList<int>(
            items: const [],
            error: 'os proventos',
            onRetry: storyNoop,
            itemBuilder: (_, i, _) => _record(_positions[i]),
          ),
        ),
        (
          'Com cabeçalho e total',
          CntPagedList<int>(
            items: const [0, 1],
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            header: const CntTableHeader(child: Text('Posições')),
            footer: const CntKeyValue(
              label: 'Total',
              value: CntAmount(18420.5),
              kind: CntKeyValueKind.emphasis,
            ),
            itemBuilder: (_, i, _) => _record(_positions[i]),
          ),
        ),
      ];
    },
    covers: ['CntStickyEdges'],
  ),
  CatalogStory(
    'CntAssetCell',
    StoryFamily.data,
    'Logotipo, código e nome: a primeira coluna de toda lista de ativos.\n'
        'Nome cortado aparece inteiro no tooltip.',
    (context) => [
      for (final (label, size) in const [
        ('Uma linha', CntAssetCellSize.sm),
        ('Duas linhas', CntAssetCellSize.md),
        ('Cabeçalho do ativo', CntAssetCellSize.lg),
      ])
        (
          label,
          CntAssetCell(
            ticker: 'LUME11',
            name: 'Lume Logística',
            size: size,
            accentColor: context.cnt.assetClassColor('FIIs'),
          ),
        ),
      (
        'Nome longo e sem nome',
        storyRow(const [
          SizedBox(
            width: _column,
            child: CntAssetCell(
              ticker: 'WEGE3',
              name: 'Fundo Horizonte de Investimento Imobiliário',
            ),
          ),
          SizedBox(
            width: _column,
            child: CntAssetCell(ticker: 'WEGE3'),
          ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntAssetLogo',
    StoryFamily.data,
    'Logotipo do ativo. Sem imagem, mostra as iniciais.\n'
        'No catálogo não há rede, então só aparecem as iniciais.',
    (context) => [
      (
        'Três tamanhos, com cor e renda fixa',
        storyRow([
          const CntAssetLogo(ticker: 'WEGE3', size: CntSize.logoSm),
          const CntAssetLogo(ticker: 'WEGE3', size: CntSize.logoMd),
          const CntAssetLogo(ticker: 'WEGE3', size: CntSize.logoLg),
          CntAssetLogo(
            ticker: 'LUME11',
            accentColor: context.cnt.assetClassColor('FIIs'),
          ),
          const CntAssetLogo(ticker: 'CDB Banco Exemplo'),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntMarketValue',
    StoryFamily.data,
    'Dado público de mercado, com a unidade certa.\n'
        'Valor da carteira usa CntMaskedValue, que pode ser escondido.',
    (_) => [
      (
        'Unidades e ausência',
        storyRow(const [
          CntMarketValue(
            label: 'Preço',
            value: 34.2,
            unit: CntMarketUnit.brl,
            showLabel: true,
          ),
          CntMarketValue(
            label: 'Preço',
            value: 512.38,
            unit: CntMarketUnit.usd,
            showLabel: true,
          ),
          CntMarketValue(
            label: 'P/L',
            value: 12.4,
            unit: CntMarketUnit.multiple,
            showLabel: true,
          ),
          CntMarketValue(
            label: 'DY',
            value: 6.8,
            unit: CntMarketUnit.percent,
            showLabel: true,
          ),
          CntMarketValue(
            label: 'P/VP',
            value: null,
            unit: CntMarketUnit.multiple,
            showLabel: true,
          ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntMaskedValue',
    StoryFamily.data,
    'Todo valor da carteira passa por aqui e some com os valores ocultos.\n'
        'Use o controle global do catálogo para ver o estado oculto.',
    (context) => [
      (
        'Texto comum e indicador',
        storyRow([
          const CntMaskedValue('R\$ 1.248,30'),
          CntMaskedValue('R\$ 428.750,42', style: context.cntText.kpi),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntBadge',
    StoryFamily.data,
    'Selo de até três palavras. O texto diz tudo e a cor só reforça.\n'
        'Estado de dado usa CntBadge.status, com o tom e o desenho do mapa.',
    (_) => [
      for (final (label, variant) in const [
        ('Fundo suave', CntBadgeVariant.soft),
        ('Só borda', CntBadgeVariant.outline),
        ('Ponto', CntBadgeVariant.dot),
      ])
        (
          label,
          storyRow([
            for (final (tone, text) in const [
              (CntTone.neutral, 'Neutro'),
              (CntTone.brand, 'Marca'),
              (CntTone.positive, 'Positivo'),
              (CntTone.negative, 'Negativo'),
              (CntTone.warning, 'Atenção'),
              (CntTone.info, 'Informação'),
            ])
              CntBadge(text, tone: tone, variant: variant),
          ]),
        ),
      (
        'Com ícone',
        storyRow(const [
          CntBadge('Destaque', tone: CntTone.brand, icon: LucideIcons.star),
        ]),
      ),
      (
        'Mapa de estados',
        storyRow([
          for (final status in CntStatus.values) CntBadge.status(status),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntCount',
    StoryFamily.data,
    'Quantos itens há num filtro, numa aba ou num botão.\n'
        'O ponto diz só que há algo aqui.',
    (_) => [
      for (final (label, tone) in const [
        ('Neutro', CntCountTone.neutral),
        ('Marca', CntCountTone.brand),
        ('Alerta', CntCountTone.alert),
      ])
        (
          label,
          storyRow([
            CntCount(3, tone: tone),
            CntCount(42, tone: tone),
            CntCount(128, tone: tone),
            CntCount.dot(tone: tone),
          ]),
        ),
      (
        'Num botão',
        storyRow(const [
          CntIconButton(
            icon: LucideIcons.bell,
            tooltip: '3 alertas',
            onPressed: storyNoop,
            badge: CntCount(3, tone: CntCountTone.alert),
          ),
          CntIconButton(
            icon: LucideIcons.bell,
            tooltip: 'Há alertas novos',
            onPressed: storyNoop,
            badge: CntCount.dot(),
          ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntProgress',
    StoryFamily.data,
    'Andamento até uma meta, ou o peso de um item na lista.\n'
        'Com valores ocultos, a barra de peso some e a de andamento fica.',
    (context) => [
      (
        'Com meta e detalhe',
        const CntProgress(
          .15,
          label: 'Meta de patrimônio',
          detail: CntMaskedValue('R\$ 184 mil de R\$ 1,2 mi · 15%'),
          target: .6,
        ),
      ),
      (
        'Acima de 100%',
        const CntProgress(
          1.24,
          label: 'Limite de vendas do mês',
          detail: Text('R\$ 24,8 mil de R\$ 20 mil · 124%'),
          tone: CntTone.warning,
          target: 1,
        ),
      ),
      (
        'Tons',
        storyColumn([
          for (final tone in CntTone.values)
            CntProgress(.6, label: 'Andamento', tone: tone),
        ]),
      ),
      (
        'Peso, relativo ao maior',
        storyColumn([
          for (final (name, weight, text) in const [
            ('Ações BR', 42.0, '42,0% da carteira'),
            ('FIIs', 27.5, '27,5% da carteira'),
            ('Cripto', 3.1, '3,1% da carteira'),
          ])
            CntProgress.weight(
              weight,
              max: 42,
              text: text,
              color: context.cnt.assetClassColor(name),
            ),
        ]),
      ),
      (
        'Em tabela e sem saber quanto falta',
        storyColumn(const [
          CntProgress(.4, label: 'Andamento', mini: true),
          CntProgress(null, label: 'Lendo o arquivo'),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntSplitBar',
    StoryFamily.data,
    'Um todo em duas a quatro partes, com a legenda abaixo.\n'
        'Parte muito pequena continua visível, e a legenda diz o valor real.',
    (context) {
      final c = context.cnt;
      return [
        (
          'Duas partes, com valor',
          CntSplitBar(
            parts: [
              CntSplitPart(
                label: 'Posições atuais',
                value: 18240,
                color: c.primary,
                text: 'R\$ 18.240,00',
              ),
              CntSplitPart(
                label: 'Fora da carteira',
                value: 2110,
                color: c.textTertiary,
                text: 'R\$ 2.110,00',
              ),
            ],
          ),
        ),
        (
          'Três partes, uma muito pequena',
          CntSplitBar(
            private: false,
            parts: [
              CntSplitPart(label: 'Altas', value: 812, color: c.positive),
              CntSplitPart(label: 'Estáveis', value: 3, color: c.textTertiary),
              CntSplitPart(label: 'Quedas', value: 420, color: c.negative),
            ],
          ),
        ),
      ];
    },
  ),
  CatalogStory(
    'CntLegend',
    StoryFamily.data,
    'Nome de cada série, com a mesma marca que ela tem no gráfico.\n'
        'Tocar num item isola a série. Tocar de novo traz todas de volta.',
    (context) {
      final c = context.cnt;
      final items = [
        CntLegendItem(
          label: 'Ações',
          color: c.assetClassColor('Ações BR'),
          value: 'R\$ 18.240,00',
          percent: '62,1%',
        ),
        CntLegendItem(
          label: 'FIIs',
          color: c.assetClassColor('FIIs'),
          value: 'R\$ 11.130,00',
          percent: '37,9%',
        ),
      ];
      return [
        ('Em linha', CntLegend(items: items)),
        ('Em lista', CntLegend(items: items, layout: CntLegendLayout.list)),
        (
          'Marcas: linha, tracejada, área e a receber',
          CntLegend(
            items: [
              CntLegendItem(
                label: 'Carteira',
                color: c.primary,
                mark: CntLegendMark.line,
              ),
              CntLegendItem(
                label: 'CDI',
                color: c.textSecondary,
                mark: CntLegendMark.line,
                dash: const [4, 3],
              ),
              CntLegendItem(
                label: 'Recebido',
                color: c.primary,
                mark: CntLegendMark.square,
              ),
              CntLegendItem(
                label: 'A receber',
                color: c.primary,
                mark: CntLegendMark.square,
                hatched: true,
              ),
            ],
          ),
        ),
        (
          'Com uma série isolada',
          StoryValue<int?>(
            0,
            (value, set) =>
                CntLegend(items: items, isolated: value, onIsolate: set),
          ),
        ),
        (
          'Escala',
          storyNatural(CntLegendScale(colors: [c.elevated, c.primary])),
        ),
      ];
    },
    covers: ['CntLegendScale'],
  ),
  CatalogStory(
    'CntQuoteTile',
    StoryFamily.data,
    'Cotação de um índice ou ativo: cartão, linha ou ficha.\n'
        'É dado público e não se esconde.',
    (context) {
      String points(double value) => CntFormat.points(value);
      const tiles = [
        CntQuoteTile(
          label: 'PETR4',
          name: 'Petrobras PN',
          price: 38.42,
          change: 1.24,
          freshness: CntFreshness.delayed('Há 3 min'),
        ),
        CntQuoteTile(
          label: 'VALE3',
          name: 'Vale ON',
          price: 61.07,
          change: -.82,
          selected: true,
          onTap: storyNoop,
        ),
        CntQuoteTile(
          label: 'ALFA3',
          name: 'Alfa Energia',
          price: 34.2,
          previous: true,
        ),
        CntQuoteTile(label: 'BETA4', name: 'Beta Bancos', price: null),
        CntQuoteTile(
          label: 'LUME11',
          name: 'Lume Logística',
          price: null,
          loading: true,
        ),
      ];
      return [
        (
          'Cartão: atual, escolhido, anterior, sem dado e carregando',
          storyRow([
            for (final tile in tiles)
              SizedBox(width: CntQuoteTile.minWidth, child: tile),
          ]),
        ),
        (
          'Linha',
          Column(
            children: [
              CntQuoteTile.row(
                label: 'IBOV',
                name: 'Ibovespa',
                price: 131420,
                format: points,
                change: .68,
                onTap: storyNoop,
              ),
              CntQuoteTile.row(
                label: 'IFIX',
                name: 'Fundos imobiliários',
                price: 3312,
                format: points,
                change: 0,
                freshness: const CntFreshness.closed(),
              ),
            ],
          ),
        ),
        (
          'Linha com preço longo: o nome cede o espaço',
          const SizedBox(
            width: CntPageScaffold.asideMin,
            child: Column(
              children: [
                CntQuoteTile.row(
                  label: 'BTC',
                  name: 'Bitcoin negociado em reais',
                  price: 523480,
                  change: -2.1,
                  onTap: storyNoop,
                ),
                CntQuoteTile.row(
                  label: 'BRK.A',
                  name: 'Berkshire Hathaway Inc. Class A',
                  price: 742150.25,
                  format: CntFormat.usd,
                  change: .4,
                  onTap: storyNoop,
                ),
              ],
            ),
          ),
        ),
        (
          'Ficha',
          storyRow(const [
            CntQuoteTile.chip(label: 'PETR4', change: 1.24, onTap: storyNoop),
            CntQuoteTile.chip(
              label: 'VALE3',
              change: -.82,
              selected: true,
              onTap: storyNoop,
            ),
            CntQuoteTile.chip(label: 'BETA4', change: null),
          ]),
        ),
      ];
    },
  ),
  CatalogStory(
    'CntFreshness',
    StoryFamily.data,
    'De quando é o dado. O tooltip traz a fonte e o horário exato.\n'
        'O ponto do preço ao vivo faz uma onda a cada atualização.',
    (_) => [
      (
        'Ao vivo: toque para atualizar',
        storyNatural(
          StoryValue<int>(
            0,
            (value, set) => Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CntSpace.x4,
              children: [
                CntFreshness.live(revision: value),
                CntButton.secondary(
                  label: 'Atualizar',
                  size: CntControlSize.sm,
                  onPressed: () => set(value + 1),
                ),
              ],
            ),
          ),
        ),
      ),
      (
        'Com atraso, desatualizado e fechado',
        storyRow(const [
          CntFreshness.delayed('Há 3 min', detail: 'B3, 26/12/2026 14:02'),
          CntFreshness.delayed('Fechamento de 26/12'),
          CntFreshness.stale('14:02'),
          CntFreshness.closed(),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntUserAvatar',
    StoryFamily.data,
    'Foto da conta Google ou iniciais.\n'
        'As iniciais aparecem também quando a foto falha.',
    (_) => [
      (
        'Pequeno, normal, grande e sem nome',
        storyRow(const [
          CntUserAvatar(initials: 'BR', size: CntSize.avatarSm),
          CntUserAvatar(initials: 'BR'),
          CntUserAvatar(initials: 'M', size: CntSize.logoLg),
          CntUserAvatar(initials: ''),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntTermHelp',
    StoryFamily.data,
    'O sublinhado pontilhado diz que o termo tem explicação.\n'
        'Abre um balão no computador e uma folha no celular.',
    (context) => [
      (
        'Indicador inteiro',
        Align(
          alignment: Alignment.centerLeft,
          child: CntTermHelp(
            term: CntTerm.rendimento12m,
            detail: '7,4% nos últimos 12 meses.',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CntTermLabel(
                  CntTerm.rendimento12m.label,
                  style: context.cntText.label,
                ),
                Text('7,4%', style: context.cntText.kpi),
              ],
            ),
          ),
        ),
      ),
      (
        'Ao lado de um título de coluna',
        Row(
          children: [
            Text('Resultado', style: CntTableHeader.style(context)),
            const CntTermHelpButton(CntTerm.resultadoSobreCusto),
          ],
        ),
      ),
    ],
    covers: ['CntTermHelpButton', 'CntTermLabel'],
  ),
];
