import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/tax_report.dart';
import '../../domain/services/tax_listed_funds.dart';
import 'tax_data.dart';
import 'tax_copy.dart';

/// Selectable text, embedded fonts and repeated table headings. Never serialize
/// the reconciliation template, owner, transaction IDs or the fiscal settings.
Future<Uint8List> taxPdf(TaxData report) async {
  final theme = pw.ThemeData.withFont(
    base: pw.Font.ttf(
      await rootBundle.load('assets/fonts/IBMPlexSans-Regular.ttf'),
    ),
    bold: pw.Font.ttf(
      await rootBundle.load('assets/fonts/IBMPlexSans-SemiBold.ttf'),
    ),
  );
  return _Book(report, theme).write();
}

class _Book {
  _Book(this.report, this.theme);
  final TaxData report;
  final pw.ThemeData theme;
  late final int year = report['year'] as int;
  late final int exercise = report['exercise'] as int;
  late final String cut =
      report['asOf']?.toString().split('-').reversed.join('/') ?? '31/12/$year';
  late final bool partial = cut != '31/12/$year';
  late final doc = pw.Document(
    title: 'IRPF $exercise | Comprei no Topo',
    author: 'Comprei no Topo',
  );
  // O papel é claro nos dois temas do app.
  static PdfColor _color(Color color) => PdfColor.fromInt(color.toARGB32());
  static final _light = CntColors.light;
  final ink = _color(_light.textPrimary),
      muted = _color(_light.textSecondary),
      accent = _color(_light.primary),
      paper = _color(Color.alphaBlend(_light.primarySoft, _light.card)),
      stripe = _color(_light.canvas),
      line = _color(_light.borderSubtle),
      white = PdfColors.white;
  final fmt = NumberFormat('#,##0.00', 'pt_BR');
  String money(Object? v) => v is num ? fmt.format(v) : '—';
  static const _toCheck = 'A conferir';

