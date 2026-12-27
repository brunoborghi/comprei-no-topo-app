part of 'live_market_page.dart';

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
