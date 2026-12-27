part of 'live_market_page.dart';

class _IndicatorLabel extends StatelessWidget {
  const _IndicatorLabel({
    required this.label,
    required this.active,
    required this.color,
  });
  final String label;
  final bool active;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      constraints: const BoxConstraints(minHeight: 34),
      decoration: BoxDecoration(
        color: active ? c.primarySoft : null,
        borderRadius: CntRadius.controls,
        border: c.highContrast
            ? Border.all(color: active ? c.primary : c.borderStrong)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? color : null,
              border: active ? null : Border.all(color: color, width: 1.5),
            ),
            child: const SizedBox.square(dimension: 8),
          ),
          Text(
            label,
            style: context.cntText.labelSemiBold.copyWith(
              color: active ? c.accent : c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OhlcvToken extends StatelessWidget {
  const _OhlcvToken(this.label, this.value, {this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final t = context.cntText;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ', style: t.micro),
        Text(
          value,
          style: t.micro.copyWith(
            fontWeight: FontWeight.w700,
            color: color ?? c.textPrimary,
          ),
        ),
      ],
    );
  }
}
