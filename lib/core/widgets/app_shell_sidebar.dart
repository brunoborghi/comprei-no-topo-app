part of 'app_shell.dart';

/// Barra lateral do computador e do tablet, com 252 px, ou 76 recolhida.
class CntDesktopSidebar extends StatefulWidget {
  const CntDesktopSidebar({
    super.key,
    required this.activeDestination,
    required this.showRailOnly,
    required this.isTablet,
    required this.profileName,
    required this.profileInitials,
    this.profilePhotoUrl,
    required this.isAccountConnected,
    this.isAdmin = false,
    required this.triggeredAlertsCount,
    this.hasNewFindings = false,
    required this.onToggleCollapsed,
    required this.onSelectDestination,
    this.onOpenAccountSheet,
  });

  final AppDestination activeDestination;
  final bool showRailOnly;
  final bool isTablet;
  final String profileName;
  final String profileInitials;
  final String? profilePhotoUrl;
  final bool isAccountConnected;
  final bool isAdmin;
  final int triggeredAlertsCount;
  final bool hasNewFindings;
  final VoidCallback onToggleCollapsed;
  final ValueChanged<int> onSelectDestination;
  final VoidCallback? onOpenAccountSheet;

  @override
  State<CntDesktopSidebar> createState() => _CntDesktopSidebarState();
}

class _CntDesktopSidebarState extends State<CntDesktopSidebar> {
  final _keys = {for (final item in AppDestination.values) item: GlobalKey()};

  /// Abaixo desta largura os rótulos não cabem e a barra mostra só ícones.
  static const _labelsFrom = 200.0;

