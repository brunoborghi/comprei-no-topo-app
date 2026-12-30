part of 'tax_report_page.dart';

class _Scenario extends StatefulWidget {
  const _Scenario({
    required this.year,
    required this.last,
    required this.initial,
    required this.simulate,
    required this.form,
  });
  final int year, last, initial;
  final Future<TaxIllustration> Function(TaxScenario) simulate;
  final _PanelForm form;
  @override
  State<_Scenario> createState() => _ScenarioState();
}

class _ScenarioState extends State<_Scenario> {
  late int month = widget.initial;
  String category = 'stock';
  TaxIllustration? result;
  String? error;
  List<_Rejection> rejections = const [];
  bool get busy => widget.form.busy.value;
  final values = <String, String>{};

  @override
  void initState() {
    super.initState();
    widget.form.onSubmit = run;
  }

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
      rejections = const [];
    });
  }

  /// Os quatro valores, ou nulo com cada campo recusado marcado.
  Map<String, num>? read() {
    final inputs = <String, num>{};
    final found = <_Rejection>[];
    void reject(TaxFieldError error) =>
        found.add(_Rejection(error, focus: found.isEmpty));
    for (final key in labels.keys) {
      try {
        final value = TaxDraft.read(values, key);
        final positive = key == 'sales' || key == 'cost';
        if (value == null || positive && value == 0) {
          final fix = positive
              ? 'Informe um valor maior que zero.'
              : 'Informe o valor. Use zero apenas se confirmado.';
          reject(TaxFieldError(fix, values, key, fix));
        } else {
          inputs[key] = value;
        }
      } on TaxFieldError catch (e) {
        reject(e);
      }
    }
    if (found.isEmpty) return inputs;
    setState(() => rejections = found);
    return null;
  }

  Future<void> run() async {
    if (busy || !mounted) return;
    reset();
    final inputs = read();
    if (inputs == null) return;
    setState(() => widget.form.busy.value = true);
    try {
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
      widget.form.busy.value = false;
      if (mounted) setState(() {});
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
            kind: _TaxFieldKind.amount,
            enabled: !busy,
            rejection: rejections
                .where((r) => r.at(values, f.key) != null)
                .firstOrNull,
            onChanged: (v) {
              values[f.key] = v;
              setState(() {
                error = null;
                result = null;
                rejections = [
                  for (final r in rejections)
                    if (r.at(values, f.key) == null) r,
                ];
              });
            },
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
