import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_calendar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _desktop = Size(1200, 640);
const _phone = Size(390, 640);

const _footer = CntActionBar(
  secondary: CntButton.quiet(label: 'Cancelar', onPressed: storyNoop),
  primary: CntButton(label: 'Salvar', onPressed: storyNoop),
);

void _drawer(BuildContext context) => showCntRightDrawer<void>(
  context: context,
  useRootNavigator: false,
  title: 'WEGE3',
  subtitle: 'WEG · Ações BR',
  body: const Text('Conteúdo do painel, com rolagem própria.'),
  footer: _footer,
);

void _panel(BuildContext context) => showCntAdaptivePanel<void>(
  context: context,
  useRootNavigator: false,
  builder: (context) => ColoredBox(
    color: context.cnt.surface,
    child: const SizedBox.expand(
      child: Padding(
        padding: EdgeInsets.all(CntSpace.x6),
        child: Text('Conteúdo livre, sem título nem rodapé.'),
      ),
    ),
  ),
);

void _nested(BuildContext context) => showCntRightDrawer<void>(
  context: context,
  useRootNavigator: false,
  title: 'WEGE3',
  body: Builder(
    builder: (context) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted && ModalRoute.of(context)!.isCurrent) {
          showCntRightDrawer<void>(
            context: context,
            useRootNavigator: false,
            title: 'Movimentação de 12/03/2026',
            body: const Text('O segundo painel cobre o primeiro.'),
          );
        }
      });
      return const Text('Conteúdo do primeiro painel.');
    },
  ),
);

void _sheet(BuildContext context) => showCntSheet<void>(
  context: context,
  useRootNavigator: false,
  title: 'Mais seções',
  body: Column(
    spacing: CntSpace.x3,
    children: [
      for (final (icon, title) in [
        (LucideIcons.flame, 'Independência'),
        (LucideIcons.receipt, 'Imposto de renda'),
      ])
        CntLinkCard(icon: icon, title: title, onTap: storyNoop),
    ],
  ),
);

class _OpenTooltip extends StatefulWidget {
  const _OpenTooltip();

  @override
  State<_OpenTooltip> createState() => _OpenTooltipState();
}

class _OpenTooltipState extends State<_OpenTooltip> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      void visit(Element element) {
        element is StatefulElement && element.state is RawTooltipState
            ? (element.state as RawTooltipState).ensureTooltipVisible()
            : element.visitChildren(visit);
      }

      if (mounted) context.visitChildElements(visit);
    });
  }

  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.only(top: CntSpace.x12),
      child: CntTooltip(
        message: 'Média do que você pagou, com as taxas.',
        child: CntButton.secondary(label: 'Preço médio', onPressed: storyNoop),
      ),
    ),
  );
}

/// Aberto, com o gatilho por baixo.
class _OpenPopover extends StatefulWidget {
  const _OpenPopover({this.arrow = false});
  final bool arrow;

  @override
  State<_OpenPopover> createState() => _OpenPopoverState();
}

class _OpenPopoverState extends State<_OpenPopover> {
  bool _asked = false;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(CntSpace.x6),
    child: Align(
      alignment: Alignment.topLeft,
      child: CntPopover(
        arrow: widget.arrow,
        builder: (_, node, toggle, open) {
          if (!_asked) {
            _asked = true;
            WidgetsBinding.instance.addPostFrameCallback((_) => toggle());
          }
          return CntButton.secondary(
            label: 'Preço / lucro',
            focusNode: node,
            selected: open,
            onPressed: toggle,
          );
        },
        content: (context) => Text(
          'Quantos anos de lucro o preço da ação representa.',
          style: context.cntText.body,
        ),
      ),
    ),
  );
}

void _dialog(BuildContext context, {required bool destructive}) =>
    showCntDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => CntActionDialog(
        title: destructive ? 'Excluir movimentação?' : 'Salvar rascunho?',
        icon: destructive
            ? LucideIcons.trash2
            : LucideIcons.messageCircleQuestionMark,
        destructive: destructive,
        content: Text(
          destructive
              ? 'O preço médio de WEGE3 será recalculado.'
              : 'Você pode continuar depois, neste aparelho.',
        ),
        action: destructive ? 'Excluir' : 'Salvar',
      ),
    );

void _wipe(BuildContext context) => showCntDialog<void>(
  context: context,
  useRootNavigator: false,
  builder: (_) => const CntActionDialog(
    title: 'Apagar a carteira?',
    icon: LucideIcons.trash2,
    destructive: true,
    content: Text('As posições e as movimentações saem da sua conta.'),
    action: 'Apagar carteira',
    confirmWord: 'ZERAR',
  ),
);

void _calendar(BuildContext context, {int year = 2025}) => showCntCalendar(
  context: context,
  useRootNavigator: false,
  initialDate: DateTime(year, 6, 13),
  firstDate: DateTime(year - 20),
  lastDate: DateTime(2025, 6, 20),
  helpText: 'Data da operação',
);

