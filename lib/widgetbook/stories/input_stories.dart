import 'package:comprei_no_topo_app/core/copy/cnt_terms.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_combobox.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_controls.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_file_drop.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_filter_bar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_slider_field.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_term_help.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_text_fields.dart';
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

Widget _number(
  String label,
  double initial, {
  CntNumberKind kind = CntNumberKind.money,
  bool stepper = false,
  int? decimals,
}) => StoryValue<double?>(
  initial,
  (value, set) => CntNumberField(
    label: label,
    kind: kind,
    stepper: stepper,
    decimals: decimals,
    value: value,
    onChanged: set,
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
    'CntTextField',
    StoryFamily.input,
    'Texto de uma linha. O rótulo fica acima e o exemplo não o substitui.\n'
        'Valide ao sair do campo. A mensagem ocupa a linha da ajuda.',
    (_) => [
      (
        'Vazio com exemplo, e opcional com ajuda',
        CntFieldPair(
          first: CntTextField(label: 'Corretora', hint: 'Nome da corretora'),
          second: CntTextField(
            label: 'Observação',
            optional: true,
            helper: 'Aparece só para você.',
          ),
        ),
      ),
      (
        'Com limpar, e sensível',
        CntFieldPair(
          first: _Filled(
            'Exemplo Investimentos',
            (text) => CntTextField(
              label: 'Corretora',
              controller: text,
              clearable: true,
            ),
          ),
          second: _Filled(
            'segredo',
            (text) => CntTextField(
              label: 'Chave de acesso',
              controller: text,
              sensitive: true,
            ),
          ),
        ),
      ),
      (
        'Erro, e somente leitura',
        CntFieldPair(
          first: _Filled(
            'A',
            (text) => CntTextField(
              label: 'Nome da carteira',
              controller: text,
              error: 'Use ao menos três letras.',
            ),
          ),
          second: _Filled(
            'ALFA3',
            (text) =>
                CntTextField(label: 'Ativo', controller: text, readOnly: true),
          ),
        ),
      ),
      (
        'Desabilitado, no celular',
        const StoryPhone(
          CntTextField(label: 'Corretora', hint: 'Nome', enabled: false),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntNumberField',
    StoryFamily.input,
    'Dinheiro, percentual e quantidade. Formata ao sair do campo.\n'
        'As setas somam um passo; com Shift, dez.',
    (_) => [
      (
        'Dinheiro e percentual',
        CntFieldPair(
          first: _number('Preço', 1234.5),
          second: _number('Rentabilidade', 12.75, kind: CntNumberKind.percent),
        ),
      ),
      (
        'Quantidade com botões, e dólar com erro',
        CntFieldPair(
          first: _number(
            'Quantidade',
            .0425,
            kind: CntNumberKind.quantity,
            stepper: true,
          ),
          second: const CntNumberField(
            label: 'Preço-alvo',
            currency: 'US\$',
            value: 0,
            error: 'Informe um valor maior que zero.',
            onChanged: storyNoop,
          ),
        ),
      ),
      (
        'Mais casas, para preço de cripto e fração',
        CntFieldPair(
          first: _number('Preço por moeda', .0000123456, decimals: 12),
          second: _number('Preço da fração', 12.346, decimals: 12),
        ),
      ),
      (
        'Celular',
        StoryPhone(
          _number('Cotas', 100, kind: CntNumberKind.integer, stepper: true),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntSearchField',
    StoryFamily.input,
    'Filtra o que já está na tela ou busca enquanto se digita.\n'
        'Para escolher um item de uma lista, use CntCombobox.',
    (_) => [
      (
        'Vazio com atalho',
        const CntSearchField(
          hint: 'Buscar ativo',
          shortcut: CntKbd.command('K'),
        ),
      ),
      (
        'Com texto, e buscando',
        CntFieldPair(
          first: _Filled(
            'lume',
            (text) => CntSearchField(hint: 'Buscar ativo', controller: text),
          ),
          second: _Filled(
            'lume',
            (text) => CntSearchField(
              hint: 'Buscar ativo',
              controller: text,
              loading: true,
            ),
          ),
        ),
      ),
      (
        'Desabilitado',
        const CntSearchField(hint: 'Buscar ativo', enabled: false),
      ),
      (
        'Sem borda, no topo de uma camada',
        const CntSearchField.command(hint: 'Ativo, seção ou ação'),
      ),
      (
        'Sem borda, com texto',
        _Filled(
          'lume',
          (text) => CntSearchField.command(
            hint: 'Ativo, seção ou ação',
            controller: text,
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntCombobox',
    StoryFamily.input,
    'Escolhe um ativo digitando código ou nome.\n'
        'A lista mostra busca, resultado, vazio e falha no mesmo lugar.',
    (_) => [
      (
        'Fechado, e com erro',
        const CntFieldPair(
          first: _Combobox(),
          second: _Combobox(error: 'Escolha um ativo da lista.'),
        ),
      ),
      (
        'Aberto',
        const StoryStage(
          size: Size(400, 320),
          child: Padding(
            padding: EdgeInsets.all(CntSpace.x4),
            child: _Combobox(open: true),
          ),
        ),
      ),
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
        'Sem escolha, somente leitura e desabilitado',
        Column(
          spacing: CntSpace.x4,
          children: [
            for (final (value, onChanged, enabled)
                in <(String?, ValueChanged<String>?, bool)>[
                  (null, storyNoop, true),
                  ('etfs', null, true),
                  ('etfs', storyNoop, false),
                ])
              CntSelectField<String>(
                label: 'Classe',
                options: _classes,
                placeholder: 'Escolha uma classe',
                value: value,
                enabled: enabled,
                onChanged: onChanged,
              ),
          ],
        ),
      ),
      (
        'Lista aberta, com grupos',
        StoryStage(
          size: const Size(360, 280),
          open: (context) => openCntMenu<String>(
            context,
            label: 'Classe',
            choice: true,
            entries: const [
              CntMenuGroup('Renda variável'),
              CntMenuItem(value: 'acoes', label: 'Ações BR', checked: false),
              CntMenuItem(value: 'fiis', label: 'FIIs', checked: true),
              CntMenuGroup('Fundos'),
              CntMenuItem(value: 'etfs', label: 'ETFs', checked: false),
            ],
          ),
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
    'Data de um evento, digitada, colada ou escolhida no calendário.\n'
        'Fora do período, o campo diz quais datas valem.',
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
    'CntDateRange',
    StoryFamily.input,
    'Período de uma lista ou de um relatório, com os atalhos mais usados.\n'
        'Sem data de um lado, não há limite daquele lado.',
    (_) {
      Widget range(CntDateSpan initial) => StoryValue<CntDateSpan>(
        initial,
        (value, set) => CntDateRange(
          value: value,
          onChanged: set,
          firstDate: DateTime(2020),
          lastDate: DateTime(2025, 12, 31),
          today: DateTime(2025, 6, 13),
        ),
      );
      return [
        (
          'Atalho escolhido',
          range((from: DateTime(2025, 6), to: DateTime(2025, 6, 30))),
        ),
        (
          'Fim antes do início',
          range((from: DateTime(2025, 6, 10), to: DateTime(2025, 6, 2))),
        ),
        ('Celular, sem limite', StoryPhone(range((from: null, to: null)))),
      ];
    },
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
        'Com marca de referência e direto sobre o fundo da tela',
        StoryValue(
          .4,
          (value, set) => CntSlider(
            value: value,
            min: 0,
            max: 1,
            reference: .65,
            onCanvas: true,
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
    'CntSliderField',
    StoryFamily.input,
    'Deslizante com rótulo e valor, para simular e filtrar.\n'
        'O valor acompanha o dedo; o cálculo roda quando ele sai.',
    (_) {
      Widget field({
        bool editable = false,
        bool enabled = true,
        Widget? help,
      }) => StoryValue(
        9.5,
        (value, set) => CntSliderField(
          label: 'Rendimento por ano',
          help: help,
          value: value,
          min: 0,
          max: 20,
          divisions: 40,
          reference: 12,
          onCanvas: true,
          minLabel: '0%',
          maxLabel: '20%',
          editable: editable,
          format: CntFormat.percent,
          onChangeEnd: enabled ? set : null,
        ),
      );
      return [
        (
          'Com ajuda e referência',
          field(help: const CntTermHelpButton(CntTerm.rendimento12m)),
        ),
        ('Com número exato', field(editable: true)),
        ('Desabilitado', field(enabled: false)),
        ('Celular', StoryPhone(field(editable: true))),
      ];
    },
  ),
  CatalogStory(
    'CntCheckbox',
    StoryFamily.input,
    'Marca itens de uma lista, com efeito ao gravar.\n'
        'Para efeito imediato, use CntSwitch.',
    (_) => [
      (
        'Desmarcada, marcada e em parte',
        StoryValue<bool?>(
          null,
          (value, set) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CntCheckbox(label: 'Ações BR', value: value, onChanged: set),
              const CntCheckbox(
                label: 'FIIs',
                value: true,
                onChanged: storyNoop,
              ),
              const CntCheckbox(
                label: 'ETFs',
                value: false,
                onChanged: storyNoop,
              ),
            ],
          ),
        ),
      ),
      (
        'Erro, desabilitada e sem rótulo à vista',
        storyRow(const [
          CntCheckbox(
            label: 'Aceito os termos',
            value: false,
            error: true,
            onChanged: storyNoop,
          ),
          CntCheckbox(label: 'Indisponível', value: true, onChanged: null),
          CntCheckbox(
            label: 'Selecionar LUME3',
            labelVisible: false,
            value: true,
            onChanged: storyNoop,
          ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntRadioGroup',
    StoryFamily.input,
    'Escolha única com todas as opções à vista. As setas mudam a escolha.\n'
        'Com muitas opções, use CntSelectField.',
    (_) => [
      (
        'Normal',
        StoryValue(
          'fiis',
          (value, set) => CntRadioGroup<String>(
            label: 'Classe',
            options: _classes,
            value: value,
            onChanged: set,
          ),
        ),
      ),
      (
        'Desabilitado',
        const CntRadioGroup<String>(
          label: 'Classe',
          options: _classes,
          value: 'etfs',
          onChanged: null,
        ),
      ),
    ],
    covers: ['CntRadio'],
  ),
  CatalogStory(
    'CntSwitch',
    StoryFamily.input,
    'Liga e desliga com efeito imediato, sem texto próprio.\n'
        'Com título e apoio, use CntPreferenceSwitch.',
    (_) => [
      (
        'Desligado, ligado e desabilitados',
        storyRow([
          for (final initial in [false, true])
            StoryValue(
              initial,
              (value, set) =>
                  CntSwitch(label: 'Avisos', value: value, onChanged: set),
            ),
          for (final value in [false, true])
            CntSwitch(label: 'Avisos', value: value, onChanged: null),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntChoiceChips',
    StoryFamily.input,
    'Escolha única entre valores curtos, como um rendimento desejado.\n'
        'Para trocar a visão da tela, use CntSegmentedTabs.',
    (_) => [
      (
        'Normal',
        StoryValue(
          6,
          (value, set) => CntChoiceChips<int>(
            label: 'Rendimento desejado',
            options: const {4: '4%', 6: '6%', 8: '8%', 10: '10%'},
            value: value,
            onChanged: set,
          ),
        ),
      ),
      (
        'Sem escolha e desabilitado',
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final onChanged in <ValueChanged<int>?>[storyNoop, null])
              CntChoiceChips<int>(
                label: 'Rendimento desejado',
                options: const {4: '4%', 6: '6%', 8: '8%'},
                value: onChanged == null ? 6 : null,
                onChanged: onChanged,
              ),
          ],
        ),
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
      (
        'Com contagem, X próprio e desabilitados',
        storyRow(const [
          CntFilterChip(
            label: 'Em alta',
            count: 12,
            selected: false,
            onTap: storyNoop,
          ),
          CntFilterChip(
            label: 'FIIs',
            selected: true,
            removeTooltip: 'Remover FIIs',
            onRemove: storyNoop,
            onTap: null,
          ),
          CntFilterChip(
            label: 'ETFs',
            selected: true,
            enabled: false,
            onTap: storyNoop,
          ),
          CntFilterChip(
            label: 'BDRs',
            selected: false,
            enabled: false,
            onTap: storyNoop,
          ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntFilterMenu',
    StoryFamily.input,
    'Filtro ou ordenação com uma escolha, em pouco espaço.\n'
        'O botão mostra o valor. Ativo avisa que a lista está filtrada.',
    (_) => [
      (
        'Normal, ativo, com prefixo e desabilitado',
        storyRow([
          for (final (prefix, active, enabled) in [
            (null, false, true),
            (null, true, true),
            ('Classe', true, true),
            (null, false, false),
          ])
            CntFilterMenu<String?>(
              tooltip: 'Filtrar por classe',
              prefix: prefix,
              icon: prefix == null ? LucideIcons.listFilter : null,
              options: const {null: 'Todas as classes', ..._classes},
              selected: active ? 'fiis' : null,
              active: active,
              enabled: enabled,
              onSelected: storyNoop,
            ),
        ]),
      ),
    ],
  ),
  CatalogStory(
    'CntFileDrop',
    StoryFamily.input,
    'Escolha de um arquivo para importar. No computador, também aceita soltar.\n'
        'Confira o formato e diga no erro o que fazer.',
    (_) {
      Widget area(CntFileStatus status, {bool canDrop = true}) => CntFileDrop(
        formats: 'CSV, XLSX ou JSON',
        status: status,
        canDrop: canDrop,
        onPick: storyNoop,
        onDrop: storyNoop,
      );
      return [
        ('Repouso', area(const CntFileIdle())),
        ('Lendo', area(const CntFileReading('carteira.xlsx', progress: .4))),
        ('Pronto', area(const CntFileReady('carteira.xlsx', size: 184320))),
        (
          'Erro',
          area(
            const CntFileFailed(
              'O arquivo não tem a coluna Ativo. Exporte de novo e tente.',
            ),
          ),
        ),
        (
          'Celular, só o botão',
          StoryPhone(area(const CntFileIdle(), canDrop: false)),
        ),
      ];
    },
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

/// Campo que começa preenchido.
class _Filled extends StatefulWidget {
  const _Filled(this.text, this.builder);
  final String text;
  final Widget Function(TextEditingController text) builder;

  @override
  State<_Filled> createState() => _FilledState();
}

class _FilledState extends State<_Filled> {
  late final _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_text);
}

class _Combobox extends StatefulWidget {
  const _Combobox({this.open = false, this.error});
  final bool open;
  final String? error;

  @override
  State<_Combobox> createState() => _ComboboxState();
}

class _ComboboxState extends State<_Combobox> {
  final _node = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    if (!widget.open) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _node.requestFocus();
    });
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CntCombobox<String>(
    label: 'Ativo',
    hint: 'Código ou nome',
    focusNode: _node,
    error: widget.error,
    onSearch: (query) => setState(() => _query = query.toUpperCase()),
    onSelected: storyNoop,
    onEmptyAction: storyNoop,
    suggestions: [
      for (final (ticker, about, price) in [
        ('ALFA3', 'B3 · Ação', 'R\$ 34,20'),
        ('BETA4', 'B3 · Ação', 'R\$ 12,08'),
        ('LUME11', 'B3 · FII', 'R\$ 98,75'),
      ])
        if (ticker.contains(_query))
          CntSuggestion(
            value: ticker,
            title: ticker,
            subtitle: about,
            trailing: Text(price, style: context.cntText.body),
          ),
    ],
  );
}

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
