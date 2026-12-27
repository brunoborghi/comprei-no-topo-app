part of 'app_shell.dart';

String _alertLabel(int count) =>
    count == 1 ? '1 alerta de preço' : '$count alertas de preço';

class _AlertCount extends StatelessWidget {
  const _AlertCount({required this.count, this.chrome = false});

  final int count;
  final bool chrome;

  @override
  Widget build(BuildContext context) {
    final colors = context.cnt;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: colors.positiveSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        semanticsLabel: _alertLabel(count),
        style: context.cntText.micro.copyWith(
          // O verde não alcança 4,5:1 sobre o fundo suave na moldura clara.
          color: chrome ? colors.chromeText : colors.positive,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .85),
              child: Text(
                label,
                style: context.cntText.labelSemiBold.copyWith(
                  color: context.cnt.textSecondary,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Divider(color: context.cnt.borderSubtle)),
          ],
        ),
      ),
    ),
  );
}

class _DestinationRow extends StatelessWidget {
  const _DestinationRow({
    required this.destination,
    required this.active,
    required this.alertCount,
    required this.onTap,
  });

  final AppDestination destination;
  final bool active;
  final int alertCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Material(
      color: active ? c.primarySoft : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: active && c.highContrast
            ? BorderSide(color: c.primary)
            : BorderSide.none,
      ),
      child: CntPressable(
        selected: active,
        borderRadius: BorderRadius.circular(12),
        haptic: CntHapticLevel.selection,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Icon(
                destination.icon,
                size: 20,
                color: active ? c.primary : c.textSecondary,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.label,
                      style: t.bodySemiBold.copyWith(
                        color: active ? c.primary : c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      destination.subtitle,
                      style: t.label.copyWith(height: 1.25),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (destination == AppDestination.explorar && alertCount > 0)
                _AlertCount(count: alertCount),
              Icon(
                active ? LucideIcons.check : LucideIcons.chevronRight,
                size: 16,
                color: active ? c.primary : c.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final callback = onTap;
    final activate = callback == null
        ? null
        : () {
            CntHaptics.light();
            callback();
          };

    final title = Text(label, textAlign: TextAlign.center);
    return isPrimary
        ? FilledButton.icon(onPressed: activate, icon: Icon(icon), label: title)
        : TextButton.icon(
            onPressed: activate,
            style: const ButtonStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 6),
              ),
            ),
            icon: Icon(icon),
            label: title,
          );
  }
}

class _HeaderControlButton extends StatefulWidget {
  const _HeaderControlButton({
    required this.child,
    this.onTap,
    this.tooltip,
    this.active = false,
    this.filled = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool active;
  final bool filled;

  @override
  State<_HeaderControlButton> createState() => _HeaderControlButtonState();
}

class _HeaderControlButtonState extends State<_HeaderControlButton> {
  final _focus = FocusNode(debugLabel: 'Header action');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final tooltip = widget.tooltip;
    final onTap = widget.onTap;
    final c = context.cnt;

    final button = Material(
      color: active
          ? c.primarySoft
          : widget.filled
          ? c.elevated
          : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: CntPressable(
        focusColor: c.focus,
        borderRadius: BorderRadius.circular(12),
        haptic: CntHapticLevel.light,
        focusNode: _focus,
        onTap: onTap == null
            ? null
            : () {
                // A pointer does not always focus InkWell before a modal takes focus.
                _focus.requestFocus();
                Future.microtask(() {
                  if (mounted) onTap();
                });
              },
        child: Container(
          height: 44,
          constraints: const BoxConstraints(minWidth: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          child: widget.child,
        ),
      ),
    );

    final labeled = Semantics(
      button: true,
      enabled: onTap != null,
      label: tooltip,
      selected: active,
      child: button,
    );
    if (tooltip != null) {
      return Tooltip(
        excludeFromSemantics: true,
        message: tooltip,
        child: labeled,
      );
    }
    return labeled;
  }
}

class _FlatSquareButton extends StatelessWidget {
  const _FlatSquareButton({
    required this.size,
    required this.radius,
    required this.child,
    this.onTap,
    this.tooltip,
    this.focusColor,
  });

  final double size;
  final double radius;
  final Widget child;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color? focusColor;

  @override
  Widget build(BuildContext context) {
    final btn = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      child: CntPressable(
        focusColor: focusColor ?? context.cnt.focusOnChrome,
        borderRadius: BorderRadius.circular(radius),
        haptic: CntHapticLevel.light,
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Center(child: child),
        ),
      ),
    );

    final labeled = Semantics(
      button: true,
      enabled: onTap != null,
      label: tooltip,
      child: btn,
    );
    if (tooltip != null) {
      return Tooltip(
        excludeFromSemantics: true,
        message: tooltip!,
        child: labeled,
      );
    }
    return labeled;
  }
}
