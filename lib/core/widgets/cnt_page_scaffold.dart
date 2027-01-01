import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_host.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_arrange_scope.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_divider.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_offline_notice.dart';
import 'package:material_ui/material_ui.dart';

enum CntPageStatus { ready, loading, empty, error, masked }

/// Margens e ritmo de uma tela, com uma só rolagem. O conteúdo vai de margem a
/// margem, em qualquer largura. As telas passam as seções e não escrevem espaço
/// entre elas.
class CntPageScaffold extends StatefulWidget {
  const CntPageScaffold({
    super.key,
    this.notice,
    this.lead = const [],
    this.body = const [],
    this.slivers = const [],
    this.aside = const [],
    this.after = const [],
    this.arrange,
    this.blocks = const {},
    this.tail,
    this.tabs,
    this.controls,
    this.footer,
    this.status = CntPageStatus.ready,
    this.loading,
    this.empty,
    this.error,
    this.masked,
    this.controller,
  });

  /// Um `CntOfflineNotice`, acima de tudo que não é aba. Vazio, não ocupa
  /// espaço, e ao entrar ou sair não move o que está à vista.
  final Widget? notice;

  /// Aviso, valor principal e indicadores, sem card e na largura toda.
  final List<Widget> lead;
  final List<Widget> body;

  /// Listas longas depois das seções, já em sliver, com a mesma margem.
  final List<Widget> slivers;

  /// Coluna lateral a partir de 1200 px. Antes disso, vem depois de [body].
  final List<Widget> aside;

  /// Seções na largura toda, depois do par [body] e [aside]. Um bloco largo aqui
  /// não deixa faixa vazia abaixo da coluna lateral.
  final List<Widget> after;

  /// A tela se organiza: [blocks] e [tail] no lugar de [body], [aside], [after]
  /// e [slivers]. [lead] fica fixo no topo.
  final CntArrangeSurface? arrange;

  /// Os blocos que a tela tem agora, por id de [arrange].
  final Map<String, Widget> blocks;

  /// A lista ou tabela que ocupa o resto da tela, já em sliver. Sempre por
  /// último e na largura toda.
  final Widget? tail;

  /// Abas da página, presas ao topo.
  final Widget? tabs;

  /// Período ou ano: à direita das abas, ou abaixo delas no celular.
  final Widget? controls;

  /// Preso ao pé da tela, fora da rolagem: o que se confere e confirma durante
  /// uma edição. Some quando o estado troca as seções. Alto demais, rola dentro
  /// do próprio espaço.
  final Widget? footer;

  /// O estado troca tudo abaixo das abas e ocupa ao menos a altura à vista. Sem
  /// o widget do estado, valem as seções.
  final CntPageStatus status;
  final Widget? loading, empty, error, masked;
  final ScrollController? controller;

  static const asideMin = 320.0, asideMax = 392.0;

  /// Largura da coluna lateral numa área de [width].
  static double asideFor(double width) =>
      (width * .29).clamp(asideMin, asideMax);

  /// Parte da altura que o rodapé pode tomar do conteúdo.
  static const _footerShare = .4;

  static double marginFor(double width) => width < 680
      ? CntSpace.x4
      : width < 1440
      ? CntSpace.x6
      : CntSpace.x8;

  @override
  State<CntPageScaffold> createState() => _CntPageScaffoldState();
}

class _CntPageScaffoldState extends State<CntPageScaffold> {
  final _under = ValueNotifier(false);

  @override
  void dispose() {
    _under.dispose();
    super.dispose();
  }