  /// Em Fundos Listados, valor nulo está a conferir, como na tela.
  String checked(num? v) => v == null ? _toCheck : money(v);
  static const months = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];
  List<TaxData> list(Object? data) =>
      (data as List? ?? const []).cast<TaxData>();
  late final sections = list(report['sections']);
  late final periods = list(report['assessment']?['periods']);
  late final holdings = list(report['assessment']?['holdings']);
  late final listedFunds = [
    for (final p in periods)
      for (final fund in taxListedFundsOf(p))
        (month: months[(p['month'] as int) - 1], fund: fund),
  ];
  List<TaxData> section(String title) =>
      list(sections.where((s) => s['title'] == title).firstOrNull?['rows']);
  TaxData mode(TaxData p, String m) =>
      list(p['balances']).firstWhere((r) => r['mode'] == m, orElse: () => {});
  pw.Widget txt(
    String text, [
    double size = 10,
    PdfColor? color,
    bool bold = false,
  ]) => pw.Text(
    text,
    style: pw.TextStyle(
      color: color ?? ink,
      fontSize: size,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    ),
  );
  pw.Widget space([double n = 10]) => pw.SizedBox(height: n);
  pw.Widget hint(String text) => pw.Container(
    width: double.infinity,
    padding: const pw.EdgeInsets.symmetric(vertical: 9, horizontal: 12),
    decoration: pw.BoxDecoration(
      color: paper,
      border: pw.Border(left: pw.BorderSide(color: accent, width: 2)),
    ),
    child: txt(text, 9.5),
  );
  pw.Widget heading(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 12, bottom: 7),
    child: txt(text, 13, ink, true),
  );

  void chapter(String tag, String title, String intro, List<pw.Widget> rows) {
    doc.addPage(
      pw.MultiPage(
        theme: theme,
        pageFormat: PdfPageFormat.a4.landscape,
        maxPages: 2000,
        margin: const pw.EdgeInsets.fromLTRB(36, 24, 36, 22),
        header: (ctx) => pw.Container(
          margin: const pw.EdgeInsets.only(bottom: 15),
          padding: const pw.EdgeInsets.only(bottom: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: line)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              txt('Comprei no Topo', 12, accent, true),
              txt(
                '$tag    /    IRPF $exercise     •     Ano-calendário $year',
                9,
                muted,
                true,
              ),
            ],
          ),
        ),
        footer: (ctx) => pw.Container(
          padding: const pw.EdgeInsets.only(top: 9),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: line)),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              txt(
                'Uso privado    /    ${partial ? "Parcial" : "Conferência"} até $cut    /    Valores em R\$    /    Sem transmissão ou emissão de DARF',
                8.5,
                muted,
              ),
              txt('${ctx.pageNumber}   /   ${ctx.pagesCount}', 9, accent, true),
            ],
          ),
        ),
        build: (_) => [
          txt(title, 21, ink, true),
          space(5),
          txt(intro, 10, muted),
          space(12),
          ...rows,
        ],
      ),
    );
  }

  pw.Widget table(
    List<String> header,
    List<double> weights,
    List<List<String>> rows, {
    int numeric = 99,
  }) {
    if (rows.isEmpty) {
      return hint(
        'Sem dados vinculados para esta ficha. Confira os informes antes de concluir.',
      );
    }
    pw.TableRow lineOf(List<String> values, int i) => pw.TableRow(
      repeat: i < 0,
      decoration: pw.BoxDecoration(
        color: i < 0
            ? ink
            : i.isEven
            ? stripe
            : white,
      ),
      children: [
        for (final (j, value) in values.indexed)
          pw.Container(
            alignment: j >= numeric
                ? pw.Alignment.centerRight
                : pw.Alignment.centerLeft,
            padding: const pw.EdgeInsets.symmetric(
              vertical: 4.1,
              horizontal: 5,
            ),
            child: pw.Text(
              value,
              textAlign: j >= numeric ? pw.TextAlign.right : pw.TextAlign.left,
              style: pw.TextStyle(
                color: i < 0 ? white : ink,
                fontSize: i < 0 ? 8.1 : 8.6,
                fontWeight: i < 0 ? pw.FontWeight.bold : pw.FontWeight.normal,
              ),
            ),
          ),
      ],
    );
    return pw.Table(
      columnWidths: {
        for (final (i, width) in weights.indexed) i: pw.FlexColumnWidth(width),
      },
      children: [
        lineOf(header, -1),
        for (final (i, row) in rows.indexed) lineOf(row, i),
      ],
    );
  }

  String sum(List<TaxData> items, String k) =>
      items.isEmpty || items.any((x) => x[k] is! num)
      ? '—'
      : money(
          items.fold<int>(0, (v, x) => v + ((x[k] as num) * 100).round()) / 100,
        );
  void cover() {
    final stats = [
      (
        'Vendas em bolsa',
        money(report['annualSalesBrl']),
        'Operações registradas',
      ),
      ('Resultado em bolsa', sum(periods, 'result'), 'Antes das isenções'),
      ('IR calculado', sum(periods, 'estimate'), 'Antes de IRRF e créditos'),
      (
        'Custódia em bolsa',
        '${holdings.length} ativos',
        'Histórico no período',
      ),
    ];
    chapter(
      'GUIA',
      'Imposto de Renda $exercise',
      'Investimentos   /   ${partial ? "Conferência parcial" : "Ano-calendário"} $year   /   Brasil   /   Titular',
      [
        pw.Row(
          children: [
            for (final (i, s) in stats.indexed)
              pw.Expanded(
                child: pw.Container(
                  margin: pw.EdgeInsets.only(right: i == 3 ? 0 : 8),
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: paper,
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      txt(s.$1, 9, muted),
                      space(4),
                      txt(s.$2, 17, accent, true),
                      space(4),
                      txt(s.$3, 8, muted),
                    ],
                  ),
                ),
              ),
          ],
        ),
        space(15),
        hint(
          'Apuração própria com as movimentações disponíveis. Confira as perdas iniciais, taxas, retenções e informes. Um traço indica dado indisponível. O IR calculado é uma estimativa e não indica o valor a pagar.',
        ),
        heading('Roteiro de preenchimento'),
        table(['Ficha', 'O que conferir'], [2.1, 5.9], [
          [
            '01   Isentos e não tributáveis',
            'Dividendos, bonificações, ganhos isentos e outros rendimentos por fonte pagadora.',
          ],
          [
            '02   Tributação exclusiva',
            'Juros sobre capital próprio e demais rendimentos líquidos pelos informes.',
          ],
          [
            '03   Bens e direitos',
            'Quantidade, custo médio, saldos nas duas datas e campos para conferir no informe.',
          ],
          [
            '04   Comuns e day trade',
            'Ganhos por mês, isenções, perdas anteriores e retenções por modalidade.',
          ],
          [
            '05   Fundos imobiliários',
            'Resultados de FIIs, prejuízos a compensar e base de cálculo mensal.',
          ],
          if (listedFunds.isNotEmpty)
            [
              '05   Fundos Listados',
              'Ganho isento de FI-Infra e vendas de fundos sem regra, a conferir.',
            ],
          [
            '06   Imposto pago ou retido',
            'IRRF, comprovantes de DARF e diferenças antes de transmitir.',
          ],
          [
            '07   Copia e Cola',
            'Descrições selecionáveis, campos separados e modelos por classe de ativo.',
          ],
          [
            'Anexo   Conferência',
            'Método, fontes da Receita, eventos societários e memória das operações da carteira.',
          ],
        ]),
        space(13),
        txt('Escopo', 11, accent, true),
        space(4),
        txt(
          'Guia auxiliar para pessoa física residente no Brasil. As estimativas estão antes de créditos e pagamentos. Não deduza a mesma retenção duas vezes. Consulte também contas em corretoras, renda fixa, exterior e ativos fora desta carteira.',
          9.5,
          muted,
        ),
      ],
    );
  }

  void income(bool exempt) {
    final common = periods.map((p) => mode(p, 'common')).toList();
    final rows = section('Rendimentos').where((r) {
      final k = r['origin']?['kind'];
      return exempt ? k == 'Dividendo' : k == 'JCP';
    }).toList();
    final bonus = section('Eventos')
        .where((r) => r['origin']?['kind'] == 'Bonificação');
    // Prejuízo não é rendimento. Ganho nulo está a conferir e continua à vista.
    final exemptFunds = listedFunds.where(
      (row) =>
          row.fund.rule == TaxListedRule.exempt && (row.fund.exempt ?? 1) > 0,
    );
    chapter(
      exempt ? '01  RENDIMENTOS' : '02  RENDIMENTOS',
      exempt
          ? 'Rendimentos isentos e não tributáveis'
          : 'Tributação exclusiva ou definitiva',
      exempt
          ? 'Verifique o enquadramento de cada rendimento no informe do pagador. Ganhos em bolsa e proventos são apurados separadamente.'
          : 'Confira a natureza e o valor líquido de cada fonte. O resgate de uma aplicação inclui principal e pode incluir rendimento.',
      [
        if (exempt) ...[
          hint(
            'Ganho isento estimado em ações à vista   /   R\$ ${sum(common, "exempt")}. A faixa mensal considera apenas as alienações elegíveis até R\$ 20 mil. As operações intradiárias ficam separadas.',
          ),
          if (common.any((r) => (r['exempt'] as num? ?? 0) > 0)) ...[
            heading('Ganhos isentos em bolsa'),
            table(
              [
                'Competência',
                'Vendas comuns¹',
                'Resultado comum¹',
                'Ganho isento',
              ],
              [1.3, 1.5, 1.6, 1.5],
              [
                for (final p in periods)
                  for (final b in [mode(p, 'common')])
                    if ((b['exempt'] as num? ?? 0) > 0)
                      [
                        months[(p['month'] as int) - 1],
                        money(b['sales']),
                        money(b['result']),
                        money(b['exempt']),
                      ],
              ],
              numeric: 1,
            ),
            space(4),
            txt(
              '¹ Os totais comuns incluem também operações que não participam da faixa de isenção. Consulte a ficha 04 e a memória dos negócios.',
              9,
              muted,
            ),
          ],
          if (exemptFunds.isNotEmpty) ...[
            heading('Ganhos isentos em Fundos Listados'),
            table(
              ['Competência', 'Vendas', 'Resultado', 'Ganho isento'],
              [1.3, 1.5, 1.6, 1.5],
              [
                for (final (:month, :fund) in exemptFunds)
                  [
                    month,
                    checked(fund.sales),
                    checked(fund.result),
                    checked(fund.exempt),
                  ],
              ],
              numeric: 1,
            ),
            space(4),
            txt(
              'Vendas de FI-Infra, fora da faixa de isenção de ações. Este ganho não está no valor de ações à vista.',
              9,
              muted,
            ),
          ],
          if (bonus.isNotEmpty) ...[
            heading('Bonificações registradas'),
            table(
              ['Evento', 'Custo de aquisição a conferir no aviso da empresa'],
              [2, 6],
              [
                for (final r in bonus)
                  [r['title'] as String, r['detail'] as String],
              ],
            ),
            space(4),
            txt(
              'Confira eventos que envolvam units e ações da mesma companhia antes de somar os valores.',
              9,
              muted,
            ),
          ],
        ] else ...[
          hint(
            'Use os informes de bancos e corretoras para separar os juros sobre capital próprio, a renda fixa e os demais rendimentos sujeitos à tributação exclusiva. O IRRF dos negócios de bolsa aparece na ficha 06.',
          ),
          heading('O que extrair do informe'),
          table(
            ['Natureza', 'Valor a localizar', 'Cuidados'],
            [1.8, 2.4, 3.8],
            [
              [
                'Juros sobre capital próprio',
                'Valor líquido por fonte pagadora',
                'Verifique créditos ainda não pagos e a identificação da empresa.',
              ],
              [
                'Renda fixa tributável',
                'Rendimento indicado pela instituição',
                'Separe contratos, vencimentos e resgates. Não use o saldo total como rendimento.',
              ],
              [
                'Fundos de investimento',
                'Rendimento da aplicação no informe',
                'Confira o regime de cada fundo e os impostos já retidos.',
              ],
            ],
          ),
        ],
        heading(
          exempt
              ? 'Dividendos registrados'
              : 'Juros sobre capital próprio registrados',
        ),
        if (rows.isEmpty)
          hint(
            'Sem proventos identificados nesta categoria. Confira os informes de todas as instituições. A ausência de registros não confirma um rendimento de zero.',
          )
        else
          table(
            ['Data', 'Ativo', 'Fonte a conferir', 'Valor no extrato'],
            [1.3, 1.3, 3.3, 1.5],
            [
              for (final r in rows)
                [
                  r['origin']['date']
                          ?.toString()
                          .split('-')
                          .reversed
                          .join('/') ??
                      '—',
                  r['origin']['ticker'] as String? ?? '—',
                  r['origin']['payer'] as String? ??
                      r['origin']['institution'] as String? ??
                      'Conferir informe',
                  money(r['recordedIncome']),
                ],
            ],
            numeric: 3,
          ),
        space(),
        txt(
          exempt
              ? 'Confirme no informe se a distribuição de cada fundo atende aos requisitos de isenção. Confira também as bonificações e os lucros e dividendos do período.'
              : 'O valor no extrato é informativo. Transcreva os rendimentos e o CNPJ conforme os informes. Confira os documentos vinculados no anexo.',
          9,
          muted,
        ),
      ],
    );
  }

  void assets() {
    final last = '31/12/${year - 1}';
    final quantity = NumberFormat('#,##0.######', 'pt_BR');
    chapter(
      '03  PATRIMÔNIO',
      'Bens e direitos',
      'Patrimônio   /   Titular   /   Posições em bolsa pelo custo de aquisição. A cotação atual não entra nos saldos.',
      [
        hint(
          'Confira o saldo inicial com a última declaração. No cadastro de cada ativo, valide a natureza, o código de negociação, o CNPJ, a quantidade e os eventos societários. PM é o custo médio por unidade.',
        ),
        space(),
        table(
          [
            'Ativo',
            'Classe',
            'Quantidade',
            'PM',
            last,
            cut,
            'Variação de custo',
          ],
          [1.2, 1.3, 1, .98, 1.32, 1.32, 1.46],
          [
            for (final h in holdings)
              [
                h['ticker'] as String,
                h['product'] as String,
                h['units'] == null ? '—' : quantity.format(h['units']),
                h['average'] == null ? '—' : quantity.format(h['average']),
                money(h['opening']),
                money(h['closing']),
                h['closing'] == null || h['opening'] == null
                    ? '—'
                    : money(h['closing'] - h['opening']),
              ],
          ],
          numeric: 2,
        ),
        space(),
        txt(
          'Variação de custo inclui compras, baixas e eventos. Posições zeradas preservam o custo de abertura. Um traço indica custo não identificado ou preço médio sem posição aberta.',
          9,
          muted,
        ),
        heading('Como preencher a discriminação'),
        table(['Natureza', 'Campos para verificar'], [1.8, 6], [
          [
            'Ações e units',
            'Quantidade, companhia, CNPJ, ticker, custo e instituição custodiante. Verifique a composição das units.',
          ],
          [
            'Fundos imobiliários',
            'Quantidade de cotas, nome e CNPJ do fundo, ticker e administrador. Revise as amortizações.',
          ],
          [
            'BDRs e outros títulos',
            'Recibos, instituição depositária, natureza e localização aplicáveis conforme o informe.',
          ],
          [
            'Créditos a receber',
            'Confira direitos já constituídos e ainda não pagos no fechamento do ano.',
          ],
        ]),
      ],
    );
  }

  void markets(bool funds) {
    final modeId = funds ? 'fii' : 'common';
    final first = periods.firstOrNull;
    final origin = first == null ? null : mode(first, modeId);
    String initial(String key) {
      final row = first == null ? null : mode(first, key);
      return row?['assumedOpening'] == true
          ? 'a confirmar'
          : money(row?['prior']);
    }

    String net(TaxData row) => row['result'] is num
        ? money(row['result'] - (row['exempt'] ?? 0))
        : '—';
    chapter(
      funds ? '05  RENDA VARIÁVEL' : '04  RENDA VARIÁVEL',
      funds ? 'Fundos imobiliários' : 'Operações comuns e day trade',
      funds
          ? 'Renda Variável   /   Operações em FII ou Fiagro. A projeção inclui apenas FIIs identificados. Confira outros fundos separadamente.'
          : 'Renda Variável   /   Operações Comuns e Day Trade. Confira cada mês e mantenha ganhos isentos separados do resultado tributável.',
      [
        hint(
          'Perda de abertura na carteira · ${initial(modeId)}${funds ? "" : "    /    Day trade · ${initial("day_trade")}"}',
        ),
        space(),
        if (funds)
          table(
            [
              'Mês',
              'Vendas',
              'Custo',
              'Despesas',
              'Resultado',
              'Perda anterior',
              'Usada',
              'A compensar',
              'Base',
              'IR estimado',
            ],
            [.62, 1, 1, .82, 1, 1.13, .91, 1.07, .92, .98],
            [
              for (final p in periods)
                for (final b in [mode(p, modeId)])
                  [
                    months[(p['month'] as int) - 1],
                    money(b['sales']),
                    money(b['cost']),
                    money(b['fees']),
                    money(b['result']),
                    money(b['prior']),
                    money(b['used']),
                    money(b['remaining']),
                    money(b['base']),
                    money(b['estimate']),
                  ],
            ],
            numeric: 1,
          )
        else
          table(
            [
              'Mês',
              'Vendas¹',
              'Isento',
              'Comuns²',
              'Perda usada',
              'Saldo comum',
              'Day trade',
              'Saldo DT',
              'IR estimado',
            ],
            [.63, 1.01, .9, .98, 1.04, 1.1, .96, .94, .97],
            [
              for (final p in periods)
                for (final b in [mode(p, 'common')])
                  for (final dt in [mode(p, 'day_trade')])
                    [
                      months[(p['month'] as int) - 1],
                      money(b['sales']),
                      money(b['exempt']),
                      net(b),
                      money(b['used']),
                      money(b['remaining']),
                      money(dt['result']),
                      money(dt['remaining']),
                      b['estimate'] == null || dt['estimate'] == null
                          ? '—'
                          : money(b['estimate'] + dt['estimate']),
                    ],
            ],
            numeric: 1,
          ),
        space(),
        txt(
          funds
              ? 'Custo inclui despesas na aquisição. A coluna Despesas reúne as de venda. Confira a compensação dos prejuízos e o IRRF nos documentos do período.'
              : '¹ Vendas comuns.   ² Resultado comum após separar a parcela isenta, antes das perdas. DT indica day trade. Confira as units e operações especiais no ReVar.',
          9,
          muted,
        ),
        if (origin?['assumedOpening'] == true ||
            !funds &&
                first != null &&
                mode(first, 'day_trade')['assumedOpening'] == true)
          txt(
            'Na ausência de perda inicial informada, a carteira projeta a partir de zero. Revise o saldo de dezembro anterior.',
            9,
            muted,
          ),
        if (periods.any(
          (p) => list(p['balances']).any((b) => b['estimatedFees'] == true),
        ))
          txt(
            'A projeção inclui despesas estimadas. Substitua pelas despesas da nota.',
            9,
            muted,
          ),
      ],
    );
  }

  /// As vendas que a API apura fora das três modalidades. Sem linhas, não há
  /// ficha.
  void funds() {
    if (listedFunds.isEmpty) return;
    chapter(
      '05  RENDA VARIÁVEL',
      'Fundos Listados por mês',
      'Renda Variável   /   Vendas de FI-Infra e de fundos sem regra de cálculo, separadas das operações comuns, do day trade e dos FIIs.',
      [
        table(
          [
            'Mês',
            'Regra',
            'Vendas',
            'Custo',
            'Despesas',
            'Resultado',
            'Ganho isento',
            'Imposto',
          ],
          [.62, 1.1, 1, 1, .9, 1, 1.1, 1.1],
          [
            for (final (:month, :fund) in listedFunds)
              [
                month,
                fund.rule == TaxListedRule.exempt ? 'FI-Infra' : 'Sem regra',
                checked(fund.sales),
                checked(fund.cost),
                checked(fund.fees),
                checked(fund.result),
                checked(fund.exempt),
                fund.rule == TaxListedRule.exempt ? 'Sem imposto' : _toCheck,
              ],
          ],
          numeric: 2,
        ),
        space(),
        txt(
          'O prejuízo de FI-Infra não compensa outros ganhos. Venda sem regra fica fora do cálculo, e o mês fica sem total e sem valor de guia até a conferência.',
          9,
          muted,
        ),
        if (listedFunds.any((row) => row.fund.estimatedFees))
          txt(
            'A ficha inclui despesas estimadas. Substitua pelas despesas da nota.',
            9,
            muted,
          ),
      ],
    );
  }

  void withheld() {
    final receipts = list(report['assessment']?['inputs']?['receipts']);
    chapter(
      '06  RETENÇÕES',
      'Imposto retido e pagamentos',
      'Bolsa   /   DARF 6015   /   Registre o IRRF das notas e o principal dos comprovantes em Ajustes fiscais.',
      [
        hint(
          'Saldo anterior e próximo mês representam o imposto abaixo de R\$ 10. Um traço indica informação pendente. Os valores são projeções sem juros ou multas.',
        ),
        space(),
        table(
          [
            'Mês',
            'IR calculado',
            'IRRF no mês',
            'IRRF usado',
            'Crédito IRRF',
            'Saldo anterior',
            'Próx. mês',
            'Principal',
            'Pago',
            'Diferença',
          ],
          [.65, 1.13, 1.1, 1.03, 1.1, 1.15, .95, 1, .96, 1],
          [
            for (final p in periods)
              [
                months[(p['month'] as int) - 1],
                money(p['estimate']),
                for (final k in [
                  'withheld',
                  'creditUsed',
                  'creditBalance',
                  'previousSmall',
                  'deferred',
                  'principal',
                  'paid',
                  'outstanding',
                ])
                  money(p['settlement']?[k]),
              ],
          ],
          numeric: 1,
        ),
        space(),
        txt(
          'Créditos de IRRF são controlados por modalidade dentro do ano. Revise o saldo de dezembro na declaração ou no pedido de restituição aplicável. O principal anterior abaixo do mínimo pode passar ao ano seguinte.',
          9,
          muted,
        ),
        if (receipts.any((r) => r['year'] == year)) ...[
          heading('Valores informados nas notas e comprovantes'),
          table(
            [
              'Competência',
              'IRRF comum',
              'IRRF day trade',
              'IRRF em FIIs',
              'Principal pago',
            ],
            [1.2, 1, 1, 1, 1],
            [
              for (final p in periods)
                for (final r in receipts.where(
                  (r) => r['year'] == year && r['month'] == p['month'],
                ))
                  [
                    months[(p['month'] as int) - 1],
                    money(r['common']),
                    money(r['dayTrade']),
                    money(r['fii']),
                    money(r['paid']),
                  ],
            ],
            numeric: 1,
          ),
        ] else ...[
          heading('Notas e comprovantes pendentes'),
          txt(
            'Não há retenções ou pagamentos informados no período. Em meses com venda, confirme o IRRF ou informe zero. Sem essas informações, o fechamento pode ficar pendente nos meses seguintes.',
            9.5,
            muted,
          ),
        ],
      ],
    );
  }

  void copyGuide() {
    final items = TaxCopyEntry.portfolio(report);
    pw.Widget card(TaxCopyEntry entry) => pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(bottom: 7),
      padding: const pw.EdgeInsets.symmetric(vertical: 6.5, horizontal: 12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: line),
        borderRadius: pw.BorderRadius.circular(5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          txt(
            '${entry.label}    /    ${entry.template.destination}',
            9,
            accent,
            true,
          ),
          space(5),
          pw.Text(entry.text, style: pw.TextStyle(fontSize: 11, color: ink)),
          space(6),
          if (entry.fields.isNotEmpty)
            txt(
              entry.fields.entries
                  .map((f) => '${f.key}   ${f.value}')
                  .join('      •      '),
              8.6,
              ink,
            ),
          if (entry.fields.isNotEmpty) space(4),
          txt('${entry.note}   /   ${entry.template.check}', 8.2, muted),
        ],
      ),
    );
    if (items.isNotEmpty) {
      chapter(
        '07  COPIA E COLA',
        'Copia e Cola  /  Minha carteira',
        'Selecione a descrição para copiar. Complete os colchetes e confira a titularidade e os saldos em reais com os informes.',
        [for (final entry in items) pw.Inseparable(child: card(entry))],
      );
    }
    final models = TaxCopyEntry.models();
    for (final (name, group) in [
      ('Brasil e renda fixa', models.take(8)),
      ('Exterior e criptoativos', models.skip(8).take(4)),
      ('Previdência, direitos e rendimentos', models.skip(12)),
    ]) {
      chapter(
        '07  COPIA E COLA',
        'Copia e Cola  /  $name',
        'Modelos do Comprei no Topo baseados nos campos do manual da Receita Federal. Substitua os colchetes e confirme a ficha no exercício selecionado. Os textos são sugestões.',
        [
          table(
            ['Classe e ficha', 'Modelo de texto', 'O que conferir'],
            [2.1, 3.9, 2.5],
            [
              for (final e in group)
                [
                  '${e.label}\n${e.template.destination}',
                  e.text,
                  e.template.check,
                ],
            ],
          ),
          heading('Consultar na Receita Federal'),
          pw.Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              for (final url in {
                TaxCopyTemplate.financial,
                ...group.map((e) => e.template.source),
              })
                pw.UrlLink(
                  destination: url,
                  child: txt(TaxCopyTemplate.sources[url]!, 10, accent, true),
                ),
            ],
          ),
          space(),
          txt(
            'Em conta conjunta, complete os dados do cotitular quando exigidos. No painel, edite o texto e copie cada campo em separado. Valores do ano em curso são parciais.',
            9,
            muted,
          ),
        ],
      );
    }
  }

  void rules() {
    const path =
        'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda';
    chapter(
      'ANEXO  /  MÉTODO',
      'Metodologia do cálculo',
      'Comprei no Topo   /   ${report["assessment"]?["rules"] ?? "Apuração indisponível"}   /   Carteira de pessoa física residente no Brasil',
      [
        table(['Etapa', 'Procedimento'], [1.7, 6], [
          [
            'Custo médio',
            'Somamos as compras e despesas de aquisição e dividimos pelo número de unidades. A venda reduz o estoque pelo custo médio. Os eventos afetam custo ou quantidade conforme a natureza.',
          ],
          [
            'Resultado',
            'Do valor de venda descontamos o custo vendido e as despesas de venda. O imposto retido é um crédito separado.',
          ],
          [
            'Operações comuns',
            'Sobre a base positiva após isenção e prejuízos elegíveis, a projeção aplica 15%. O limite de R\$ 20 mil considera o total mensal de vendas de ações elegíveis à vista.',
          ],
          [
            'Day trade',
            'Casamos as execuções do mesmo ativo e dia por intermediário, na ordem da nota. A parcela intradiária do grupo geral tem apuração separada a 20%.',
          ],
          [
            'FIIs',
            'Aplicamos 20% sobre a base positiva após compensações do grupo. As operações comuns e intradiárias de FIIs compartilham prejuízos.',
          ],
          [
            'Créditos e pagamentos',
            'Deduzimos o IRRF registrado até o imposto da mesma modalidade. Carregamos saldos inferiores ao mínimo. Confrontamos o principal com pagamentos informados.',
          ],
        ]),
        heading('Material da Receita Federal'),
        pw.Wrap(
          spacing: 20,
          runSpacing: 8,
          children: [
            for (final e in const {
              'Manual do ReVar': '$path/pagamento/renda-variavel/manual',
              'Isenções':
                  '$path/pagamento/renda-variavel/bolsa-de-valores-1/isencoes',
              'Compensações':
                  '$path/pagamento/renda-variavel/bolsa-de-valores-1/compensacoes',
              'Retenções':
                  '$path/pagamento/renda-variavel/bolsa-de-valores-1/retencoes',
              'Patrimônio': '$path/preenchimento/manual-mir/patrimonio',
              'Rendimentos':
                  '$path/preenchimento/manual-mir/rendimentos/rendimentos-do-capital',
            }.entries)
              pw.UrlLink(
                destination: e.value,
                child: txt(e.key, 10, accent, true),
              ),
          ],
        ),
        space(15),
        hint(
          'Revise as operações especiais e os informes dos produtos fora do cálculo de bolsa. A projeção depende das despesas, dos saldos iniciais e da cobertura de todas as corretoras.',
        ),
      ],
    );
  }

  Future<Uint8List> write() async {
    cover();
    income(true);
    income(false);
    assets();
    markets(false);
    markets(true);
    funds();
    withheld();
    copyGuide();
    if (periods.isNotEmpty) rules();
    final warnings = [
      for (final p in periods)
        for (final message in p['warnings'] as List)
          [months[(p['month'] as int) - 1], message.toString()],
    ];
    if (warnings.isNotEmpty || section('Eventos').isNotEmpty) {
      chapter(
        'ANEXO  /  REVISÃO',
        'Eventos e pontos de atenção',
        'Confira as pendências antes de usar os números das fichas.',
        [
          if (warnings.isNotEmpty)
            table(['Mês', 'Conferência'], [1, 8], warnings),
          if (section('Eventos').isNotEmpty) ...[
            heading('Eventos societários e direitos'),
            table(['Evento', 'Memória'], [2.2, 6.8], [
              for (final row in section('Eventos'))
                [row['title'] as String, row['detail'] as String],
            ]),
          ],
        ],
      );
    }
    for (final s in sections) {
      final rows = list(s['rows'])
          .where(
            (r) =>
                s['title'] != 'Bens e Direitos' ||
                !holdings.any(
                  (h) =>
                      h['ticker'] == r['origin']?['ticker'] &&
                      h['product'] == r['origin']?['product'],
                ),
          )
          .toList();
      if (rows.isEmpty ||
          ['Apuração', 'Eventos', 'Renda variável'].contains(s['title']) &&
              periods.isNotEmpty) {
        continue;
      }
      chapter(
        'ANEXO  /  CARTEIRA',
        s['title'] as String,
        '${rows.length} registros para conferência. Considere o documento de origem antes de preencher a declaração.',
        [
          table(['Registro', 'Detalhes'], [2.8, 6.2], [
            for (final r in rows) [r['title'] as String, r['detail'] as String],
          ]),
        ],
      );
    }
    return doc.save();
  }
}
