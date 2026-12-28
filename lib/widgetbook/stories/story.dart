import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:material_ui/material_ui.dart';

/// As oito famílias de `componentes.md` e os gráficos.
enum StoryFamily {
  actions('Ações', 'acoes'),
  input('Entrada', 'entrada'),
  navigation('Navegação', 'navegacao'),
  data('Dados', 'dados'),
  surface('Superfície', 'superficie'),
  feedback('Retorno', 'retorno'),
  layers('Camadas', 'camadas'),
  brand('Marca', 'marca'),
  charts('Gráficos', 'graficos');

  const StoryFamily(this.label, this.folder);
  final String label, folder;
}

/// Um estado do componente, com o nome acima.
typedef StoryCell = (String label, Widget child);

/// Página de um componente: a prancha com variantes e estados. A mesma prancha
/// vira a imagem de referência em `test/golden`, no escuro e no claro.
///
/// `tool/design/catalog_check.cjs` lê o primeiro argumento, a família e
/// `covers` do código: escreva-os como literais.
class CatalogStory {
  const CatalogStory(
    this.component,
    this.family,
    this.rules,
    this.cells, {
    this.covers = const [],
  });

  final String component;
  final StoryFamily family;

  /// Regra de uso, em duas linhas.
  final String rules;
  final List<StoryCell> Function(BuildContext context) cells;

  /// Partes que só existem junto deste componente e aparecem na mesma prancha.
  final List<String> covers;

  /// Pasta e começo do nome da imagem, que termina com o tema. O nome repete o
  /// componente porque as diferenças de um teste vão todas para uma pasta só.
  String get image {
    final name = component
        .replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}')
        .replaceFirst(RegExp('^_'), '');
    return '${family.folder}/$name/$name';
  }
}

class StoryBoard extends StatelessWidget {
  const StoryBoard(this.story, {super.key});

  final CatalogStory story;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    return ColoredBox(
      color: c.canvas,
      child: Padding(
        padding: const EdgeInsets.all(CntSpace.x4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(story.component, style: t.pageTitle),
            const SizedBox(height: CntSpace.x1),
            Text(story.rules, style: t.label),
            for (final (label, child) in story.cells(context)) ...[
              const SizedBox(height: CntSpace.x6),
              Text(label, style: t.caption),
              const SizedBox(height: CntSpace.x2),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// A prancha dentro do catálogo, com rolagem.
class StoryPage extends StatelessWidget {
  const StoryPage(this.story, {super.key});

  final CatalogStory story;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.cnt.canvas,
    body: SingleChildScrollView(child: StoryBoard(story)),
  );
}

/// Guarda o valor de um exemplo, para o controle responder no catálogo.
class StoryValue<T> extends StatefulWidget {
  const StoryValue(this.initial, this.builder, {super.key});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<StoryValue<T>> createState() => _StoryValueState<T>();
}

class _StoryValueState<T> extends State<StoryValue<T>> {
  late T value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (next) => setState(() => value = next));
}

/// Janela em miniatura para o que ocupa a tela: moldura, telas inteiras e
/// camadas. Tem navegador próprio e tamanho de tela próprio, e encolhe para
/// caber na prancha. [open] roda depois do primeiro quadro.
class StoryStage extends StatefulWidget {
  const StoryStage({super.key, required this.size, this.child, this.open});

  final Size size;
  final Widget? child;
  final void Function(BuildContext context)? open;

  @override
  State<StoryStage> createState() => _StoryStageState();
}

class _StoryStageState extends State<StoryStage> {
  final _home = GlobalKey();

  @override
  void initState() {
    super.initState();
    final open = widget.open;
    if (open == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_home.currentContext case final context?) open(context);
    });
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        width: widget.size.width,
        height: widget.size.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: context.cnt.canvas,
          borderRadius: CntRadius.cards,
        ),
        foregroundDecoration: BoxDecoration(
          border: Border.all(color: context.cnt.borderStrong),
          borderRadius: CntRadius.cards,
        ),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(size: widget.size),
          child: HeroControllerScope.none(
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => Material(
                  color: Colors.transparent,
                  child: SizedBox.expand(key: _home, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Um trecho na largura de um celular.
class StoryPhone extends StatelessWidget {
  const StoryPhone(this.child, {super.key});

  static const width = 390.0;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: width - CntSpace.x8),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            size: Size(screen.width < width ? screen.width : width, 844),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Tamanho natural, à esquerda, para o que a prancha esticaria.
Widget storyNatural(Widget child) =>
    Align(alignment: Alignment.centerLeft, child: child);

/// Exemplos um abaixo do outro, no tamanho natural.
Widget storyColumn(List<Widget> children) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: CntSpace.x3,
  children: children,
);

/// Exemplos lado a lado, com quebra de linha.
Widget storyRow(List<Widget> children) => Wrap(
  spacing: CntSpace.x4,
  runSpacing: CntSpace.x3,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);

void storyNoop([Object? _, Object? _]) {}
