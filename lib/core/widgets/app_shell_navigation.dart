part of 'app_shell.dart';

String _alertLabel(int count) =>
    count == 1 ? '1 alerta de preço' : '$count alertas de preço';

/// O ponto de um item do menu: por que ele está aceso e em que tom.
typedef _Mark = ({String label, CntCountTone tone});

abstract final class _MenuMark {
  /// Novidade não é erro: o tom é o da marca.
  static const findings = (label: _findings, tone: CntCountTone.brand);
  static const _findings = 'há achados novos';

  /// Nulo sem alerta.
  static _Mark? alerts(int count) =>
      count <= 0 ? null : (label: _alertLabel(count), tone: CntCountTone.alert);

  /// O ponto do próprio destino.
  static _Mark? of(
    AppDestination item, {
    required int alerts,
    required bool findings,
  }) => switch (item) {
    AppDestination.explorar => _MenuMark.alerts(alerts),
    AppDestination.bussola when findings => _MenuMark.findings,
    _ => null,
  };

  /// A aba "Mais" tem um ponto só. O nome diz tudo que há dentro, e o alerta de
  /// preço decide o tom.
  static _Mark? more({required int alerts, required bool findings}) =>
      alerts <= 0 && !findings
      ? null
      : (
          label: [
            if (alerts > 0)
              '${_alertLabel(alerts)} em ${AppDestination.explorar.label}',
            if (findings) '$_findings na ${AppDestination.bussola.label}',
          ].join(', '),
          tone: alerts > 0 ? CntCountTone.alert : CntCountTone.brand,
        );
}

/// Uma seção na barra lateral. O desenho tem 40 px de altura e o alvo, 44.
class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    super.key,
    required this.icon,
    required this.label,
    this.active,
    required this.rail,
    required this.labels,
    required this.closed,
    this.mark,
    required this.onTap,
  });

  final IconData icon;
  final String label;

  /// Nulo no que não é um destino.
  final bool? active;
  final bool rail;

  /// Opacidade do rótulo, enquanto a barra abre ou fecha.
  final double labels;

  /// De 0, aberta, a 1, recolhida: leva o ícone ao meio da barra.
  final double closed;
  final _Mark? mark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final mark = this.mark;
    final active = this.active ?? false;
    final name = mark == null ? label : '$label, ${mark.label}';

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
                icon: icon,
                size: CntSize.iconMd,
                color: active ? c.chromeActiveBar : ink,
                dot: rail ? mark?.tone : null,
              ),
              if (!rail)
                Expanded(
                  child: Opacity(
                    opacity: labels,
                    child: ExcludeSemantics(
                      child: Text(
                        label,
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
              if (!rail && mark != null) CntCount.dot(tone: mark.tone),
            ],
          ),
        ),
      );
    }

    final item = Semantics(
      button: true,
      selected: this.active,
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
    this.mark,
  });

  /// Onde a barra apoia o traço.
  final GlobalKey iconKey;
  final IconData icon;
  final String label;
  final bool active;
  final double height;
  final VoidCallback onTap;
  final _Mark? mark;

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
              dot: mark?.tone,
            ),
            const SizedBox(height: CntSpace.x1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: CntSpace.x0_5),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(
                  hint: mark?.label,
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
    this.dot,
  });

  final IconData icon;
  final double size;
  final Color color;

  /// O tom do ponto. Nulo, não há um.
  final CntCountTone? dot;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Icon(icon, size: size, color: color),
      if (dot case final tone?)
        Positioned(
          top: -CntSpace.x0_5,
          right: -CntSpace.x1,
          child: CntCount.dot(tone: tone),
        ),
    ],
  );
}
