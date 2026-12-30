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
  Widget build(BuildContext context) => AnimatedContainer(
    duration: CntMotion.of(context).slow,
    curve: CntMotion.standard,
    width: widget.showRailOnly ? CntSize.sidebarRail : CntSize.sidebar,
    decoration: BoxDecoration(color: context.cnt.chrome),
    child: LayoutBuilder(
      builder: (context, box) => _contents(
        context,
        rail: box.maxWidth < _labelsFrom,
        // Os rótulos somem antes de a barra terminar de fechar.
        labels: ((box.maxWidth - _labelsFrom) / (CntSize.sidebar - _labelsFrom))
            .clamp(0.0, 1.0),
      ),
    ),
  );

  Widget _contents(
    BuildContext context, {
    required bool rail,
    required double labels,
  }) {
    final c = context.cnt;
    final t = context.cntText;
    final groups = [
      for (final group in AppNavGroup.values)
        AppDestination.byGroup(group, includeAdmin: widget.isAdmin),
    ]..removeWhere((items) => items.isEmpty);
    final toggle = CntIconButton(
      icon: rail ? LucideIcons.panelLeftOpen : LucideIcons.panelLeftClose,
      tooltip: rail ? 'Expandir menu lateral' : 'Recolher menu lateral',
      onPressed: widget.onToggleCollapsed,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: CntSize.header,
          padding: EdgeInsets.symmetric(
            horizontal: rail ? CntSpace.x3 : CntSpace.x4,
          ),
          child: Row(
            mainAxisAlignment: rail
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: _brand(context, rail: rail, labels: labels),
              ),
              if (!widget.isTablet && !rail) toggle,
            ],
          ),
        ),
        if (!widget.isTablet && rail) Center(child: toggle),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: rail ? CntSpace.x4 : CntSpace.x3,
              vertical: CntSpace.x2,
            ),
            child: CntSlidingMark(
              axis: Axis.vertical,
              selected: _keys[widget.activeDestination],
              paint: (canvas, mark, _) =>
                  _paintMark(canvas, mark, c.chromeActiveBar),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final group in groups) ...[
                    if (rail) ...[
                      if (group != groups.first) const _ChromeDivider(),
                    ] else if (group.length > 1 ||
                        group.first.label != group.first.group.label)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          CntSpace.x3,
                          group == groups.first ? CntSpace.x1 : CntSpace.x4,
                          CntSpace.x3,
                          CntSpace.x1_5,
                        ),
                        child: Semantics(
                          header: true,
                          child: Opacity(
                            opacity: labels,
                            child: Text(
                              group.first.group.label,
                              style: t.overline.copyWith(color: c.chromeFaint),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: CntSpace.x4),
                    for (final item in group)
                      _SidebarNavItem(
                        key: _keys[item],
                        destination: item,
                        active: item == widget.activeDestination,
                        rail: rail,
                        labels: labels,
                        alerts: item == AppDestination.explorar
                            ? widget.triggeredAlertsCount
                            : 0,
                        onTap: () => widget.onSelectDestination(item.index),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(CntSpace.x3),
          child: _account(context, rail: rail, labels: labels),
        ),
      ],
    );
  }

  Widget _brand(
    BuildContext context, {
    required bool rail,
    required double labels,
  }) {
    final c = context.cnt;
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
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              spacing: CntSpace.x2,
              children: [
                const _ShellBrand(28),
                if (!rail && MediaQuery.textScalerOf(context).scale(1) <= 1.25)
                  Flexible(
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
  }) {
    final c = context.cnt;
    final t = context.cntText;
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
              mainAxisAlignment: rail
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              spacing: CntSpace.x2,
              children: [
                CntUserAvatar(
                  initials: widget.profileInitials,
                  photoUrl: widget.profilePhotoUrl,
                  size: CntSize.logoMd,
                ),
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
