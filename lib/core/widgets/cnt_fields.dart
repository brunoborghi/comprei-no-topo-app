part of 'cnt_primitives.dart';

/// Reveal the label and recovery hint after the validation frame is laid out.
/// This also works on a second attempt with the same field still focused.
void focusInvalidField(FocusNode node) {
  node.requestFocus();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = node.context;
    if (context == null || !context.mounted || !node.hasFocus) return;
    Scrollable.ensureVisible(
      context,
      alignment: .35,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  });
}

/// A persistent label, editable surface and status line. A passive focus
/// listener lets the actual text editor, calendar or menu own keyboard input.
class CntFieldWell extends StatefulWidget {
  const CntFieldWell({
    super.key,
    required this.label,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
    this.hint,
    this.prefixText,
    this.suffixText,
    this.helperText,
    this.errorText,
    this.readOnly = false,
    this.enabled = true,
    this.onBlur,
  });

  final String label;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final String? hint;
  final String? prefixText;
  final String? suffixText;
  final String? helperText;
  final String? errorText;
  final bool readOnly;
  final bool enabled;
  final VoidCallback? onBlur;

  static InputDecoration innerDecoration(
    BuildContext context, {
    String? hintText,
    Widget? suffixIcon,
  }) => InputDecoration(
    hintText: hintText,
    hintStyle: context.cntText.body.copyWith(
      fontSize: 14,
      color: context.cnt.textSecondary,
    ),
    suffixIcon: suffixIcon,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    errorBorder: InputBorder.none,
    focusedErrorBorder: InputBorder.none,
    filled: false,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
  );

  @override
  State<CntFieldWell> createState() => _CntFieldWellState();
}

class _CntFieldWellState extends State<CntFieldWell> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final locked = widget.readOnly || !widget.enabled;
    final error = widget.errorText;
    final focus = _focused && widget.enabled;
    final highlight = error != null ? c.negative : c.focus;
    final color = error != null || focus
        ? highlight
        : _hovered && !locked
        ? c.primary.withValues(alpha: .65)
        : locked && !c.highContrast
        ? c.borderSubtle
        : c.borderStrong;
    final ink = error != null
        ? c.negative
        : focus
        ? c.primary
        : c.textSecondary;
    final unitStyle = t.labelSemiBold.copyWith(color: ink);
    final message = error ?? widget.helperText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: [
              Text(
                widget.label,
                style: t.labelSemiBold.copyWith(
                  color: focus || error != null || locked ? ink : c.textPrimary,
                ),
              ),
              if (locked)
                Icon(LucideIcons.lock, size: 14, color: c.textSecondary)
              else if (widget.hint != null)
                Text(
                  widget.hint!,
                  style: t.micro.copyWith(color: c.textSecondary),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: [
            widget.label,
            if (!locked && widget.hint != null) widget.hint!,
          ].join(', '),
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: (focused) {
              setState(() => _focused = focused);
              if (!focused) widget.onBlur?.call();
            },
            child: MouseRegion(
              onEnter: (_) => setState(() => _hovered = true),
              onExit: (_) => setState(() => _hovered = false),
              child: AnimatedContainer(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 140),
                curve: Curves.easeOutCubic,
                constraints: const BoxConstraints(minHeight: 48),
                padding: widget.padding,
                // The foreground stroke never changes the editor's insets.
                foregroundDecoration: BoxDecoration(
                  borderRadius: CntRadius.fields,
                  border: Border.all(
                    color: color,
                    width: focus
                        ? 2
                        : error != null
                        ? 1.5
                        : 1,
                  ),
                ),
                decoration: BoxDecoration(
                  color: focus && !locked ? c.card : c.fieldWell,
                  borderRadius: CntRadius.fields,
                  boxShadow: [
                    if (focus)
                      BoxShadow(
                        color: highlight.withValues(
                          alpha: c.highContrast ? .22 : .12,
                        ),
                        spreadRadius: 3,
                      ),
                  ],
                ),
                child: Row(
                  children: [
                    if (widget.prefixText != null) ...[
                      Text(widget.prefixText!, style: unitStyle),
                      const SizedBox(width: 9),
                    ],
                    Expanded(child: widget.child),
                    if (widget.suffixText != null) ...[
                      const SizedBox(width: 9),
                      Text(widget.suffixText!, style: unitStyle),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: error != null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (error != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      LucideIcons.circleAlert,
                      size: 14,
                      color: c.negative,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    message,
                    style: t.label.copyWith(
                      height: 1.4,
                      color: error == null ? c.textSecondary : c.negative,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The same menu presentation for nullable product choices and enum fields.
class CntDropdown<T> extends StatelessWidget {
  const CntDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });
  final T? value;
  final Widget? hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        hint: hint,
        isExpanded: true,
        itemHeight: null,
        menuMaxHeight: 360,
        borderRadius: CntRadius.fields,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        focusColor: Colors.transparent,
        dropdownColor: c.card,
        icon: onChanged == null
            ? const SizedBox.shrink()
            : Icon(LucideIcons.chevronDown, size: 17, color: c.textSecondary),
        style: context.cntText.body.copyWith(
          fontFeatures: CntTheme.tabular,
          color: onChanged == null ? c.textSecondary : c.textPrimary,
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}

/// Keep labels and error messages in their own column on wide forms.
class CntFieldPair extends StatelessWidget {
  const CntFieldPair({
    super.key,
    required this.first,
    required this.second,
    this.minFieldWidth = 203,
  });
  final double minFieldWidth;
  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final stack =
          box.maxWidth <
          MediaQuery.textScalerOf(context).scale(minFieldWidth * 2 + 14);
      return Flex(
        direction: stack ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: stack
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.start,
        spacing: 14,
        children: [
          Flexible(flex: stack ? 0 : 1, fit: FlexFit.tight, child: first),
          Flexible(flex: stack ? 0 : 1, fit: FlexFit.tight, child: second),
        ],
      );
    },
  );
}
