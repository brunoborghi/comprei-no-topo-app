import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_tone.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/core/utils/cnt_format.dart'
    show CntCurrency;

/// Papel tipográfico de um valor.
enum CntAmountSize {
  /// Valor principal da tela, um por tela.
  hero,
  kpi,
  kpiSm,
  body,
  caption;

  /// Símbolo e centavos em 62% do corpo. Nos menores, só a cor muda.
  bool get _smallCents => index <= kpiSm.index;

  TextStyle style(BuildContext context) {
    final t = context.cntText;
    return switch (this) {
      hero => t.hero,
      kpi => t.kpi,
      kpiSm => t.kpiSm,
      body => t.bodyStrong,
      caption => t.caption.copyWith(color: context.cnt.textPrimary),
    };
  }

  TextScaler scaler(BuildContext context) => this == hero
      ? CntTextStyles.displayScaler(context)
      : MediaQuery.textScalerOf(context);
}

/// Sufixo e sinal de porcento, menores que o número, sem passar do piso de 11.
TextStyle _unitStyle(TextStyle base) =>
    base.atSize(math.min(base.fontSize!, math.max(11, base.fontSize! * .85)));

TextPainter _layout(
  InlineSpan span,
  BuildContext context,
  TextScaler scaler, {
  TextAlign align = TextAlign.start,
  double width = 0,
}) => TextPainter(
  text: span,
  textDirection: Directionality.of(context),
  textScaler: scaler,
  textAlign: align,
  maxLines: 1,
)..layout(minWidth: width);

/// Valor em dinheiro. O símbolo e os centavos ficam em segundo plano e nada
/// quebra entre eles. Sem largura, passa sozinho para a forma curta, com o
/// valor completo no tooltip.
///
/// Usa `LayoutBuilder`: não cabe dentro de `IntrinsicWidth`.
class CntAmount extends StatelessWidget {
  const CntAmount(
    this.value, {
    super.key,
    this.currency = CntCurrency.brl,
    this.size,
    this.compact = false,
    this.showCents = true,
    this.decimals = 2,
    this.signed = false,
    this.tone = false,
    this.masked,
    this.loading = false,
    this.rolling = false,
  });

  /// Nulo mostra um travessão.
  final double? value;
  final CntCurrency currency;

  /// Padrão: `kpi`, ou o papel que `CntMetric` pede.
  final CntAmountSize? size;

  /// "R$ 184,2 mil".
  final bool compact;
  final bool showCents;

  /// Casas fixas por coluna. Acima de duas, os zeros finais ficam apagados.
  final int decimals;

  /// Mostra "+" em valor positivo.
  final bool signed;

  /// Cor de ganho ou perda pelo sinal.
  final bool tone;

  /// Nulo segue a preferência de valores ocultos. Preço de mercado é público:
  /// passe `false`.
  final bool? masked;

  /// Esqueleto na largura esperada.
  final bool loading;

  /// Os algarismos rolam quando o valor muda. Ver [CntRollingNumber].
  final bool rolling;

  CntAmount sized(CntAmountSize fallback) => size != null
      ? this
      : CntAmount(
          value,
          key: key,
          currency: currency,
          size: fallback,
          compact: compact,
          showCents: showCents,
          decimals: decimals,
          signed: signed,
          tone: tone,
          masked: masked,
          loading: loading,
          rolling: rolling,
        );

