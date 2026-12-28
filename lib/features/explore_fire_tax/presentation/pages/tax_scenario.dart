part of 'tax_report_page.dart';

class _Scenario extends StatefulWidget {
  const _Scenario({
    required this.year,
    required this.last,
    required this.initial,
    required this.simulate,
  });
  final int year, last, initial;
  final Future<TaxIllustration> Function(TaxScenario) simulate;
  @override
  State<_Scenario> createState() => _ScenarioState();
}

class _ScenarioState extends State<_Scenario> {
  late int month = widget.initial;
  String category = 'stock';
  TaxIllustration? result;
  String? error;
  bool busy = false;
  final values = <String, String>{};
  static const labels = {
    'sales': 'Vendas brutas do mês',
    'cost': 'Custo vendido, com despesas de compra',
    'sellingFees': 'Despesas de venda',
    'priorLoss': 'Prejuízo anterior disponível',
  };
  void reset() {
    setState(() {
      error = null;
      result = null;
    });
  }

  Future<void> run() async {
    setState(() {
      busy = true;
      result = null;
      error = null;
    });
    try {
      final inputs = {
        for (final k in labels.keys) k: TaxDraft.number(values[k] ?? ''),
      };
      if (inputs.containsValue(null) ||
          inputs['sales'] == 0 ||
          inputs['cost'] == 0) {
        throw const FormatException(
          'Preencha os quatro valores. Vendas e custo devem ser positivos. Use zero apenas se confirmado.',
        );
      }
      final response = await widget.simulate(
        TaxScenario(
          category: category,
          month: month,
          year: widget.year,
          sales: inputs['sales']!,
          cost: inputs['cost']!,
          sellingFees: inputs['sellingFees']!,
          priorLoss: inputs['priorLoss']!,
        ),
      );
      if (mounted) setState(() => result = response);
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Não foi possível simular. Confira os valores e a conexão.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final stock = category == 'stock';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Use os totais mensais de todas as corretoras para uma modalidade. Cenário para pessoa física residente no Brasil. Nada será gravado na carteira.',
          style: t.body,
        ),
        const SizedBox(height: CntSpace.x4),
        CntSelectField<int>(
          label: 'Mês',
          value: month,
          options: {for (var m = 1; m <= widget.last; m++) m: _months[m - 1]},
          onChanged: busy
              ? null
              : (m) {
                  if (m != month) {
                    month = m;
                    values.clear();
                    reset();
                  }
                },
        ),
        const SizedBox(height: CntSpace.x3),
        CntSelectField<String>(
          label: 'Modalidade',
          value: category,
          options: const {
            'stock': 'Ações à vista · comum',
            'day_trade': 'Ações · day trade',
            'fii': 'FIIs · venda comum em bolsa',
          },
          onChanged: busy
              ? null
              : (c) {
                  if (c != category) {
                    category = c;
                    values.clear();
                    reset();
                  }
                },
        ),
        const SizedBox(height: CntSpace.x3),
        Text(
          stock
              ? r'15% sobre o ganho tributável. A faixa de isenção considera vendas de ações à vista até R$ 20 mil no mês. Exclua day trade, ETFs, BDRs e operações especiais.'
              : '20% sobre o ganho tributável. Sem a faixa de isenção de ações à vista. Informe somente prejuízos compatíveis com a modalidade.',
          style: t.label,
        ),
        for (final f in labels.entries)
          _TaxField(
            key: ValueKey((month, category, f.key)),
            label: f.value,
            prefix: r'R$',
            hint: '0,00',
            decimal: true,
            enabled: !busy,
            onChanged: (v) {
              values[f.key] = v;
              reset();
            },
          ),
        const SizedBox(height: CntSpace.x4),
        CntButton(
          label: 'Calcular cenário',
          loadingLabel: 'Calculando…',
          loading: busy,
          icon: LucideIcons.calculator,
          onPressed: run,
        ),
        if (error != null) ...[
          const SizedBox(height: CntSpace.x3),
          CntNotice(type: CntNoticeType.error, message: error!),
        ],
        if (result case final TaxIllustration output) ...[
          const SizedBox(height: CntSpace.x4),
          CntCardSurface(
            tone: CntCardTone.inset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x3,
              children: [
                CntMetric(
                  label: 'Estimativa antes de créditos',
                  value: _amount(output.estimatedBeforeCredits),
                ),
                CntKeyValueList(
                  children: [
                    for (final item in {
                      'Resultado líquido': output.result,
                      'Ganho isento': output.exemptGain,
                      'Prejuízo utilizado': output.appliedLoss,
                      'Prejuízo restante': output.remainingLoss,
                      'Base simulada': output.basis,
                    }.entries)
                      CntKeyValue(label: item.key, value: _amount(item.value)),
                  ],
                ),
                Text(
                  'Alíquota de ${output.ratePercent}% sobre a base simulada.',
                  style: t.label,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: CntSpace.x3),
        Text(
          'A simulação não considera IRRF, créditos, mínimos, pagamentos anteriores ou outros regimes. Confirme a apuração antes de emitir uma guia.',
          style: t.label,
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: CntButton.ghost(
            label: 'Consultar regras na Receita',
            trailingIcon: CntIcons.openElsewhere,
            size: CntControlSize.sm,
            onPressed: () => openExternalArticle(
              context,
              category == 'fii'
                  ? 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/fundos-de-investimento-no-brasil'
                  : 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/',
            ),
          ),
        ),
      ],
    );
  }
}
