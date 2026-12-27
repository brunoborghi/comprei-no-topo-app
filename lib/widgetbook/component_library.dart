import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pagination.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/portfolio/domain/services/overview_targets.dart'
    show parseContribution;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum LibraryCase {
  colors(
    'Cores e superfícies',
    'Compare a hierarquia das camadas e o contraste dos estados no tema selecionado.',
  ),
  type(
    'Tipografia e números',
    'IBM Plex Sans · Compare colunas de números com dígitos tabulares.',
  ),
  space(
    'Espaçamento e bordas',
    'Unidade de 4 dp. Compare os valores da densidade padrão e compacta.',
  ),
  actions(
    'Botões e menu de ações',
    'Use uma ação principal por grupo. As ações secundárias continuam acessíveis pelo teclado.',
  ),
  fields(
    'Campos e validação',
    'Edite os valores e escolha uma data. Esta simulação não altera a carteira.',
  ),
  choice(
    'Checkbox, rádio e switch',
    'Selecione várias classes, uma base de cálculo e uma preferência independente.',
  ),
  paging(
    'Paginação',
    'Altere o tamanho da página e navegue até o último lote de 47 ativos.',
  ),
  paths(
    'Caminho e menu mobile',
    'Use os níveis anteriores para voltar. Em telas estreitas, alterne os destinos na barra inferior.',
  ),
  notices(
    'Alertas e recuperação',
    'O ícone e a mensagem identificam o estado mesmo sem a cor.',
  ),
  layers(
    'Diálogo, painel e folha',
    'Confira o retorno de foco ao fechar. O painel lateral vira uma folha abaixo de 768 dp.',
  );

  const LibraryCase(this.title, this.description);
  final String title, description;
}

class ComponentLibrary extends StatefulWidget {
  const ComponentLibrary({super.key, required this.example});
  final LibraryCase example;
  @override
  State<ComponentLibrary> createState() => _ComponentLibraryState();
}

class _ComponentLibraryState extends State<ComponentLibrary> {
  String basis = 'Pagamento', message = '';
  final selected = {'Ações'};
  bool notify = false, recovered = false;
  int page = 1, size = 10, level = 2, destination = 0;
  final destinations = ['Carteira', 'Mercado', 'Conta'];