  List<InlineSpan> _spans(BuildContext context, double value, bool compact) {
    final size = this.size ?? CntAmountSize.kpi;
    final c = context.cnt;
    final base = size.style(context);
    final parts = CntFormat.moneyParts(
      value,
      decimals: showCents ? decimals : 0,
      compact: compact,
      signed: signed,
    );
    final style = tone && parts.sign.isNotEmpty
        ? base.copyWith(color: value < 0 ? c.negative : c.positive)
        : base;
    final quiet = (size._smallCents ? base.atSize(base.fontSize! * .62) : base)
        .copyWith(color: c.textSecondary);
    final cents = parts.cents;
    final zeros = decimals > 2 && parts.unit.isEmpty
        ? RegExp(r'0*$').firstMatch(cents)!.start
        : cents.length;
    return [
      if (parts.sign.isNotEmpty) TextSpan(text: parts.sign, style: style),
      TextSpan(text: currency.symbol, style: quiet),
      TextSpan(text: '${CntFormat.thinSpace}${parts.whole}', style: style),
      if (parts.unit.isNotEmpty) ...[
        TextSpan(text: cents, style: style),
        TextSpan(
          text: '\u00A0${parts.unit}',
          style: _unitStyle(base).copyWith(color: c.textSecondary),
        ),
      ] else ...[
        if (zeros > 0) TextSpan(text: cents.substring(0, zeros), style: quiet),
        if (zeros < cents.length)
          TextSpan(
            text: cents.substring(zeros),
            style: quiet.copyWith(color: c.textTertiary),
          ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final size = this.size ?? CntAmountSize.kpi;
    final style = size.style(context);
    final scaler = size.scaler(context);
    if (loading) {
      final em = scaler.scale(style.fontSize!);
      return CntSkeleton(width: em * 5.4, height: em * style.height!);
    }
    final amount = value;
    if (amount == null || !amount.isFinite) {
      return Text(
        CntFormat.missing,
        semanticsLabel: 'sem dado',
        textScaler: scaler,
        style: style.copyWith(color: c.textTertiary),
      );
    }
    final hidden =
        masked ?? context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final Widget content;
    if (hidden) {
      final symbol = size._smallCents
          ? style.atSize(style.fontSize! * .62)
          : style;
      content = Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: currency.symbol,
              style: symbol.copyWith(color: c.textSecondary),
            ),
            maskedSpan(
              '${CntFormat.thinSpace}•',
              style.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        textScaler: scaler,
        maxLines: 1,
        softWrap: false,
      );
    } else {
      content = LayoutBuilder(
        builder: (context, box) {
          TextSpan span(bool compact) =>
              TextSpan(children: _spans(context, amount, compact));
          bool fits(InlineSpan span) {
            if (!box.hasBoundedWidth) return true;
            final painter = _layout(span, context, scaler);
            final fits = painter.width <= box.maxWidth;
            painter.dispose();
            return fits;
          }

          final full = span(compact);
          final short = compact || fits(full) ? full : span(true);
          final shortened = !identical(full, short);
          Widget text = rolling
              ? _RollingText(span: short, value: amount, scaler: scaler)
              : Text.rich(
                  short,
                  textScaler: scaler,
                  maxLines: 1,
                  softWrap: false,
                );
          // A forma curta também pode não caber. Um número cortado engana.
          if ((compact || shortened) && !fits(short)) {
            text = FittedBox(fit: BoxFit.scaleDown, child: text);
          }
          return shortened || compact
              ? CntTooltip(
                  message: span(false).toPlainText(),
                  excludeFromSemantics: true,
                  child: text,
                )
              : text;
        },
      );
    }
    return Semantics(
      label: hidden
          ? maskedValueLabel
          : CntFormat.moneySpoken(amount, currency: currency),
      excludeSemantics: true,
      child: MaskReveal(masked: hidden, child: content),
    );
  }
}

enum CntDeltaVariant {
  /// Só o texto colorido.
  text,

  /// Sobre o fundo suave da cor.
  pill,

  /// Sem seta, para tabela densa. O sinal continua.
  inline,
}

/// Variação com seta e sinal, que dizem o mesmo que a cor. Zero é neutro e não
/// tem seta.
class CntDelta extends StatelessWidget {
  /// Variação percentual, como em "+2,14%".
  const CntDelta(
    this.percent, {
    super.key,
    this.variant = CntDeltaVariant.text,
    this.neutral = false,
    this.period,
    this.decimals = 2,
    this.style,
    this.private = false,
  }) : amount = null,
       currency = CntCurrency.brl,
       _points = false,
       _change = null,
       _child = null;

  /// Pontos percentuais, como em "+5,8 p.p.".
  const CntDelta.points(
    double? points, {
    super.key,
    this.variant = CntDeltaVariant.text,
    this.neutral = false,
    this.period,
    this.decimals = 1,
    this.style,
    this.private = false,
  }) : percent = points,
       amount = null,
       currency = CntCurrency.brl,
       _points = true,
       _change = null,
       _child = null;

  /// Variação em dinheiro, com o percentual opcional ao lado.
  const CntDelta.money(
    this.amount, {
    super.key,
    this.percent,
    this.currency = CntCurrency.brl,
    this.variant = CntDeltaVariant.text,
    this.neutral = false,
    this.period,
    this.decimals = 2,
    this.style,
    this.private = true,
  }) : _points = false,
       _change = null,
       _child = null;

  /// Texto já formatado, com o próprio sinal. Só para `CntMetricChange`.
  const CntDelta.wrap({super.key, required this._change, required this._child})
    : percent = null,
      amount = null,
      currency = CntCurrency.brl,
      variant = CntDeltaVariant.pill,
      neutral = false,
      period = null,
      decimals = 2,
      style = null,
      private = false,
      _points = false;

  final double? percent, amount;
  final CntCurrency currency;
  final CntDeltaVariant variant;

  /// Quando subir não é bom nem ruim, como o peso de uma classe.
  final bool neutral;

  /// "hoje", "no mês", "em 12 meses".
  final String? period;
  final int decimals;

  /// Padrão: `labelStrong`. A cor vem da variação.
  final TextStyle? style;

  /// Some com os valores ocultos. Variação de mercado é pública.
  final bool private;
  final bool _points;
  final double? _change;
  final Widget? _child;

  Color _ink(CntColors c, int direction) {
    if (neutral || direction == 0) return c.textSecondary;
    final tone = direction > 0 ? CntTone.positive : CntTone.negative;
    return variant == CntDeltaVariant.pill ? tone.onSoft(c) : tone.ink(c);
  }

  Widget _surface(BuildContext context, int direction, Widget child) {
    if (variant != CntDeltaVariant.pill) return child;
    final c = context.cnt;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: neutral || direction == 0
            ? c.hover
            : direction > 0
            ? c.positiveSoft
            : c.negativeSoft,
        borderRadius: CntRadius.tags,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CntSpace.x1_5,
          vertical: CntSpace.x0_5,
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cnt, t = context.cntText;
    final base = style ?? t.labelStrong;
    if (_child case final child?) {
      final direction = (_change ?? 0).sign.toInt();
      return _surface(
        context,
        direction,
        DefaultTextStyle(
          style: base.copyWith(color: _ink(c, direction)),
          child: child,
        ),
      );
    }
    double? finite(double? value) => value?.isFinite == true ? value : null;
    final money = finite(amount), rate = finite(percent);
    if (money == null && rate == null) {
      return Text(
        CntFormat.missing,
        semanticsLabel: 'sem dado',
        style: base.copyWith(color: c.textTertiary),
      );
    }
    final hidden =
        private && context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final suffix = period == null
        ? null
        : TextSpan(
            text: ' $period',
            style: t.caption.copyWith(color: c.textSecondary),
          );
    // O percentual não é dado sensível: com valores ocultos, só o dinheiro some.
    if (hidden && rate == null) {
      return Text.rich(
        TextSpan(
          children: [
            maskedSpan('•', base.copyWith(color: c.textSecondary)),
            ?suffix,
          ],
        ),
        semanticsLabel: maskedValueLabel,
      );
    }

    // O sinal conta depois do arredondamento: 0,001 é "0,00%" e fica neutro.
    final rateText = rate == null
        ? ''
        : CntFormat.decimal(rate.abs(), decimals: decimals);
    final rateSign = !rateText.contains(RegExp('[1-9]'))
        ? 0
        : rate!.sign.toInt();
    final parts = money == null || hidden
        ? null
        : CntFormat.moneyParts(money, signed: true);
    final moneySign = parts == null || parts.sign.isEmpty
        ? 0
        : money!.sign.toInt();
    final direction = moneySign != 0 ? moneySign : rateSign;
    final ink = _ink(c, direction);
    final strong = base.copyWith(color: ink);
    final unit = _unitStyle(strong);
    String sign(int value) => value == 0
        ? ''
        : value > 0
        ? '+'
        : CntFormat.minus;

    final text = Text.rich(
      TextSpan(
        style: strong,
        children: [
          if (parts != null)
            TextSpan(
              text:
                  '${parts.sign}${currency.symbol}${CntFormat.thinSpace}'
                  '${parts.whole}${parts.cents}',
            ),
          if (hidden && money != null) ...[
            maskedSpan('•', base.copyWith(color: c.textSecondary)),
            const TextSpan(text: ' · '),
          ],
          if (parts != null && rate != null) const TextSpan(text: ' · '),
          if (rate != null) ...[
            TextSpan(text: '${sign(rateSign)}$rateText'),
            TextSpan(text: _points ? '\u00A0p.p.' : '%', style: unit),
          ],
          ?suffix,
        ],
      ),
    );
    final spoken = [
      if (money != null && !hidden)
        CntFormat.moneySpoken(money.abs(), currency: currency),
      if (rate != null)
        '$rateText ${_points ? 'pontos percentuais' : 'por cento'}',
    ].join(', ');
    return Semantics(
      label: [
        switch (direction) {
          > 0 => 'Alta de $spoken',
          < 0 => 'Queda de $spoken',
          _ => 'Sem variação',
        },
        ?period,
      ].join(' '),
      excludeSemantics: true,
      child: _surface(
        context,
        direction,
        variant == CntDeltaVariant.inline || direction == 0
            ? text
            : Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CntSpace.x1,
                children: [
                  CustomPaint(
                    size: Size.square(
                      MediaQuery.textScalerOf(context).scale(CntSize.dot),
                    ),
                    painter: _DirectionPainter(direction, ink),
                  ),
                  Flexible(child: text),
                ],
              ),
      ),
    );
  }
}

/// Triângulo para cima ou para baixo. As fontes do produto não têm setas.
class _DirectionPainter extends CustomPainter {
  const _DirectionPainter(this.direction, this.color);
  final int direction;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final w = size.width, h = size.height;
    final (base, tip) = direction > 0 ? (h * .9, h * .1) : (h * .1, h * .9);
    canvas.drawPath(
      Path()
        ..moveTo(0, base)
        ..lineTo(w, base)
        ..lineTo(w / 2, tip)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(_DirectionPainter old) =>
      old.direction != direction || old.color != color;
}

/// Número cujos algarismos rolam quando o valor muda com a tela montada: para
/// cima se subiu, para baixo se caiu. A primeira exibição, a volta para a aba e
/// o movimento reduzido são diretos. Em tabela, não use.
class CntRollingNumber extends StatelessWidget {
  const CntRollingNumber(
    this.value, {
    super.key,
    required this.format,
    this.style,
    this.flash = false,
  });

