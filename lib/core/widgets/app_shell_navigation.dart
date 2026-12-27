part of 'app_shell.dart';

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.destination,
    required this.active,
    required this.railOnly,
    required this.badgeCount,
    required this.onTap,
  });

  final AppDestination destination;
  final bool active;
  final bool railOnly;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;

    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final item = Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: active && c.highContrast
              ? Border.all(color: c.chromeAccent)
              : null,
          gradient: active
              ? LinearGradient(
                  colors: [
                    c.chromeButtonBg.withValues(alpha: 0.62),
                    c.chromeButtonBg.withValues(alpha: 0.25),
                  ],
                )
              : null,
        ),
        child: CntPressable(
          focusColor: c.chromeAccent,
          borderRadius: BorderRadius.circular(12),
          haptic: CntHapticLevel.selection,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: EdgeInsets.symmetric(
              horizontal: railOnly ? 8 : 14,
              vertical: 6,
            ),
            child: Row(
              mainAxisAlignment: railOnly
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                _MenuIcon(
                  icon: destination.icon,
                  color: active ? c.chromeText : c.chromeMuted,
                  showDot: railOnly && badgeCount > 0,
                ),
                if (!railOnly) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      destination.label,
                      maxLines: largeText ? null : 1,
                      overflow: largeText
                          ? TextOverflow.clip
                          : TextOverflow.ellipsis,
                      style: context.cntText.body.copyWith(
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? c.chromeText : c.chromeMuted,
                      ),
                    ),
                  ),
                  if (badgeCount > 0)
                    _AlertCount(count: badgeCount, chrome: true),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final labeled = Semantics(
      button: true,
      selected: active,
      label: railOnly
          ? badgeCount > 0
                ? '${destination.label}, ${_alertLabel(badgeCount)}'
                : destination.label
          : null,
      child: item,
    );
    if (railOnly) {
      return Tooltip(
        excludeFromSemantics: true,
        message: badgeCount > 0
            ? '${destination.label} — ${_alertLabel(badgeCount)}'
            : '${destination.label} — ${destination.group.label}',
        child: labeled,
      );
    }
    return labeled;
  }
}

class _MobileBarTab extends StatelessWidget {
  const _MobileBarTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.alertCount = 0,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final int alertCount;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final fg = active ? c.chromeText : c.chromeMuted;

    return Semantics(
      button: true,
      selected: active,
      child: CntTabButton(
        chrome: true,
        selected: active,
        onTap: onTap,
        child: SizedBox(
          height:
              56 *
              (MediaQuery.textScalerOf(context).scale(1) > 1.15
                  ? MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.4)
                  : 1.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _MenuIcon(
                icon: icon,
                color: active ? c.chromeAccent : c.chromeMuted,
                showDot: alertCount > 0,
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Semantics(
                    hint: alertCount > 0
                        ? '${_alertLabel(alertCount)} em Explorar Ativos'
                        : null,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: context.cntText.bottomBarLabel.copyWith(
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: fg,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuIcon extends StatelessWidget {
  const _MenuIcon({
    required this.icon,
    required this.color,
    required this.showDot,
  });

  final IconData icon;
  final Color color;
  final bool showDot;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Icon(icon, size: 20, color: color),
      if (showDot)
        Positioned(
          top: -2,
          right: -4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: CntColors.dark.positive,
              shape: BoxShape.circle,
            ),
            child: const SizedBox.square(dimension: 8),
          ),
        ),
    ],
  );
}
