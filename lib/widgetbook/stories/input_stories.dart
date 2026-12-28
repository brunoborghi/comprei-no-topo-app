import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _classes = {'acoes': 'Ações BR', 'fiis': 'FIIs', 'etfs': 'ETFs'};

Widget _well(
  String label,
  String text, {
  String? prefix,
  String? suffix,
  String? helper,
  String? error,
  bool readOnly = false,
  bool enabled = true,
}) => CntFieldWell(
  label: label,
  prefixText: prefix,
  suffixText: suffix,
  helperText: helper,
  errorText: error,
  readOnly: readOnly,
  enabled: enabled,
  child: Builder(
    builder: (context) => TextFormField(
      initialValue: text,
      readOnly: readOnly,
      enabled: enabled,
      style: context.cntText.body,
      decoration: CntFieldWell.innerDecoration(context),
    ),
  ),
);

final inputStories = <CatalogStory>[
  CatalogStory(
    'CntFieldWell',
    StoryFamily.input,
    'Moldura de qualquer campo: rótulo sempre visível, controle e linha de apoio.\n'
        'O erro diz o que corrigir e substitui a ajuda.',
    (_) => [
      (
        'Normal, com ajuda',
        _well('Preço', '34,20', prefix: 'R\$ ', helper: 'Preço pago por cota.'),
      ),
      ('Com unidade à direita', _well('Meta', '40', suffix: '%')),
      (
        'Erro',
        _well(
          'Quantidade',
          '0',
          error: 'Informe uma quantidade maior que zero.',
        ),
      ),
      (
        'Somente leitura',
        _well('Total', '3.420,00', prefix: 'R\$ ', readOnly: true),
      ),
      ('Desabilitado', _well('Corretora', 'Exemplo', enabled: false)),
    ],
  ),
  CatalogStory(
    'CntFieldPair',
    StoryFamily.input,
    'Dois campos relacionados. Cada um guarda o próprio rótulo e o próprio erro.\n'
        'Empilha quando não há largura para os dois.',
    (_) {
      final pair = CntFieldPair(
        first: _well('Quantidade', '100'),
        second: _well('Preço', '34,20', error: 'Preço acima do máximo do dia.'),
      );
      return [('Largo', pair), ('Celular', StoryPhone(pair))];
    },
  ),
  CatalogStory(
    'CntSelectField',
    StoryFamily.input,
    'Uma escolha entre poucas opções conhecidas.\n'
        'Sem função de troca, o valor continua visível e não abre.',
    (_) => [
      (
        'Normal',
        StoryValue(
          'acoes',
          (value, set) => CntSelectField<String>(
            label: 'Classe',
            options: _classes,
            value: value,
            onChanged: set,
          ),
        ),
      ),
      (
        'Erro',
        const CntSelectField<String>(
          label: 'Classe',
          options: _classes,
          value: 'fiis',
          onChanged: storyNoop,
          errorText: 'Este ativo não é um FII.',
        ),
      ),
      (
        'Desabilitado',
        const CntSelectField<String>(
          label: 'Classe',
          options: _classes,
          value: 'etfs',
          onChanged: null,
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntDropdown',
    StoryFamily.input,
    'Menu dentro de CntFieldWell quando a escolha pode ficar vazia.\n'
        'Com valor obrigatório, use CntSelectField.',
    (_) => [
      for (final (label, initial, enabled) in [
        ('Vazio', null, true),
        ('Com valor', 'fiis', true),
        ('Desabilitado', 'etfs', false),
      ])
        (
          label,
          CntFieldWell(
            label: 'Classe',
            padding: EdgeInsets.zero,
            enabled: enabled,
            child: StoryValue<String?>(
              initial,
              (value, set) => CntDropdown<String>(
                value: value,
                hint: const Text('Escolha uma classe'),
                onChanged: enabled ? set : null,
                items: [
                  for (final MapEntry(:key, :value) in _classes.entries)
                    DropdownMenuItem(value: key, child: Text(value)),
                ],
              ),
            ),
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntDateField',
    StoryFamily.input,
    'Data de um evento. Abre o calendário no mês do valor atual.\n'
        'Datas fora do período aparecem apagadas no calendário.',
    (_) => [
      for (final (label, initial, error, enabled) in [
        ('Vazio', null, null, true),
        ('Com valor', DateTime(2025, 6, 13), null, true),
        ('Erro', null, 'Selecione uma data.', true),
        ('Desabilitado', DateTime(2025, 6, 13), null, false),
      ])
        (
          label,
          StoryValue<DateTime?>(
            initial,
            (value, set) => CntDateField(
              label: 'Data da operação',
              value: value,
              firstDate: DateTime(2020),
              lastDate: DateTime(2025, 12, 31),
              onChanged: enabled ? set : null,
              errorText: error,
            ),
          ),
        ),
    ],
  ),
  CatalogStory(
    'CntPreferenceSwitch',
    StoryFamily.input,
    'Liga ou desliga uma preferência, com efeito imediato.\n'
        'A linha inteira é o alvo do toque.',
    (_) => [
      (
        'Desligado, com apoio e ícone',
        StoryValue(
          false,
          (value, set) => CntPreferenceSwitch(
            title: 'Avisos de pagamento',
            subtitle: 'Mostra os proventos da semana.',
            icon: LucideIcons.bell,
            value: value,
            onChanged: set,
          ),
        ),
      ),
      (
        'Ligado',
        StoryValue(
          true,
          (value, set) => CntPreferenceSwitch(
            title: 'Densidade compacta',
            value: value,
            onChanged: set,
          ),
        ),
      ),
      (
        'Desabilitado',
        const CntPreferenceSwitch(
          title: 'Tema do sistema',
          subtitle: 'Indisponível neste aparelho.',
          value: true,
          onChanged: null,
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntSlider',
    StoryFamily.input,
    'Ajuste aproximado dentro de um intervalo curto.\n'
        'Mostre o valor ao lado e grave só quando o dedo sair.',
    (_) => [
      (
        'Contínuo',
        StoryValue(
          .4,
          (value, set) =>
              CntSlider(value: value, min: 0, max: 1, onChanged: set),
        ),
      ),
      (
        'Com passos',
        StoryValue(
          6.0,
          (value, set) => CntSlider(
            value: value,
            min: 0,
            max: 12,
            divisions: 12,
            onChanged: set,
          ),
        ),
      ),
      (
        'Desabilitado',
        const CntSlider(value: .7, min: 0, max: 1, onChanged: null),
      ),
    ],
  ),
  CatalogStory(
    'CntFilterChip',
    StoryFamily.input,
    'Escolha de filtro ou filtro já aplicado, que se remove no toque.\n'
        'Use múltipla escolha quando mais de um puder ficar ligado.',
    (context) => [
      (
        'Escolha única',
        storyRow(const [
          CntFilterChip(label: 'Todos', selected: true, onTap: storyNoop),
          CntFilterChip(label: 'Recebidos', selected: false, onTap: storyNoop),
        ]),
      ),
      (
        'Múltipla escolha, com ícone e com cor de classe',
        storyRow([
          const CntFilterChip(
            label: 'Favoritos',
            icon: LucideIcons.star,
            multi: true,
            selected: true,
            onTap: storyNoop,
          ),
          CntFilterChip(
            label: 'FIIs',
            dotColor: context.cnt.assetClassColor('FIIs'),
            multi: true,
            selected: false,
            onTap: storyNoop,
          ),
        ]),
      ),
      (
        'Aplicado, com remoção',
        const Align(
          alignment: Alignment.centerLeft,
          child: CntFilterChip(
            label: 'DY acima de 6%',
            selected: true,
            removeTooltip: 'Remover DY acima de 6%',
            onTap: storyNoop,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntFilterMenu',
    StoryFamily.input,
    'Filtro ou ordenação com uma escolha, em pouco espaço.\n'
        'Ativo muda de cor, para avisar que a lista está filtrada.',
    (_) => [
      (
        'Normal, ativo e compacto',
        storyRow([
          for (final (active, compact) in [
            (false, false),
            (true, false),
            (true, true),
          ])
            CntFilterMenu<String?>(
              tooltip: 'Filtrar por classe',
              icon: LucideIcons.listFilter,
              options: const {null: 'Todas as classes', ..._classes},
              selected: active ? 'fiis' : null,
              active: active,
              compact: compact,
              onSelected: storyNoop,
            ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntFilterBar',
    StoryFamily.input,
    'Busca e filtros de uma lista. A busca vale na hora, os filtros ao aplicar.\n'
        'Os filtros aplicados ficam visíveis e saem um a um.',
    (_) => const [
      ('Sem filtros', _FilterBar()),
      ('Com filtros aplicados', _FilterBar(applied: {'FIIs', 'Em alta'})),
      ('Painel aberto', _FilterBar(applied: {'FIIs'}, open: true)),
      (
        'Celular',
        StoryPhone(_FilterBar(applied: {'FIIs', 'Em alta'}, text: 'lume')),
      ),
    ],
  ),
];

class _FilterBar extends StatefulWidget {
  const _FilterBar({
    this.applied = const {},
    this.open = false,
    this.text = '',
  });
  final Set<String> applied;
  final bool open;
  final String text;

  @override
  State<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<_FilterBar> {
  late final _search = TextEditingController(text: widget.text);
  late Set<String> _applied = widget.applied;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CntFilterBar<Set<String>>(
    controller: _search,
    placeholder: 'Buscar ativo',
    query: _search.text,
    applied: _applied,
    empty: const {},
    initiallyOpen: widget.open,
    tags: {
      for (final tag in _applied) tag: {..._applied}..remove(tag),
    },
    onSearch: storyNoop,
    onApply: (next, _) => setState(() => _applied = next),
    builder: (context, draft, edit, wide) => storyRow([
      for (final option in ['Ações BR', 'FIIs', 'Em alta'])
        CntFilterChip(
          label: option,
          multi: true,
          selected: draft.contains(option),
          onTap: () => edit(
            draft.contains(option)
                ? ({...draft}..remove(option))
                : {...draft, option},
          ),
        ),
    ]),
  );
}