  final double value;
  final String Function(double value) format;

  /// Padrão: `kpiSm`.
  final TextStyle? style;

  /// O fundo pisca na cor do ganho ou da perda.
  final bool flash;

  @override
  Widget build(BuildContext context) => _RollingText(
    span: TextSpan(text: format(value), style: style ?? context.cntText.kpiSm),
    value: value,
    scaler: MediaQuery.textScalerOf(context),
    flash: flash,
  );
}

class _RollingText extends StatefulWidget {
  const _RollingText({
    required this.span,
    required this.value,
    required this.scaler,
    this.flash = false,
  });

  final TextSpan span;
  final double value;
  final TextScaler scaler;
  final bool flash;

  @override
  State<_RollingText> createState() => _RollingTextState();
}

class _RollingTextState extends State<_RollingText>
    with SingleTickerProviderStateMixin {
  AnimationController? _roll;
  _RollPainter? _painter;

  @override
  void didUpdateWidget(_RollingText old) {
    super.didUpdateWidget(old);
    final from = old.span.toPlainText(), to = widget.span.toPlainText();
    if (from == to && old.scaler == widget.scaler) return;
    _stop();
    final motion = CntMotion.of(context).base;
    if (from == to ||
        old.value == widget.value ||
        motion == Duration.zero ||
        // Mudou numa aba escondida: ao voltar, o número já está lá.
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    final style = DefaultTextStyle.of(context).style;
    TextPainter layout(TextSpan span) => _layout(
      TextSpan(style: style, children: [span]),
      context,
      widget.scaler,
    );
    final rolling = _RollPainter.diff(from, to);
    final roll = _roll ??= AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status.isCompleted && mounted) setState(_stop);
      });
    final rise = widget.value > old.value;
    final c = context.cnt;
    _painter = _RollPainter(
      animation: roll,
      from: layout(old.span),
      to: layout(widget.span),
      length: to.length,
      offset: to.length - from.length,
      rolling: rolling,
      motion: motion,
      rise: rise,
      flash: !widget.flash
          ? null
          : rise
          ? c.positiveSoft
          : c.negativeSoft,
    );
    roll
      ..duration = _painter!.total
      ..forward(from: 0);
  }

