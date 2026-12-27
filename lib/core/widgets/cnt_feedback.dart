import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum CntNoticeType {
  info('Informação', LucideIcons.info),
  success('Sucesso', LucideIcons.circleCheck),
  warning('Atenção', LucideIcons.triangleAlert),
  error('Erro', LucideIcons.circleAlert);

  const CntNoticeType(this.label, this.icon);
  final String label;
  final IconData icon;

  Color ink(CntColors c) => switch (this) {
    info => c.info,
    success => c.positive,
    warning => c.warning,
    error => c.negative,
  };
}

/// Keep severity local to the icon and heading so long messages remain legible.
class CntNotice extends StatelessWidget {
  const CntNotice({
    super.key,
    required this.type,
    required this.message,
    this.action,
  });

  final CntNoticeType type;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    final ink = type.ink(c);
    final compact = context.cntDensity.compact;
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            ink.withValues(alpha: c.highContrast ? 0 : .045),
            c.card,
          ),
          borderRadius: CntRadius.panels,
          border: Border.all(
            color: c.highContrast ? ink : ink.withValues(alpha: .25),
          ),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final inline =
                action != null &&
                box.hasBoundedWidth &&
                box.maxWidth >= 500 * scale;
            final narrow = box.maxWidth < 320 * scale;
            final heading = Text(
              type.label,
              style: t.labelSemiBold.copyWith(color: ink, fontSize: 13),
            );
            final description = Text(
              message,
              style: t.body.copyWith(height: 1.4),
            );
            final mark = _StatusMark(type: type, compact: narrow || compact);
            final content = narrow
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 5,
                    children: [
                      Row(
                        spacing: 8,
                        children: [
                          mark,
                          Expanded(child: heading),
                        ],
                      ),
                      description,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      mark,
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 3,
                          children: [heading, description],
                        ),
                      ),
                    ],
                  );
            return Padding(
              padding: EdgeInsets.all(narrow || compact ? 12 : 16),
              child: inline
                  ? Row(
                      spacing: 14,
                      children: [
                        Expanded(child: content),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth * .4,
                          ),
                          child: action!,
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [content, ?action],
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _StatusMark extends StatelessWidget {
  const _StatusMark({required this.type, this.compact = false});
  final CntNoticeType type;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ink = type.ink(context.cnt);
    final icon = Icon(type.icon, color: ink, size: compact ? 18 : 19);
    return compact
        ? icon
        : DecoratedBox(
            decoration: BoxDecoration(
              color: ink.withValues(alpha: .10),
              borderRadius: CntRadius.controls,
            ),
            child: Padding(padding: const EdgeInsets.all(7), child: icon),
          );
  }
}

/// The messenger can live above MaterialApp. Resolve colors inside the snack
/// bar so changing theme while a message is visible also updates its icon.
SnackBar cntSnackBar(
  String message, {
  CntNoticeType type = CntNoticeType.info,
  SnackBarAction? action,
}) => SnackBar(
  behavior: SnackBarBehavior.floating,
  duration: Duration(
    seconds: action != null || type == CntNoticeType.error ? 8 : 5,
  ),
  action: action,
  showCloseIcon: action == null,
  content: Row(
    spacing: 10,
    children: [
      Semantics(
        label: type.label,
        child: _StatusMark(type: type, compact: true),
      ),
      Expanded(child: Text(message)),
    ],
  ),
);