  @override
  Widget build(BuildContext context) {
    final example = widget.example, t = context.cntText, c = context.cnt;
    final narrow = MediaQuery.sizeOf(context).width < 768;
    return Scaffold(
      backgroundColor: c.canvas,
      bottomNavigationBar: example == LibraryCase.paths && narrow
          ? NavigationBar(
              selectedIndex: destination,
              onDestinationSelected: goTo,
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
              destinations: [
                for (int i = 0; i < 3; i++)
                  NavigationDestination(
                    icon: Icon(
                      [
                        LucideIcons.wallet,
                        LucideIcons.chartLine,
                        LucideIcons.user,
                      ][i],
                    ),
                    label: destinations[i],
                  ),
              ],
            )
          : null,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(narrow ? 16 : 24),
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Design System   /   Comprei no Topo',
                  style: t.labelSemiBold.copyWith(color: c.primary),
                ),
                const SizedBox(height: 8),
                Text(example.title, style: t.pageTitle),
                const SizedBox(height: 8),
                Text(example.description, style: t.body),
                const SizedBox(height: 24),
                ...content(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void goTo(int i) => setState(() {
    destination = i;
    level = 0;
  });
  void announce(String value) => setState(() => message = value);

  List<Widget> content(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    Widget group(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CntSectionCard(
        title: title,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
    Widget flow(List<Widget> children) => Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
    Widget swatch(String label, Color color) => SizedBox(
      width: MediaQuery.sizeOf(context).width < 420 ? 118 : 152,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 52,
            decoration: BoxDecoration(
              color: color,
              borderRadius: CntRadius.controls,
              border: Border.all(color: c.borderStrong),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: t.bodySemiBold),
          Text(
            '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}${color.a < 1 ? ' · ${(color.a * 100).round()}%' : ''}',
            style: t.label,
          ),
        ],
      ),
    );
    Widget feedback() => message.isEmpty
        ? const SizedBox.shrink()
        : CntNotice(type: CntNoticeType.info, message: message);
    switch (widget.example) {
      case LibraryCase.colors:
        return [
          group('Camadas e elevação', [
            flow([
              swatch('Canvas', c.canvas),
              swatch('Superfície', c.surface),
              swatch('Cartão', c.card),
              swatch('Elevada', c.elevated),
              swatch('Campo', c.fieldWell),
            ]),
          ]),
          group('Texto e interação', [
            flow([
              swatch('Principal', c.textPrimary),
              swatch('Secundário', c.textSecondary),
              swatch('Ação', c.primary),
              swatch('Foco', c.focus),
              swatch('Borda', c.borderStrong),
            ]),
          ]),
          group('Estados', [
            flow([
              swatch('Positivo', c.positive),
              swatch('Negativo', c.negative),
              swatch('Aviso', c.warning),
              swatch('Informação', c.info),
            ]),
          ]),
        ];
      case LibraryCase.type:
        return [
          group('Escala responsiva', [
            for (final (label, style, sample) in [
              ('hero', t.hero, 'R\$ 184.213,56'),
              ('display', t.display, 'Acompanhe sua carteira'),
              ('pageTitle', t.pageTitle, 'Minha carteira'),
              ('sectionTitle', t.sectionTitle, 'Renda acumulada'),
              ('body', t.body, 'Valores no período'),
              ('label', t.label, 'Última atualização'),
              ('kpi', t.kpi, 'R\$ 9.807,62'),
              ('bodyStrong', t.bodyStrong, '1.811,11   8.000,00'),
              ('caption', t.caption, 'Atualizado às 14:32'),
              ('overline', t.overline, 'TOPO'),
              ('axis', t.axis, 'Jan   Fev   Mar'),
              ('kbd', t.kbd, 'Ctrl K'),
            ]) ...[
              Text('$label  ·  ${style.fontSize} sp', style: t.label),
              const SizedBox(height: 6),
              Text(sample, style: style),
              Divider(height: 32, color: c.borderSubtle),
            ],
          ]),
        ];
      case LibraryCase.space:
        return [
          for (final d in [const CntDensity(), const CntDensity(compact: true)])
            group(d.compact ? 'Compacta' : 'Padrão', [
              for (final (label, v) in [
                ('Intervalo da lista', d.listGap),
                ('Interior do cartão', d.cardPadding),
                ('Entre seções', d.sectionGap),
                ('Entre título e conteúdo', d.titleGap),
                ('Entre rótulo e valor', d.labelGap),
                ('Altura do controle', d.controlHeight),
                ('Altura mínima da linha', d.rowMinHeight),
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 64,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: v,
                            height: 12,
                            color: c.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text('$label · ${v.toInt()} dp', style: t.body),
                      ),
                    ],
                  ),
                ),
            ]),
          group('Arredondamento', [
            flow([
              for (final (name, radius) in [
                ('Compacto', CntRadius.compact),
                ('Controle', CntRadius.control),
                ('Painel', CntRadius.panel),
                ('Cartão', CntRadius.card),
                ('Diálogo', CntRadius.overlay),
              ])
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    border: Border.all(color: c.primary),
                    borderRadius: BorderRadius.circular(radius),
                  ),
                  child: Text('$name · ${radius.toInt()} dp', style: t.body),
                ),
            ]),
          ]),
          group('Bordas', [
            flow([
              swatch('Sutil', c.borderSubtle),
              swatch('Forte', c.borderStrong),
              swatch('Foco', c.focus),
            ]),
          ]),
        ];
      case LibraryCase.actions:
        return [
          group('Carteira', [
            CntActionGroup(
              primary: FilledButton.icon(
                onPressed: () => announce('Movimentação de exemplo.'),
                icon: const Icon(LucideIcons.plus),
                label: const Text('Registrar movimentação'),
              ),
              secondary: [
                OutlinedButton.icon(
                  onPressed: () => announce('Cotações atualizadas no exemplo.'),
                  icon: const Icon(LucideIcons.refreshCw),
                  label: const Text('Atualizar preços'),
                ),
                CntActionLink(
                  label: 'Ver extrato',
                  onTap: () => announce('Extrato de exemplo.'),
                ),
              ],
            ),
          ]),
          group('Filtros', [
            CntActionBar(
              leading: TextButton.icon(
                onPressed: () => announce('Filtros redefinidos.'),
                icon: const Icon(LucideIcons.rotateCcw),
                label: const Text('Redefinir'),
              ),
              secondary: CntCancelButton(
                onPressed: () => announce('Alterações descartadas.'),
              ),
              primary: FilledButton.icon(
                onPressed: () => announce('Aplicado no exemplo.'),
                icon: const Icon(LucideIcons.check),
                label: const Text('Aplicar filtros'),
              ),
            ),
          ]),
          group('Ações por ativo', [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ALFA3', style: t.bodySemiBold),
                    Text('Energia', style: t.label),
                  ],
                ),
                Wrap(
                  spacing: 4,
                  children: [
                    IconButton(
                      tooltip: 'Criar alerta',
                      onPressed: () => announce('Alerta selecionado.'),
                      icon: const Icon(LucideIcons.bell),
                    ),
                    IconButton(
                      tooltip: 'Registrar compra',
                      style: CntActionStyles.of(
                        context,
                        CntActionKind.shortcut,
                      ),
                      onPressed: () =>
                          announce('Registro de ALFA3 selecionado.'),
                      icon: const Icon(LucideIcons.plus),
                    ),
                    CntActionMenu<String>(
                      label: 'Mais ações',
                      actions: const {
                        'Comparar': 'Comparar',
                        'Detalhes': 'Ver detalhes',
                      },
                      icons: const {
                        'Comparar': LucideIcons.scale,
                        'Detalhes': LucideIcons.scanSearch,
                      },
                      onSelected: announce,
                    ),
                  ],
                ),
              ],
            ),
          ]),
          group('Confirmação', [
            flow([
              FilledButton.icon(
                style: CntActionStyles.of(context, CntActionKind.danger),
                onPressed: () =>
                    announce('Simulação local. Nenhum dado foi excluído.'),
                icon: const Icon(LucideIcons.trash2),
                label: const Text('Zerar carteira'),
              ),
              FilledButton.icon(
                onPressed: null,
                icon: const Icon(LucideIcons.lock),
                label: const Text('Indisponível'),
              ),
            ]),
          ]),
          feedback(),
        ];
      case LibraryCase.fields:
        return [
          group('Movimentação', [const _MovementForm()]),
        ];
      case LibraryCase.choice:
        return [
          group('Classes incluídas', [
            for (final item in ['Ações', 'FIIs', 'ETFs'])
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(item, style: t.body),
                value: selected.contains(item),
                onChanged: (v) => setState(() {
                  if (v == true) {
                    selected.add(item);
                  } else {
                    selected.remove(item);
                  }
                }),
              ),
          ]),
          group('Base de consulta', [
            RadioGroup<String>(
              groupValue: basis,
              onChanged: (v) {
                if (v != null) setState(() => basis = v);
              },
              child: Column(
                children: [
                  for (final option in ['Pagamento', 'Data-com'])
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(option, style: t.body),
                      value: option,
                    ),
                ],
              ),
            ),
          ]),
          group('Preferências', [
            CntPreferenceSwitch(
              title: 'Avisos de pagamento',
              value: notify,
              onChanged: (v) => setState(() => notify = v),
            ),
            Text(
              '${selected.length} classes · $basis · Avisos ${notify ? 'ativos' : 'inativos'}',
              style: t.label,
            ),
          ]),
        ];
      case LibraryCase.paging:
        return [
          group('Ativos', [
            Text(
              'Itens ${(page - 1) * size + 1} a ${(page * size).clamp(1, 47)} de 47',
              style: t.bodySemiBold,
            ),
            CntPager(
              page: page,
              totalPages: (47 / size).ceil(),
              totalItems: 47,
              pageSize: size,
              onPageChanged: (v) => setState(() => page = v),
              onPageSizeChanged: (v) => setState(() {
                size = v;
                page = 1;
              }),
            ),
          ]),
        ];
      case LibraryCase.paths:
        final path = [
          [destinations[0], 'Meus ativos', 'ALFA3'],
          [destinations[1], 'Notícias', 'Calendário'],
          [destinations[2], 'Preferências', 'Tema'],
        ][destination];
        return [
          if (MediaQuery.sizeOf(context).width >= 768)
            group('Destinos', [
              CntUnderlineTabs<int>(
                items: [
                  for (int i = 0; i < 3; i++)
                    (id: i, label: destinations[i], count: null),
                ],
                selected: destination,
                onChanged: goTo,
              ),
            ]),
          group('Localização', [
            CntBreadcrumbs(
              path: path.take(level + 1).toList(),
              onNavigate: (i) => setState(() => level = i),
            ),
            const SizedBox(height: 14),
            Text(path[level], style: t.sectionTitle),
            if (level < 2)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() => level++),
                  child: Text('Abrir ${path[level + 1]}'),
                ),
              ),
          ]),
        ];
      case LibraryCase.notices:
        return [
          const CntNotice(
            type: CntNoticeType.info,
            message: 'Cotações com atraso de 15 minutos.',
          ),
          const SizedBox(height: 16),
          const CntNotice(
            type: CntNoticeType.success,
            message: 'Arquivo validado.',
          ),
          const SizedBox(height: 16),
          const CntNotice(
            type: CntNoticeType.warning,
            message: 'Dois ativos sem cotação.',
          ),
          const SizedBox(height: 16),
          recovered
              ? CntNotice(
                  type: CntNoticeType.success,
                  message: 'Consulta atualizada.',
                  action: TextButton(
                    onPressed: () => setState(() => recovered = false),
                    child: const Text('Simular falha'),
                  ),
                )
              : CntNotice(
                  type: CntNoticeType.error,
                  message: 'Não foi possível atualizar.',
                  action: TextButton(
                    onPressed: () => setState(() => recovered = true),
                    child: const Text('Tentar novamente'),
                  ),
                ),
        ];
      case LibraryCase.layers:
        return [
          group('Sobreposições', [
            flow([
              FilledButton(
                onPressed: () async {
                  final result = await showDialog<bool>(
                    context: context,
                    useRootNavigator: false,
                    builder: (ctx) => CntActionDialog(
                      icon: LucideIcons.trash2,
                      destructive: true,
                      title: 'Descartar alterações?',
                      content: const Text(
                        'O rascunho deste exemplo será removido.',
                      ),
                      primary: FilledButton.icon(
                        style: CntActionStyles.of(ctx, CntActionKind.danger),
                        onPressed: () => Navigator.pop(ctx, true),
                        icon: const Icon(LucideIcons.trash2),
                        label: const Text('Descartar'),
                      ),
                    ),
                  );
                  if (mounted) {
                    announce(
                      result == true
                          ? 'Rascunho descartado.'
                          : 'Rascunho preservado.',
                    );
                  }
                },
                child: const Text('Abrir diálogo'),
              ),
              OutlinedButton(
                onPressed: () => showCntRightDrawer<void>(
                  context: context,
                  useRootNavigator: false,
                  title: 'Detalhes do ativo',
                  body: Text('ALFA3 · Energia', style: t.body),
                ),
                child: const Text('Abrir painel'),
              ),
              OutlinedButton(
                onPressed: () => showCntRightDrawer<void>(
                  context: context,
                  title: 'Ações do ativo',
                  useRootNavigator: false,
                  body: Builder(
                    builder: (ctx) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final label in ['Comparar', 'Criar alerta'])
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              announce(label);
                            },
                            child: Text(label),
                          ),
                      ],
                    ),
                  ),
                ),
                child: const Text('Ações do ativo'),
              ),
            ]),
          ]),
          feedback(),
        ];
    }
  }
}