/// Com a lista de anos à vista. Longe do ano corrente, que tem contorno: a imagem
/// de referência mudaria na virada do ano.
void _calendarYears(BuildContext context) {
  _calendar(context, year: 2010);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    void visit(Element element) {
      if (element.widget case CntTooltip(
        message: 'Escolher ano',
        child: CntPressable(:final onTap?),
      )) {
        onTap();
      } else {
        element.visitChildren(visit);
      }
    }

    if (context.mounted) {
      Navigator.of(context).context.visitChildElements(visit);
    }
  });
}

/// A célula do dia muda com a plataforma, e não com a largura.
class _CalendarStage extends StatelessWidget {
  const _CalendarStage(this.platform, this.size, {this.open = _calendar});

  final TargetPlatform platform;
  final Size size;
  final void Function(BuildContext context) open;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(platform: platform),
    child: StoryStage(size: size, open: open),
  );
}

final layerStories = <CatalogStory>[
  CatalogStory(
    'showCntRightDrawer',
    StoryFamily.layers,
    'Detalhe ou formulário sem sair da tela. No celular vira folha.\n'
        'O título e o rodapé ficam fixos, o conteúdo rola.',
    (_) => const [
      ('Computador', StoryStage(size: _desktop, open: _drawer)),
      ('Celular', StoryStage(size: _phone, open: _drawer)),
      ('Segundo nível', StoryStage(size: _desktop, open: _nested)),
    ],
  ),
  CatalogStory(
    'showCntSheet',
    StoryFamily.layers,
    'Folha inferior com a altura do conteúdo, até 90% da tela.\n'
        'Detalhe e formulário usam showCntRightDrawer, que já vira folha.',
    (_) => const [('Celular', StoryStage(size: _phone, open: _sheet))],
  ),
  CatalogStory(
    'showCntAdaptivePanel',
    StoryFamily.layers,
    'A camada de showCntRightDrawer, sem cabeçalho.\n'
        'Só para conteúdo que já traz título e botão de fechar.',
    (_) => const [
      ('Computador', StoryStage(size: _desktop, open: _panel)),
      ('Celular', StoryStage(size: _phone, open: _panel)),
    ],
  ),
  CatalogStory(
    'showCntDialog',
    StoryFamily.layers,
    'Diálogo é para decidir ou confirmar.\n'
        'Com mais de três campos, use o painel lateral.',
    (_) => const [
      (
        'Palavra digitada antes de apagar tudo',
        StoryStage(size: Size(720, 480), open: _wipe),
      ),
    ],
    covers: ['CntDialog'],
  ),
  CatalogStory(
    'CntPopover',
    StoryFamily.layers,
    'Conteúdo livre junto do gatilho. Fecha com Esc e com um clique fora.\n'
        'Uma lista de escolha usa o menu.',
    (_) => const [
      ('Aberto', StoryStage(size: Size(480, 200), child: _OpenPopover())),
      (
        'Com seta',
        StoryStage(size: Size(480, 200), child: _OpenPopover(arrow: true)),
      ),
    ],
  ),
  CatalogStory(
    'CntTooltip',
    StoryFamily.layers,
    'Uma frase sobre um controle, no mouse, no foco e no toque longo.\n'
        'Só texto. Informação necessária fica na tela.',
    (_) => const [
      ('Aberto', StoryStage(size: Size(480, 160), child: _OpenTooltip())),
    ],
  ),
  CatalogStory(
    'CntActionDialog',
    StoryFamily.layers,
    'Confirmação curta. O título faz a pergunta e o botão repete o verbo.\n'
        'Formulário longo vai para o painel.',
    (_) => [
      (
        'Confirmação',
        StoryStage(
          size: const Size(720, 400),
          open: (context) => _dialog(context, destructive: false),
        ),
      ),
      (
        'Exclusão, no celular',
        StoryStage(
          size: const Size(390, 480),
          open: (context) => _dialog(context, destructive: true),
        ),
      ),
    ],
  ),
  CatalogStory(
    'CntBottomSheetContainer',
    StoryFamily.layers,
    'Mantém o fim da folha acima da barra do sistema.\n'
        'Toda folha inferior própria usa este invólucro.',
    (context) => [
      (
        'Com barra do sistema de 32 px',
        StoryPhone(
          MediaQuery(
            data: MediaQuery.of(context).copyWith(
              viewPadding: const EdgeInsets.only(bottom: CntSpace.x8),
              padding: const EdgeInsets.only(bottom: CntSpace.x8),
            ),
            child: ColoredBox(
              color: context.cnt.overlay,
              child: const CntBottomSheetContainer(child: _footer),
            ),
          ),
        ),
      ),
    ],
  ),
  CatalogStory(
    'showCntCalendar',
    StoryFamily.layers,
    'Escolha de um dia, sempre em português.\n'
        'Os dias fora do período ficam apagados.',
    (_) => const [
      ('Com ponteiro', _CalendarStage(TargetPlatform.windows, Size(720, 600))),
      ('No toque', _CalendarStage(TargetPlatform.android, _phone)),
      (
        'Lista de anos',
        _CalendarStage(TargetPlatform.android, _phone, open: _calendarYears),
      ),
    ],
  ),
];