  void _stop() {
    _roll?.stop();
    _painter?.dispose();
    _painter = null;
  }

  @override
  void dispose() {
    _stop();
    _roll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      foregroundPainter: _painter,
      // O texto continua no lugar: guarda a largura, a linha de base e a
      // leitura de tela. Só o desenho passa para o pintor.
      child: Opacity(
        opacity: _painter == null ? 1 : 0,
        alwaysIncludeSemantics: true,
        child: Text.rich(
          widget.span,
          textScaler: widget.scaler,
          textAlign: TextAlign.start,
          maxLines: 1,
          softWrap: false,
        ),
      ),
    ),
  );
}

class _RollPainter extends CustomPainter {
  _RollPainter({
    required this.animation,
    required this.from,
    required this.to,
    required this.length,
    required this.offset,
    required this.rolling,
    required this.motion,
    required this.rise,
    required this.flash,
  }) : super(repaint: animation);

  final AnimationController animation;
  final TextPainter from, to;
  final int length, offset;

  /// Posições em [to] que rolam, da direita para a esquerda.
  final List<int> rolling;
  final Duration motion;
  final bool rise;
  final Color? flash;

  Duration get total =>
      motion + CntMotion.digitStep * math.max(0, rolling.length - 1);

  static bool _digit(String text, int at) {
    final unit = text.codeUnitAt(at);
    return unit >= 0x30 && unit <= 0x39;
  }