  static void _paintMark(Canvas canvas, Rect? mark, Color color) {
    if (mark == null) return;
    canvas.drawRRect(
      CntRadius.pills.toRRect(
        Rect.fromLTWH(
          mark.left,
          mark.center.dy - CntSpace.x5 / 2,
          CntStroke.focus,
          CntSpace.x5,
        ),
      ),
      Paint()..color = color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final nav = _navOf(context);
    return AnimatedContainer(
      duration: CntMotion.of(context).slow,
      curve: CntMotion.standard,
      width: widget.showRailOnly ? CntSize.sidebarRail : CntSize.sidebar,
      decoration: BoxDecoration(color: context.cnt.chrome),
      child: LayoutBuilder(
        builder: (context, box) => _contents(
          context,
          nav: nav,
          rail: box.maxWidth < _labelsFrom,
          // Os rótulos somem antes de a barra terminar de fechar.
          labels:
              ((box.maxWidth - _labelsFrom) / (CntSize.sidebar - _labelsFrom))
                  .clamp(0.0, 1.0),
          closed:
              ((CntSize.sidebar - box.maxWidth) /
                      (CntSize.sidebar - CntSize.sidebarRail))
                  .clamp(0.0, 1.0),
        ),
      ),
    );
  }

  /// [closed] vai de 0, aberta, a 1, recolhida, com a largura. O que muda de
  /// lugar entre os dois arranjos anda com ele, e nada pula aos [_labelsFrom].
  Widget _contents(
    BuildContext context, {
    required NavArrangement nav,
    required bool rail,
    required double labels,
    required double closed,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final groups = [
      for (final group in AppNavGroup.values)
        nav.group(group, isAdmin: widget.isAdmin, settings: context.settings),
    ]..removeWhere((items) => items.isEmpty);
    final toggle = CntIconButton(
      icon: rail ? LucideIcons.panelLeftOpen : LucideIcons.panelLeftClose,
      tooltip: rail ? 'Expandir menu lateral' : 'Recolher menu lateral',
      onPressed: widget.onToggleCollapsed,
    );

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: CntSize.header,
          padding: const EdgeInsets.symmetric(horizontal: CntSpace.x4),
          child: Row(
            children: [
              Flexible(
                child: _brand(
                  context,
                  rail: rail,
                  labels: labels,
                  closed: closed,
                ),
              ),
              // O lugar do botão, até onde a marca precisa dele.
              if (!widget.isTablet && !rail)
                const SizedBox(width: CntSize.touch),
            ],
          ),
        ),
        // Recolhida, o botão fica embaixo da marca.
        if (!widget.isTablet) SizedBox(height: CntSize.touch * closed),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: lerpDouble(CntSpace.x3, CntSpace.x4, closed)!,
              vertical: CntSpace.x2,
            ),
            child: CntSlidingMark(
              axis: Axis.vertical,
              // A tela em uso pode ter saído do menu.
              selected: groups.any((g) => g.contains(widget.activeDestination))
                  ? _keys[widget.activeDestination]
                  : null,
              paint: (canvas, mark, _) =>
                  _paintMark(canvas, mark, c.chromeActiveBar),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final group in groups) ...[
                    // O nome do grupo dá a altura dele ao divisor aos poucos.
                    if (closed < 1)
                      Align(
                        alignment: Alignment.topLeft,
                        heightFactor: 1 - closed,
                        child:
                            group.length > 1 ||
                                group.first.label != group.first.group.label
                            ? _groupName(
                                group.first.group.label,
                                first: group == groups.first,
                                opacity: labels,
                                style: t.overline.copyWith(
                                  color: c.chromeFaint,
                                ),
                              )
                            : const SizedBox(height: CntSpace.x4),
                      ),
                    if (closed > 0 && group != groups.first)
                      Align(
                        heightFactor: closed,
                        child: Opacity(
                          opacity: closed,
                          child: const _ChromeDivider(),
                        ),
                      ),
                    for (final item in group)
                      _SidebarNavItem(
                        key: _keys[item],
                        icon: item.icon,
                        label: item.label,
                        active: item == widget.activeDestination,
                        rail: rail,
                        labels: labels,
                        closed: closed,
                        mark: _MenuMark.of(
                          item,
                          alerts: widget.triggeredAlertsCount,
                          findings: widget.hasNewFindings,
                        ),
                        onTap: () => widget.onSelectDestination(item.index),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (_arrangeMenuIn(context) case final arrange?)
          Padding(
            padding: EdgeInsets.fromLTRB(
              lerpDouble(CntSpace.x3, CntSpace.x4, closed)!,
              CntSpace.x1,
              lerpDouble(CntSpace.x3, CntSpace.x4, closed)!,
              0,
            ),
            child: _SidebarNavItem(
              icon: LucideIcons.arrowUpDown,
              label: _arrangeMenuLabel,
              rail: rail,
              labels: labels,
              closed: closed,
              onTap: arrange,
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(CntSpace.x3),
          child: _account(context, rail: rail, labels: labels, closed: closed),
        ),
      ],
    );
    if (widget.isTablet) return column;
    // Um botão só nos dois arranjos: segue a borda direita e desce com a barra.
    return Stack(
      children: [
        Positioned.fill(child: column),
        Positioned(
          top: lerpDouble(
            (CntSize.header - CntSize.touch) / 2,
            CntSize.header,
            closed,
          ),
          right: CntSpace.x4,
          child: toggle,
        ),
      ],
    );
  }

  /// O nome do grupo na largura da barra aberta: fechar não o quebra em linhas.
  Widget _groupName(
    String name, {
    required bool first,
    required double opacity,
    required TextStyle style,
  }) {
    const width = CntSize.sidebar - CntSpace.x3 * 2;
    return OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: width,
      maxWidth: width,
      fit: OverflowBoxFit.deferToChild,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          CntSpace.x3,
          first ? CntSpace.x1 : CntSpace.x4,
          CntSpace.x3,
          CntSpace.x1_5,
        ),
        child: Semantics(
          header: true,
          child: Opacity(
            opacity: opacity,
            child: Text(name, style: style),
          ),
        ),
      ),
    );
  }

  Widget _brand(
    BuildContext context, {
    required bool rail,
    required double labels,
    required double closed,
  }) {
    final c = context.cnt;
    const mark = 28.0;
    final named = MediaQuery.textScalerOf(context).scale(1) <= 1.25;
    // Sem o nome, a marca fica no meio do alvo.
    final lead = (CntSize.touch - mark) / 2 * (named ? closed : 1);
    return Semantics(
      button: true,
      label: 'Comprei no Topo, ir à Visão geral',
      child: CntPressable(
        haptic: CntHapticLevel.light,
        focusColor: c.focusOnChrome,
        borderRadius: CntRadius.controls,
        bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x2),
        onTap: () =>
            widget.onSelectDestination(AppDestination.visaoGeral.index),
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: CntSize.touch,
              minHeight: CntSize.touch,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(width: lead),
                const _ShellBrand(mark),
                if (!rail && named)
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(left: CntSpace.x2),
                      child: Opacity(
                        opacity: labels,
                        child: Text(
                          'Comprei no Topo',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.cntText.sectionTitle.copyWith(
                            color: c.chromeText,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _account(
    BuildContext context, {
    required bool rail,
    required double labels,
    required double closed,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    // O que falta para o retrato ficar no meio da barra recolhida.
    const inset =
        (CntSize.sidebarRail - CntSize.logoMd) / 2 -
        CntSpace.x3 -
        CntSpace.x2 -
        CntStroke.hairline;
    return CntTooltip(
      message: 'Conta e preferências',
      child: Semantics(
        button: true,
        child: CntPressable(
          haptic: CntHapticLevel.light,
          focusColor: c.focusOnChrome,
          borderRadius: CntRadius.panels,
          onTap: widget.onOpenAccountSheet,
          child: Container(
            constraints: const BoxConstraints(minHeight: CntSize.controlLg),
            padding: const EdgeInsets.all(CntSpace.x2),
            decoration: CntShape.box(
              side: BorderSide(color: c.chromeBorder),
              radius: CntRadius.panels,
            ),
            child: Row(
              children: [
                SizedBox(width: inset * closed),
                CntUserAvatar(
                  initials: widget.profileInitials,
                  photoUrl: widget.profilePhotoUrl,
                  size: CntSize.logoMd,
                ),
                if (!rail) const SizedBox(width: CntSpace.x2),
                if (!rail)
                  Expanded(
                    child: Opacity(
                      opacity: labels,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.profileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelStrong.copyWith(color: c.chromeText),
                          ),
                          Text(
                            widget.isAccountConnected
                                ? 'Conta conectada'
                                : 'Entrar com Google',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.caption.copyWith(color: c.chromeMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One loader for the whole visible page, even with multiple pending cards.
class _ShellBrand extends StatelessWidget {
  const _ShellBrand(this.size);
  final double size;

  @override
  Widget build(BuildContext context) => CntBrandMark(
    size: size,
    loop:
        CntLoadingHost.isLoadingOf(context) &&
        (ModalRoute.isCurrentOf(context) ?? true),
  );
}

/// `CntDivider` com a cor da moldura, que o componente não recebe.
class _ChromeDivider extends StatelessWidget {
  const _ChromeDivider();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context), c = context.cnt;
    return Theme(
      data: theme.copyWith(
        extensions: [
          for (final part in theme.extensions.values)
            if (part is! CntColors) part,
          c.copyWith(borderFaint: c.chromeBorder, borderStrong: c.chromeBorder),
        ],
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(
          vertical: (CntSpace.x5 - CntStroke.hairline) / 2,
        ),
        child: CntDivider(),
      ),
    );
  }
}
