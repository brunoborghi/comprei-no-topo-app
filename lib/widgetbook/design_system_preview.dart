import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_market_data.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

// Place the Material inside the selected theme from the Widgetbook addon,
// rather than relying on the outer catalog chrome for canvas and ink colors.
Widget _catalogPage(BuildContext context, List<Widget> children) => Material(
  color: context.cnt.canvas,
  child: ListView(padding: const EdgeInsets.all(16), children: children),
);

/// Uses production controls; all actions and values are local fixtures.
class CatalogControlsPreview extends StatefulWidget {
  const CatalogControlsPreview({super.key});

  @override
  State<CatalogControlsPreview> createState() => _CatalogControlsPreviewState();
}

class _CatalogControlsPreviewState extends State<CatalogControlsPreview> {
  String period = 'month';
  String tab = 'assets';
  bool filter = false;
  int activations = 0;
  double target = 25;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return _catalogPage(context, [
      Text('Seleção e foco', style: t.pageTitle),
      const SizedBox(height: 12),
      CntSectionCard(
        title: 'Período de consulta',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntSegmentedTabs<String>(
              items: const [
                (id: 'month', label: 'Últimos 30 dias'),
                (id: 'year', label: 'Últimos 12 meses'),
                (id: 'all', label: 'Desde o primeiro registro'),
              ],
              selected: period,
              onChanged: (value) => setState(() => period = value),
              expand: true,
            ),
            const SizedBox(height: 12),
            CntUnderlineTabs<String>(
              items: const [
                (id: 'assets', label: 'Ativos', count: 4),
                (id: 'income', label: 'Proventos', count: 2),
                (id: 'ledger', label: 'Extrato', count: 19),
              ],
              selected: tab,
              onChanged: (value) => setState(() => tab = value),
              wrap: true,
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: CntFilterChip(
                label: 'Somente minha carteira',
                selected: filter,
                onTap: () => setState(() => filter = !filter),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      CntSectionCard(
        title: 'Meta de alocação',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Ações BR · ${target.round()}%', style: t.labelSemiBold),
            CntSlider(
              value: target,
              min: 0,
              max: 100,
              divisions: 100,
              onChanged: (value) => setState(() => target = value),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      CntSectionCard(
        title: 'Ações',
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton(
              onPressed: () => setState(() => activations++),
              child: const Text('Aplicar'),
            ),
            OutlinedButton(
              onPressed: () => setState(() => activations = 0),
              child: const Text('Redefinir'),
            ),
            const FilledButton(onPressed: null, child: Text('Indisponível')),
            Text(
              activations == 0
                  ? 'Sem alterações'
                  : 'Seleção aplicada · $activations',
              style: t.label,
            ),
          ],
        ),
      ),
    ]);
  }
}

class CatalogFormPreview extends StatefulWidget {
  const CatalogFormPreview({super.key});

  @override
  State<CatalogFormPreview> createState() => _CatalogFormPreviewState();
}

class _CatalogFormPreviewState extends State<CatalogFormPreview> {
  final controller = TextEditingController();
  bool attempted = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final raw = controller.text.trim();
    final valid =
        RegExp(r'^[0-9]+(,[0-9]{1,2})?$').hasMatch(raw) &&
        (double.tryParse(raw.replaceAll(',', '.')) ?? 0) > 0;
    final invalid = attempted && !valid;
    return _catalogPage(context, [
      CntSectionCard(
        title: 'Entrada e validação',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CntFieldWell(
              label: 'Preço unitário',
              prefixText: 'R\$',
              hint: 'Use vírgula nos centavos',
              errorText: invalid
                  ? (raw.isEmpty
                        ? 'Informe o preço unitário.'
                        : 'Informe um valor positivo, como 12,50.')
                  : null,
              child: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                decoration: CntFieldWell.innerDecoration(
                  context,
                  hintText: '0,00',
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => setState(() => attempted = true),
              child: const Text('Validar exemplo'),
            ),
            if (attempted && !invalid)
              Text(
                'Exemplo preenchido. Nenhuma operação gravada.',
                style: context.cntText.body,
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
    ]);
  }
}

class CatalogFinancialPreview extends StatelessWidget {
  const CatalogFinancialPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final masked = context.select((PrivacyCubit c) => c.state);
    return _catalogPage(context, [
      CntSectionCard(
        title: 'Patrimônio pessoal',
        subtitle: 'Saldo consolidado em reais',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CntMaskedValue('R\$ 428.750,42', style: t.kpiValue, maxLines: null),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => context.read<PrivacyCubit>().setMasked(!masked),
              child: Text(masked ? 'Mostrar valores' : 'Ocultar valores'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      CntSectionCard(
        title: 'Indicadores públicos',
        subtitle: 'Permanecem visíveis no modo privacidade',
        child: Column(
          children: [
            for (final (name, label, value, unit)
                in const <(String, String, double?, CntMarketUnit)>[
                  (
                    'Rendimento em 12 meses',
                    'Rend. 12m',
                    0,
                    CntMarketUnit.percent,
                  ),
                  (
                    'Retorno sobre patrimônio',
                    'ROE',
                    -3.8,
                    CntMarketUnit.percent,
                  ),
                  ('Preço sobre lucro', 'P/L', null, CntMarketUnit.multiple),
                ])
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: context.cnt.borderSubtle),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: t.bodySemiBold),
                          Text(name, style: t.label),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: CntMarketValue(
                        label: label,
                        value: value,
                        unit: unit,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ]);
  }
}
