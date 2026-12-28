import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';

enum CntBadgeVariant {
  /// Texto na cor sobre fundo suave.
  soft,

  /// Só a borda na cor.
  outline,

  /// Um ponto na cor e texto neutro.
  dot,
}

/// Estado de um dado, com o nome, o tom e o desenho de cada um.
enum CntStatus {
  confirmed('Confirmado', CntTone.positive, CntBadgeVariant.dot),
  received('Recebido', CntTone.positive, CntBadgeVariant.dot),
  upToDate('Em dia', CntTone.positive, CntBadgeVariant.dot),
  checked('Conferido', CntTone.positive, CntBadgeVariant.dot),
  saved('Salvo', CntTone.positive, CntBadgeVariant.dot),
  expected('Previsto', CntTone.info, CntBadgeVariant.outline),
  estimated('Estimado', CntTone.info, CntBadgeVariant.outline),
  announced('Anunciado', CntTone.info, CntBadgeVariant.outline),
  pending('Pendente', CntTone.warning, CntBadgeVariant.soft),
  toCheck('A conferir', CntTone.warning, CntBadgeVariant.soft),
  partial('Parcial', CntTone.warning, CntBadgeVariant.soft),
  outdated('Desatualizado', CntTone.warning, CntBadgeVariant.soft),
  overdue('Vencida', CntTone.negative, CntBadgeVariant.soft),
  failed('Falhou', CntTone.negative, CntBadgeVariant.soft),
  divergent('Divergente', CntTone.negative, CntBadgeVariant.soft),
  marketClosed('Mercado fechado', CntTone.neutral, CntBadgeVariant.dot),
  noData('Sem dado', CntTone.neutral, CntBadgeVariant.dot),
  outside('Fora da carteira', CntTone.neutral, CntBadgeVariant.dot),
  fresh('Novo', CntTone.brand, CntBadgeVariant.soft),
  highlight('Destaque', CntTone.brand, CntBadgeVariant.soft);

  const CntStatus(this.label, this.tone, this.variant);

  final String label;
  final CntTone tone;
  final CntBadgeVariant variant;
}

/// Selo curto, de até três palavras. O texto diz tudo e a cor só reforça.
class CntBadge extends StatelessWidget {
  const CntBadge(
    this.label, {
    super.key,
    this.tone = CntTone.neutral,
    this.variant = CntBadgeVariant.soft,
    this.icon,
  });

  /// [label] troca só a palavra, como "Recebida" no lugar de "Recebido".
  CntBadge.status(CntStatus status, {super.key, String? label})
    : label = label ?? status.label,
      tone = status.tone,
      variant = status.variant,
      icon = null;

  final String label;
  final CntTone tone;
  final CntBadgeVariant variant;

  /// Sem efeito em [CntBadgeVariant.dot].
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final dot = variant == CntBadgeVariant.dot;
    final ink = switch (variant) {
      CntBadgeVariant.soft => tone.onSoft(c),
      CntBadgeVariant.outline => tone.ink(c),
      CntBadgeVariant.dot => c.textSecondary,
    };
    return Container(
      constraints: const BoxConstraints(minHeight: CntSpace.x5),
      padding: dot
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: CntSpace.x1_5),
      decoration: dot
          ? null
          : BoxDecoration(
              color: variant == CntBadgeVariant.soft ? tone.soft(c) : null,
              borderRadius: CntRadius.tags,
              border: c.highContrast
                  ? Border.all(color: tone.ink(c))
                  : variant == CntBadgeVariant.outline
                  ? Border.all(color: c.toneBorder(tone.ink(c)))
                  : null,
            ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: CntSize.dot,
              height: CntSize.dot,
              decoration: BoxDecoration(
                color: tone.ink(c),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: CntSpace.x1_5),
          ] else if (icon != null) ...[
            Icon(icon, size: CntSpace.x3, color: ink),
            const SizedBox(width: CntSpace.x1),
          ],
          Flexible(
            child: Text(
              label,
              style: context.cntText.caption.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum CntCountTone { neutral, brand, alert }

/// Contador, com "99+" acima de 99. O que ele conta precisa estar no rótulo do
/// controle em volta.
class CntCount extends StatelessWidget {
  const CntCount(int this.count, {super.key, this.tone = CntCountTone.neutral});

  /// Só um ponto: há algo aqui.
  const CntCount.dot({super.key, this.tone = CntCountTone.alert})
    : count = null;

  final int? count;
  final CntCountTone tone;

  static const height = 18.0;

  static String _text(int count) => count > 99 ? '99+' : '$count';

  static TextStyle _style(BuildContext context) => context.cntText.caption
      .copyWith(fontWeight: FontWeight.w600, fontFeatures: CntTheme.tabular);

  /// Largura que a contagem ocupa, para quem reparte uma linha antes de montar.
  static double widthOf(BuildContext context, int count) {
    final painter = TextPainter(
      text: TextSpan(
        text: _text(count),
        style: DefaultTextStyle.of(context).style.merge(_style(context)),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final border = context.cnt.highContrast ? 2 * CntStroke.hairline : 0;
    final width = painter.width + 2 * CntSpace.x1 + border;
    painter.dispose();
    return width < height ? height : width.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final (background, ink) = switch (tone) {
      CntCountTone.neutral => (c.elevated, c.textSecondary),
      CntCountTone.brand => (c.primaryButtonBg, c.primaryButtonFg),
      // O vermelho é claro no tema escuro e escuro no claro, como a superfície
      // ao contrário.
      CntCountTone.alert => (c.negative, c.card),
    };
    final count = this.count;
    final border = c.highContrast ? Border.all(color: c.borderStrong) : null;
    if (count == null) {
      return ExcludeSemantics(
        child: Container(
          width: CntSize.dot,
          height: CntSize.dot,
          decoration: BoxDecoration(
            color: tone == CntCountTone.neutral ? c.textSecondary : background,
            shape: BoxShape.circle,
            border: border,
          ),
        ),
      );
    }
    return Container(
      constraints: const BoxConstraints(minWidth: height, minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: CntSpace.x1),
      decoration: BoxDecoration(
        color: background,
        borderRadius: CntRadius.pills,
        border: border,
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          _text(count),
          semanticsLabel: '$count',
          style: _style(context).copyWith(color: ink),
        ),
      ),
    );
  }
}