class _MovementForm extends StatefulWidget {
  const _MovementForm();

  @override
  State<_MovementForm> createState() => _MovementFormState();
}

class _MovementFormState extends State<_MovementForm> {
  final ticker = TextEditingController(text: 'ALFA3');
  final quantity = TextEditingController(text: '100');
  final price = TextEditingController(text: '32,50');
  String asset = 'Ações';
  bool attempted = false;
  DateTime? date;

  @override
  void dispose() {
    ticker.dispose();
    quantity.dispose();
    price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tickerValid = ticker.text.trim().isNotEmpty;
    final quantityValid = (parseContribution(quantity.text.trim()) ?? 0) > 0;
    final priceValid = (parseContribution(price.text.trim()) ?? 0) > 0;

    void refresh(String _) {
      if (attempted) setState(() {});
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        CntFieldPair(
          minFieldWidth: 146,
          first: CntFieldWell(
            label: 'Ativo',
            errorText: attempted && !tickerValid ? 'Informe o ticker.' : null,
            child: TextField(
              controller: ticker,
              onChanged: refresh,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.characters,
              style: context.cntText.bodySemiBold,
              decoration: CntFieldWell.innerDecoration(
                context,
                hintText: 'Ticker',
              ),
            ),
          ),
          second: CntSelectField<String>(
            label: 'Classe',
            value: asset,
            options: const {'Ações': 'Ações', 'FIIs': 'FIIs', 'ETFs': 'ETFs'},
            onChanged: (v) => setState(() => asset = v),
          ),
        ),
        CntFieldPair(
          minFieldWidth: 146,
          first: CntFieldWell(
            label: 'Quantidade',
            suffixText: 'un',
            errorText: attempted && !quantityValid
                ? 'Use um valor maior que zero.'
                : null,
            child: TextField(
              controller: quantity,
              onChanged: refresh,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: context.cntText.tableValue,
              decoration: CntFieldWell.innerDecoration(context, hintText: '0'),
            ),
          ),
          second: CntFieldWell(
            label: 'Preço unitário',
            prefixText: r'R$',
            errorText: attempted && !priceValid
                ? 'Use um preço maior que zero.'
                : null,
            child: TextField(
              controller: price,
              onChanged: refresh,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: context.cntText.tableValue,
              decoration: CntFieldWell.innerDecoration(
                context,
                hintText: '0,00',
              ),
            ),
          ),
        ),
        CntFieldPair(
          first: CntDateField(
            label: 'Data da operação',
            value: date,
            firstDate: DateTime(2000),
            lastDate: DateTime.now(),
            onChanged: (v) => setState(() => date = v),
            errorText: attempted && date == null ? 'Selecione uma data.' : null,
          ),
          second: const CntSelectField<String>(
            label: 'Moeda',
            options: {'BRL': 'Real brasileiro'},
            value: 'BRL',
            onChanged: null,
          ),
        ),
        Divider(height: 1, color: context.cnt.borderSubtle),
        CntActionBar(
          primary: FilledButton.icon(
            onPressed: () => setState(() => attempted = true),
            icon: const Icon(LucideIcons.arrowRight),
            iconAlignment: IconAlignment.end,
            label: const Text('Continuar'),
          ),
          secondary: TextButton(
            onPressed: () => setState(() {
              date = null;
              attempted = false;
              asset = 'Ações';
              ticker.clear();
              price.clear();
              quantity.clear();
            }),
            child: const Text('Limpar'),
          ),
        ),
        if (attempted &&
            tickerValid &&
            quantityValid &&
            priceValid &&
            date != null)
          CntNotice(
            type: CntNoticeType.success,
            message: '$asset · Data preenchida. Nenhuma operação gravada.',
          ),
      ],
    );
  }
}
