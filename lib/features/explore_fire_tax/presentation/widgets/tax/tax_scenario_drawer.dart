import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/external_url_helper.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/entities/tax_report_entities.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/domain/services/tax_draft_service.dart';
import 'package:comprei_no_topo_app/features/explore_fire_tax/presentation/widgets/tax/tax_format_helpers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class TaxScenarioDrawer extends StatefulWidget {
  const TaxScenarioDrawer({
    super.key,
    required this.year,
    required this.last,
    required this.initial,
    required this.simulate,
  });

  final int year;
  final int last;
  final int initial;
  final Future<Result<TaxScenarioResultEntity>> Function(
    TaxScenarioRequestEntity,
  )
  simulate;

  @override
  State<TaxScenarioDrawer> createState() => _TaxScenarioDrawerState();
}

class _TaxScenarioDrawerState extends State<TaxScenarioDrawer> {
  late int month = widget.initial;
  String category = 'stock';
  TaxScenarioResultEntity? result;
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
      final sales = TaxDraft.number(values['sales'] ?? '');
      final cost = TaxDraft.number(values['cost'] ?? '');
      final sellingFees = TaxDraft.number(values['sellingFees'] ?? '');
      final priorLoss = TaxDraft.number(values['priorLoss'] ?? '');
      if (sales == null ||
          cost == null ||
          sellingFees == null ||
          priorLoss == null ||
          sales == 0 ||
          cost == 0) {
        throw const FormatException(
          'Preencha os quatro valores. Vendas e custo devem ser positivos. Use zero apenas se confirmado.',
        );
      }
      final outcome = await widget.simulate(
        TaxScenarioRequestEntity(
          year: widget.year,
          month: month,
          category: category,
          sales: sales,
          cost: cost,
          sellingFees: sellingFees,
          priorLoss: priorLoss,
        ),
      );
      if (!mounted) return;
      outcome.fold(
        onSuccess: (output) => setState(() => result = output),
        onFailure: (failure) => setState(() => error = failure.message),
      );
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
        const SizedBox(height: 14),
        CntSelectField<int>(
          label: 'Mês',
          value: month,
          options: {
            for (var m = 1; m <= widget.last; m++)
              m: TaxFormatHelpers.shortMonths[m - 1],
          },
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
        const SizedBox(height: 10),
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
        const SizedBox(height: 12),
        Text(
          stock
              ? r'15% sobre o ganho tributável. A faixa de isenção considera vendas de ações à vista até R$ 20 mil no mês. Exclua day trade, ETFs, BDRs e operações especiais.'
              : '20% sobre o ganho tributável. Sem a faixa de isenção de ações à vista. Informe somente prejuízos compatíveis com a modalidade.',
          style: t.label,
        ),
        for (final f in labels.entries)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: CntFieldWell(
              label: f.value,
              prefixText: r'R$',
              child: TextFormField(
                key: ValueKey((month, category, f.key)),
                enabled: !busy,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: '0,00',
                ),
                onChanged: (v) {
                  values[f.key] = v;
                  reset();
                },
              ),
            ),
          ),
        const SizedBox(height: 14),
        FilledButton.icon(
          icon: const Icon(LucideIcons.calculator, size: 16),
          onPressed: busy ? null : run,
          label: Text(busy ? 'Calculando…' : 'Calcular cenário'),
        ),
        if (error != null)
          CntNotice(type: CntNoticeType.error, message: error!),
        if (result case final TaxScenarioResultEntity output) ...[
          const SizedBox(height: 14),
          CntCardSurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Estimativa antes de créditos', style: t.labelSemiBold),
                Text(
                  TaxFormatHelpers.formatMoney(output.estimatedBeforeCredits),
                  style: t.kpiValue,
                ),
                const Divider(height: 24),
                for (final item in [
                  ('Resultado líquido', output.result),
                  ('Ganho isento', output.exemptGain),
                  ('Prejuízo utilizado', output.appliedLoss),
                  ('Prejuízo restante', output.remainingLoss),
                  ('Base simulada', output.basis),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(item.$1, style: t.body),
                        Text(
                          TaxFormatHelpers.formatMoney(item.$2),
                          style: t.tableValue,
                        ),
                      ],
                    ),
                  ),
                Text(
                  'Alíquota de ${output.ratePercent}% sobre a base simulada.',
                  style: t.label,
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'A simulação não considera IRRF, créditos, mínimos, pagamentos anteriores ou outros regimes. Confirme a apuração antes de emitir uma guia.',
          style: t.label,
        ),
        TextButton.icon(
          icon: const Icon(LucideIcons.externalLink, size: 14),
          label: const Text('Consultar regras na Receita'),
          onPressed: () => openExternalArticle(
            context,
            category == 'fii'
                ? 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/fundos-de-investimento-no-brasil'
                : 'https://www.gov.br/receitafederal/pt-br/assuntos/meu-imposto-de-renda/pagamento/renda-variavel/bolsa-de-valores-1/',
          ),
        ),
      ],
    );
  }
}
