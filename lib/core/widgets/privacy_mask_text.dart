import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Displays financial values with tabular monospace alignment and selective privacy masking.
///
/// - When [isSensitive] is `true` (default) and [PrivacyCubit] is active, renders
///   [maskedText] while preserving line height to avoid layout shifts.
/// - When [isSensitive] is `false` (public market metrics like share price, P/L, DY,
///   Ibovespa, Focus), always renders [value] visibly per `shell-and-design-system/spec.md`.
class PrivacyMaskText extends StatelessWidget {
  const PrivacyMaskText(
    this.value, {
    super.key,
    this.style,
    this.maskedText = 'R\$ •••',
    this.isSensitive = true,
    this.useTabularMono = true,
    this.textAlign,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String value;
  final TextStyle? style;
  final String maskedText;
  final bool isSensitive;
  final bool useTabularMono;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final isMasked =
        isSensitive &&
        context.select<PrivacyCubit, bool>((cubit) => cubit.state);

    final effectiveStyle = _resolveStyle(context);

    return Text(
      isMasked ? maskedText : value,
      semanticsLabel: isMasked ? 'Valor protegido' : null,
      style: effectiveStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  TextStyle _resolveStyle(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyMedium;
    if (!useTabularMono) {
      return base ?? const TextStyle();
    }
    final mono = AppTypography.mono(
      fontSize: base?.fontSize ?? 14,
      fontWeight: base?.fontWeight ?? FontWeight.w500,
      color: base?.color,
      height: base?.height,
      letterSpacing: base?.letterSpacing,
    );
    return mono;
  }
}
