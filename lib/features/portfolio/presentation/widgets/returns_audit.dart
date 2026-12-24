import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

String returnQualityLabel(dynamic quality) => switch (quality) {
  'verified' => 'Comprovada',
  'estimated' => 'Estimada',
  'unavailable' => 'Indisponível',
  _ => 'Sem classificação',
};

String fxDescription(String entry) {
  final fields = entry.split('|');
  if (fields.length != 3) return '';
  final rate = fields[2].replaceAll('.', ',');
  final trade = fields[0].split('-').reversed.join('/');
  final quote = fields[1].split('-').reversed.join('/');
  return trade == quote
      ? 'PTAX de venda em $trade · R\$ $rate'
      : 'Operação em $trade · PTAX anterior de $quote · R\$ $rate';
}

class ReturnsAudit extends StatefulWidget {
  const ReturnsAudit({super.key, required this.report, required this.masked});
  final Map<String, dynamic> report;
  final bool masked;
  @override
  State<ReturnsAudit> createState() => _ReturnsAuditState();
}

class _ReturnsAuditState extends State<ReturnsAudit> {
  int selected = 0;
  final money = NumberFormat.simpleCurrency(locale: 'pt_BR');
  String brl(dynamic value) => value is! num
      ? '—'
      : widget.masked
      ? '••••'
      : money.format(value);
  String pct(dynamic value) =>
      value is num ? '${value.toStringAsFixed(2).replaceAll(".", ",")}%' : '—';
  String gap(dynamic reason) => switch (reason) {
    'missing_close' => 'Sem saldo de fechamento',
    'missing_open' => 'Sem saldo inicial',
    'nonpositive_base' => 'Base nula ou negativa',
    'missing_cost' => 'Custo indisponível',
    'missing_flow' => 'Fluxo sem conversão',
    'income_coverage' => 'Proventos sem cobertura confirmada',
    'unsupported_book' => 'Movimentos inconsistentes ou sem classificação',
    'unmatched_withdrawal' => 'Resgate acima do saldo calculado dos lotes',
    'conversion_basis' => 'Conversão sem preço de transferência confirmado',
    'split_basis' => 'Ajuste de preço não confirmado',
    'unknown_basis' => 'Base do preço não confirmada',
    'stale_price' => 'Preço sem data compatível',
    _ => 'Retorno indisponível',
  };
  @override
  Widget build(BuildContext context) {
    final r = widget.report;
    final series = [
      r['portfolio'],
      ...?r['classes'] as List?,
      ...?r['instruments'] as List?,
    ].whereType<Map>().toList();
    if (series.isEmpty) return const Text('Série indisponível.');
    final id = selected < series.length ? selected : 0;
    final current = series[id];
    final points = (current['points'] as List? ?? [])
        .whereType<Map>()
        .toList()
        .reversed;
    final windows = (current['windows'] as List? ?? []).whereType<Map>();
    final gaps = points.where((p) => p['returnPct'] == null).length;
    final estimated = points
        .where(
          (p) =>
              p['quality'] == 'estimated' &&
              p['input']?['estimate'] == 'distribution',
        )
        .length;
    final revision = r['revision'].toString();
    return ExpansionTile(
      title: const Text('Memória da rentabilidade'),
      subtitle: Text(
        'Dietz modificado mensal · ${points.length} meses · $gaps sem retorno',
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Acumulada · ${returnQualityLabel(points.isEmpty ? "unavailable" : points.first["linkedQuality"])}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const Text(
          'Estimativas são gerenciais e não entram no IRPF. Em feriados e fins de semana, usamos a última PTAX anterior.',
        ),
        if (r['incomeEvidenceUnavailable'] == true)
          const Text('Evidências de proventos indisponíveis.'),
        if (r['incomeEvidence'] case final Map data)
          _Evidence(data: data, masked: widget.masked),
        DropdownButton<int>(
          isExpanded: true,
          value: id,
          items: [
            for (var i = 0; i < series.length; i++)
              DropdownMenuItem(
                value: i,
                child: Text(
                  i == 0
                      ? 'Carteira'
                      : '${series[i]["scope"] == "class" ? "Classe" : "Ativo"} · ${series[i]["key"]}',
                ),
              ),
          ],
          onChanged: (v) => setState(() => selected = v ?? 0),
        ),
        Text(
          'Até ${r["through"]} · Revisão ${revision.length > 10 ? revision.substring(0, 10) : revision}',
        ),
        Text(
          windows.isEmpty
              ? 'Sem janela comum com o CDI.'
              : 'Janelas com CDI · ${windows.map((w) => "${w["from"]} a ${w["through"]}").join(" · ")}',
        ),
        const Text(
          'O fluxo representa entradas e saídas das posições. O resultado inclui rendimentos pagos. O traço indica dado indisponível.',
        ),
        if (estimated > 0)
          Text(
            'Meses com proventos estimados · $estimated. Conferência por ISIN, Fundos.NET, dois calendários e fechamento B3. A cobertura integral ainda depende de confirmação.',
          ),
        if (points.isNotEmpty)
          SizedBox(
            height: 300,
            child: ListView.builder(
              primary: false,
              itemCount: points.length,
              itemBuilder: (context, index) {
                final p = points.elementAt(index);
                final input = p['input'] as Map;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    '${input["month"]} · ${pct(p["returnPct"])} · CDI ${pct(input["cdiPct"])}',
                  ),
                  subtitle: Text(
                    [
                      returnQualityLabel(
                        p['quality'] ??
                            (p['returnPct'] == null ? 'unavailable' : null),
                      ),
                      if (input['estimate'] == 'ptax')
                        'Custo estimado pela PTAX de venda',
                      if (input['estimate'] == 'distribution' &&
                          p['returnPct'] != null)
                        'Renda estimada por eventos conferidos',
                      if (input['estimate'] == 'equity_income' &&
                          p['returnPct'] != null)
                        'Proventos estimados · comunicado, calendário e fechamento B3',
                      if (input['estimate'] == 'market')
                        'Fechamento complementar estimado',
                      if (input['estimate'] == 'tax') 'Retenção estimada',
                      if (input['estimate'] == 'curve')
                        'Saldo estimado pela curva',
                      if (input['fxEvidence'] case final String evidence)
                        ...evidence.split(';').map(fxDescription),
                      if (p['gap'] != null) gap(p['gap']),
                      if (input['cdiPct'] == null) 'CDI incompleto',
                      'Saldo ${brl(input["balance"])} · Capital ${brl(input["capital"])}',
                      'Fluxo ${brl(input["flow"])} · Renda ${brl(input["income"])}',
                      'Variação ${brl(p["changeBrl"])} · Resultado ${brl(p["resultBrl"])}',
                    ].join('\n'),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _Evidence extends StatelessWidget {
  const _Evidence({required this.data, required this.masked});
  final Map data;
  final bool masked;
  @override
  Widget build(BuildContext context) {
    final rows = (data['evidence'] as List).whereType<Map>().toList()
      ..sort((a, b) => b['pay'].toString().compareTo(a['pay'].toString()));
    final contributions = (data['contributions'] as List).whereType<Map>();
    final number = NumberFormat('#,##0.00####', 'pt_BR');
    String value(dynamic n) => n is num ? number.format(n) : '—';
    return ExpansionTile(
      title: const Text('Proventos e contribuição estimada'),
      subtitle: Text(
        masked
            ? '••••'
            : '${contributions.length} estimativas · ${rows.length - contributions.length} em revisão',
      ),
      children: [
        if (!masked) ...[
          const Text(
            'Contribuição bruta em pontos percentuais sobre a base mensal do ativo. Não é o retorno total nem um crédito líquido. Não entra no IRPF.',
          ),
          if (data['estimatedGrossMonths'] case final List gross
              when gross.isNotEmpty)
            ExpansionTile(
              title: const Text('Rentabilidade bruta internacional'),
              subtitle: Text('${gross.length} estimativas mensais por ativo'),
              children: [
                const Text(
                  'Inclui variação do ativo e proventos brutos convertidos pela PTAX. Não desconta retenções sobre os proventos e não integra o retorno líquido da carteira.',
                ),
                for (final item in gross.whereType<Map>())
                  ListTile(
                    title: Text('${item["ticker"]} · ${item["month"]}'),
                    subtitle: Text(
                      'Retorno bruto estimado · ${value(item["returnPct"])}%\nProventos brutos · R\$ ${value(item["grossBrl"])}',
                    ),
                  ),
              ],
            ),
          for (final item
              in (data['liquidations'] as List? ?? []).whereType<Map>())
            if (item['estimatedFractionBrl'] is num &&
                item['fraction'] is num &&
                item['fraction'] > 0)
              ListTile(
                title: const Text('IRDM11 · Leilão de frações'),
                subtitle: Text(
                  'Reembolso estimado · R\$ ${value(item["estimatedFractionBrl"])}\nPagamento previsto · ${item["fractionPaymentDay"]}\nCrédito individual não confirmado · Fundos.NET ${item["fractionDocument"]}',
                ),
              ),
          if (rows.isEmpty) const Text('Sem eventos para esta carteira.'),
          for (final row in rows)
            Builder(
              builder: (context) {
                final c = contributions
                    .where(
                      (e) =>
                          e['ticker'] == row['ticker'] &&
                          e['pay'] == row['pay'],
                    )
                    .firstOrNull;
                final hosts = (row['sources'] as List? ?? [])
                    .map((s) => Uri.tryParse(s.toString())?.host ?? "")
                    .where((h) => h.isNotEmpty)
                    .toSet();
                final reason = switch (row['status']) {
                  'principal_review' => 'Amortização · principal em revisão',
                  'identity_review' => 'Identidade em revisão',
                  'estimated' =>
                    'Bruto estimado · ${row["currency"]} ${value(row["estimatedGross"])}',
                  _ => 'Posição em revisão',
                };
                return ListTile(
                  title: Text('${row["ticker"]} · ${row["pay"]}'),
                  subtitle: Text(
                    [
                      reason,
                      if (row['quantity'] != null)
                        'Quantidade · ${value(row["quantity"])}',
                      if (row['eligibilityDay'] != null)
                        '${row["currency"] == "USD" ? "Data ex" : "Data-base"} · ${row["eligibilityDay"]}',
                      if (row['isin'] != null) 'ISIN ${row["isin"]}',
                      if (c != null) 'Em reais · R\$ ${value(c["grossBrl"])}',
                      if (c?['fxDay'] != null)
                        'PTAX ${c!["fxDay"]} · ${value(c["fxRate"])}',
                      if (c != null)
                        c['percentagePoints'] is num
                            ? 'Contribuição · ${value(c["percentagePoints"])} p.p.'
                            : switch (c['basisGap']) {
                                'conversion_basis' =>
                                  'Custo da conversão não confirmado',
                                'no_monthly_position' =>
                                  'Sem base mensal na data de pagamento',
                                'missing_close' => 'Sem fechamento confirmado',
                                'missing_fx' => 'Sem câmbio confirmado',
                                _ => 'Contribuição indisponível',
                              },
                      if (row['sources'] is List)
                        'Fonte · ${hosts.isEmpty ? "Fundos.NET" : hosts.join(", ")}',
                    ].join('\n'),
                  ),
                );
              },
            ),
        ],
      ],
    );
  }
}