  bool _track(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      _under.value = metrics.pixels > 0;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.arrange == null
          ? widget.blocks.isEmpty && widget.tail == null
          : widget.body.isEmpty &&
                widget.aside.isEmpty &&
                widget.after.isEmpty &&
                widget.slivers.isEmpty,
      'Uma tela organizável tem blocos e cauda, e as outras, seções',
    );
    final window = MediaQuery.sizeOf(context).width;
    final margin = CntPageScaffold.marginFor(window);
    final gap = context.cntDensity.sectionGap;
    final state = switch (widget.status) {
      CntPageStatus.ready => null,
      CntPageStatus.loading => widget.loading,
      CntPageStatus.empty => widget.empty,
      CntPageStatus.error => widget.error,
      CntPageStatus.masked => widget.masked,
    };
    final page = LayoutBuilder(
      builder: (context, box) {
        final side = EdgeInsets.symmetric(horizontal: margin);
        final page = side.copyWith(top: gap, bottom: gap);
        final scroll = NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _track(n.metrics, n.depth),
          child: NotificationListener<ScrollUpdateNotification>(
            onNotification: (n) => _track(n.metrics, n.depth),
            child: CustomScrollView(
              controller: widget.controller,
              slivers: [
                if (widget.tabs != null || widget.controls != null)
                  PinnedHeaderSliver(child: _header(context, side, window)),
                if (widget.notice case final notice?)
                  CntNoticeSliver(
                    padding: side.copyWith(top: gap),
                    child: notice,
                  ),
                if (state != null)
                  SliverLayoutBuilder(
                    builder: (_, sliver) => SliverPadding(
                      padding: page,
                      sliver: SliverToBoxAdapter(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: math.max(
                              0,
                              sliver.viewportMainAxisExtent -
                                  sliver.precedingScrollExtent -
                                  page.vertical,
                            ),
                          ),
                          child: state,
                        ),
                      ),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: page,
                    sliver: _sections(
                      gap,
                      box.maxWidth - side.horizontal,
                      wide:
                          window >= CntBreakpoint.desktop.min &&
                          // Com texto grande a coluna lateral não cabe em 392.
                          MediaQuery.textScalerOf(context).scale(1) <= 1.3,
                    ),
                  ),
                  for (final sliver in [
                    ...widget.slivers,
                    if (widget.tail case final tail?) _InertTail(child: tail),
                  ])
                    SliverPadding(
                      padding: side.copyWith(bottom: gap),
                      sliver: sliver,
                    ),
                ],
              ],
            ),
          ),
        );
        // A mesma árvore com e sem rodapé: a rolagem não se perde.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: scroll),
            if (widget.footer case final footer? when state == null)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: box.maxHeight * CntPageScaffold._footerShare,
                ),
                child: _footer(context, side, footer),
              ),
          ],
        );
      },
    );
    final arrange = widget.arrange;
    return arrange == null
        ? page
        : CntArrangeHost(surface: arrange, child: page);
  }

  Widget _footer(BuildContext context, EdgeInsets side, Widget footer) =>
      ColoredBox(
        color: context.cnt.canvas,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CntDivider(),
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                padding: side.copyWith(top: CntSpace.x3, bottom: CntSpace.x3),
                child: footer,
              ),
            ),
          ],
        ),
      );

  Widget _header(BuildContext context, EdgeInsets side, double window) {
    final CntPageScaffold(:tabs, :controls) = widget;
    final beside = window >= CntBreakpoint.tablet.min && tabs != null;
    return ColoredBox(
      color: context.cnt.canvas,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: side,
            child: beside
                ? Row(
                    spacing: CntSpace.x4,
                    children: [
                      Expanded(child: tabs),
                      ?controls,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: CntSpace.x2,
                    children: [?tabs, ?controls],
                  ),
          ),
          // O espaço do divisor é fixo: ele só aparece.
          ValueListenableBuilder(
            valueListenable: _under,
            builder: (_, under, child) =>
                Opacity(opacity: under ? 1 : 0, child: child),
            child: const CntDivider(),
          ),
        ],
      ),
    );
  }

  Widget _sections(double gap, double width, {required bool wide}) {
    final CntPageScaffold(:lead, :body, :aside, :after, :arrange) = widget;
    if (arrange == null && aside.isEmpty) {
      final sections = [...lead, ...body, ...after];
      return SliverList.separated(
        itemCount: sections.length,
        itemBuilder: (_, i) => sections[i],
        separatorBuilder: (_, _) => SizedBox(height: gap),
      );
    }
    // Esta árvore não é preguiçosa e não ganha as camadas da lista. Sem uma
    // por seção, rolar pintaria a página inteira de novo.
    List<Widget> layers(
      List<Widget> sections, {
      Widget Function(Widget section)? wrap,
    }) {
      final seen = <(Type, Key?), int>{};
      return [
        for (final section in sections)
          if (section is RepaintBoundary)
            wrap?.call(section) ?? section
          else
            RepaintBoundary(
              // A seção continua a mesma quando outra entra ou sai.
              key: ValueKey((
                section.runtimeType,
                section.key,
                seen.update(
                  (section.runtimeType, section.key),
                  (n) => n + 1,
                  ifAbsent: () => 0,
                ),
              )),
              child: wrap?.call(section) ?? section,
            ),
      ];
    }

    Widget column(List<Widget> children) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: children,
    );
    if (arrange != null) {
      return SliverToBoxAdapter(
        child: column([
          ...layers(
            lead,
            wrap: (section) => section is CntArrangeLive
                ? section
                : CntArrangeInert(child: section),
          ),
          CntArrangeBlocks(surface: arrange, blocks: widget.blocks),
        ]),
      );
    }
    final sideWidth = CntPageScaffold.asideFor(width);
    return SliverToBoxAdapter(
      child: column([
        ...layers(lead),
        // A mesma árvore nas duas larguras, para as seções não perderem o
        // estado ao redimensionar a janela.
        Flex(
          direction: wide ? Axis.horizontal : Axis.vertical,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: wide
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            Flexible(
              flex: wide ? 1 : 0,
              fit: wide ? FlexFit.tight : FlexFit.loose,
              child: column(layers(body)),
            ),
            SizedBox(
              width: wide ? sideWidth : null,
              child: column(layers(aside)),
            ),
          ],
        ),
        ...layers(after),
      ]),
    );
  }
}

/// A cauda não recebe toque nem foco no modo Organizar.
class _InertTail extends StatelessWidget {
  const _InertTail({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inert = context.arranging;
    return ExcludeFocus(
      excluding: inert,
      child: SliverIgnorePointer(ignoring: inert, sliver: child),
    );
  }
}

/// Leitura longa, de vários parágrafos, na largura confortável: análise da IA,
/// carta, tese e resumo de notícia. Aviso, ajuda, nota e frase de abertura usam
/// a largura toda da área.
class CntReadingWidth extends StatelessWidget {
  const CntReadingWidth({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: CntSize.readingMax),
      child: child,
    ),
  );
}
