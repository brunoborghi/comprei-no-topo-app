part of 'app_shell.dart';

String _alertLabel(int count) =>
    count == 1 ? '1 alerta de preço' : '$count alertas de preço';

/// Uma seção na barra lateral. O desenho tem 40 px de altura e o alvo, 44.
class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    super.key,
    required this.destination,
    required this.active,
    required this.rail,
    required this.labels,
    required this.closed,
    required this.alerts,
    required this.onTap,
  });

  final AppDestination destination;
  final bool active;
  final bool rail;

  /// Opacidade do rótulo, enquanto a barra abre ou fecha.
  final double labels;

  /// De 0, aberta, a 1, recolhida: leva o ícone ao meio da barra.
  final double closed;
  final int alerts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final name = alerts > 0
        ? '${destination.label}, ${_alertLabel(alerts)}'
        : destination.label;

    // Recolhida, o ícone fica no meio. No caminho, anda da margem até lá.
    final still = closed == 1;
    const middle = (CntSize.sidebarRail - CntSpace.x4 * 2 - CntSize.iconMd) / 2;

    Widget draw(Set<WidgetState> states, Color? veil, double hover) {
      final ink = active
          ? c.chromeText
          : Color.lerp(c.chromeMuted, c.chromeText, hover)!;
      return CntFocusRing(
        focused: states.contains(WidgetState.focused),
        color: c.focusOnChrome,
        borderRadius: CntRadius.controls,
        inset: true,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: CntSize.controlMd),
          padding: EdgeInsets.fromLTRB(
            still ? 0 : lerpDouble(CntSpace.x3, middle, closed)!,
            CntSpace.x1_5,
            rail ? 0 : CntSpace.x3,
            CntSpace.x1_5,
          ),
          decoration: CntShape.box(
            radius: CntRadius.controls,
            side: active && c.highContrast
                ? BorderSide(color: c.chromeActiveBar)
                : BorderSide.none,
            color: active ? c.chromeActiveBg : null,
          ),
          foregroundDecoration: CntShape.box(
            radius: CntRadius.controls,
            color: veil,
          ),
          child: Row(
            mainAxisAlignment: still
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            spacing: CntSpace.x3,
            children: [
              _MenuIcon(
                icon: destination.icon,
                size: CntSize.iconMd,
                color: active ? c.chromeActiveBar : ink,
                showDot: rail && alerts > 0,
              ),
              if (!rail)
                Expanded(
                  child: Opacity(
                    opacity: labels,
                    child: ExcludeSemantics(
                      child: Text(
                        destination.label,
                        maxLines: largeText ? null : 1,
                        overflow: largeText
                            ? TextOverflow.clip
                            : TextOverflow.ellipsis,
                        style: (active ? t.labelStrong : t.label).copyWith(
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                ),
              if (!rail && alerts > 0) const CntCount.dot(),
            ],
          ),
        ),
      );
    }

    final item = Semantics(
      button: true,
      selected: active,
      label: name,
      child: CntTapTarget(
        onTap: onTap,
        builder: (context, states) => cntHoverVeil(
          context,
          states,
          (veil, hover) => draw(states, veil, hover),
        ),
      ),
    );
    return rail
        ? CntTooltip(message: name, excludeFromSemantics: true, child: item)
        : item;
  }
}

/// Um destino da barra inferior. O traço é desenhado pela barra.
class _MobileBarTab extends StatelessWidget {
  const _MobileBarTab({
    required this.iconKey,
    required this.icon,
    required this.label,
    required this.active,
    required this.height,
    required this.onTap,
    this.alertCount = 0,
  });

  /// Onde a barra apoia o traço.
  final GlobalKey iconKey;
  final IconData icon;
  final String label;
  final bool active;
  final double height;
  final VoidCallback onTap;
  final int alertCount;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final ink = active ? c.chromeText : c.chromeMuted;
    return CntTabButton(
      chrome: true,
      selected: active,
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Lugar do traço, para o conjunto ficar centrado.
            const SizedBox(height: _MobileMark.room),
            _MenuIcon(
              key: iconKey,
              icon: icon,
              size: _MobileMark.icon,
              color: ink,
              showDot: alertCount > 0,
            ),
            const SizedBox(height: CntSpace.x1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: CntSpace.x0_5),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(
                  hint: alertCount > 0
                      ? '${_alertLabel(alertCount)} em Explorar ativos'
                      : null,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: context.cntText.caption.copyWith(
                      height: 1,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Medidas da barra inferior.
abstract final class _MobileMark {
  static const icon = 22.0;

  /// Altura do traço e do vão até o ícone.
  static const room = CntSpace.x1_5;

  static void paint(Canvas canvas, Rect? icon, Color color) {
    if (icon == null) return;
    canvas.drawRRect(
      CntRadius.pills.toRRect(
        Rect.fromLTWH(
          icon.center.dx - CntSpace.x4 / 2,
          icon.top - room,
          CntSpace.x4,
          CntStroke.focus,
        ),
      ),
      Paint()..color = color,
    );
  }
}

class _MenuIcon extends StatelessWidget {
  const _MenuIcon({
    super.key,
    required this.icon,
    required this.size,
    required this.color,
    required this.showDot,
  });

  final IconData icon;
  final double size;
  final Color color;
  final bool showDot;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Icon(icon, size: size, color: color),
      if (showDot)
        const Positioned(
          top: -CntSpace.x0_5,
          right: -CntSpace.x1,
          child: CntCount.dot(),
        ),
    ],
  );
}