  /// Os textos se alinham pela direita, onde estão as unidades.
  static List<int> diff(String from, String to) {
    final offset = to.length - from.length;
    return [
      for (var i = to.length - 1; i >= 0; i--)
        if (_digit(to, i) && (i < offset || from[i - offset] != to[i])) i,
    ];
  }

  Rect? _box(TextPainter painter, int at) {
    if (at < 0) return null;
    final boxes = painter.getBoxesForSelection(
      TextSelection(baseOffset: at, extentOffset: at + 1),
    );
    return boxes.isEmpty ? null : boxes.first.toRect();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (flash case final color?) {
      canvas.drawRRect(
        CntRadius.tags.toRRect((Offset.zero & size).inflate(CntSpace.x0_5)),
        Paint()
          ..color = Color.lerp(color, color.withAlpha(0), animation.value)!,
      );
    }
    final moving = rolling.toSet();
    final still = Path();
    for (var i = 0; i < length; i++) {
      if (moving.contains(i)) continue;
      if (_box(to, i) case final box?) still.addRect(box);
    }
    canvas
      ..save()
      ..clipPath(still);
    to.paint(canvas, Offset.zero);
    canvas.restore();

    final elapsed = animation.value * total.inMicroseconds;
    for (final (order, at) in rolling.indexed) {
      final box = _box(to, at);
      if (box == null) continue;
      final t = CntMotion.expressive.transform(
        ((elapsed - order * CntMotion.digitStep.inMicroseconds) /
                motion.inMicroseconds)
            .clamp(0.0, 1.0),
      );
      final travel = rise ? box.height : -box.height;
      canvas
        ..save()
        ..clipRect(box);
      to.paint(canvas, Offset(0, travel * (1 - t)));
      final before = _box(from, at - offset);
      if (before != null) {
        from.paint(
          canvas,
          Offset(box.left - before.left, box.top - before.top - travel * t),
        );
      }
      canvas.restore();
    }
  }

  void dispose() {
    from.dispose();
    to.dispose();
  }

  @override
  bool shouldRepaint(_RollPainter old) => old != this;
}
