import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_actions.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_calendar.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

const _desktop = Size(1200, 640);
const _phone = Size(390, 640);

const _footer = CntActionBar(
  secondary: CntCancelButton(onPressed: storyNoop),
  primary: FilledButton(onPressed: storyNoop, child: Text('Salvar')),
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

void _dialog(BuildContext context, {required bool destructive}) =>
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (context) => CntActionDialog(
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
        primary: FilledButton(
          style: destructive
              ? CntActionStyles.of(context, CntActionKind.danger)
              : null,
          onPressed: storyNoop,
          child: Text(destructive ? 'Excluir' : 'Salvar'),
        ),
      ),
    );

void _calendar(BuildContext context) => showCntCalendar(
  context: context,
  useRootNavigator: false,
  initialDate: DateTime(2025, 6, 13),
  firstDate: DateTime(2025),
  lastDate: DateTime(2025, 6, 20),
  helpText: 'Data da operação',
);

final layerStories = <CatalogStory>[
  CatalogStory(
    'showCntRightDrawer',
    StoryFamily.layers,
    'Detalhe ou formulário sem sair da tela. No celular vira folha.\n'
        'O título e o rodapé ficam fixos, o conteúdo rola.',
    (_) => const [
      ('Computador', StoryStage(size: _desktop, open: _drawer)),
      ('Celular', StoryStage(size: _phone, open: _drawer)),
    ],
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
      ('Computador', StoryStage(size: Size(720, 600), open: _calendar)),
      ('Celular', StoryStage(size: _phone, open: _calendar)),
    ],
  ),
];
