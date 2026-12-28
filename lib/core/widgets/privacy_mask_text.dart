import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_mask.dart';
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
    this.maskedText = 'R\$ •••••',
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

    return MaskReveal(
      masked: isMasked,
      child: isMasked
          ? Text.rich(
              maskedSpan(
                maskedText,
                DefaultTextStyle.of(context).style.merge(effectiveStyle),
              ),
              semanticsLabel: maskedValueLabel,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: overflow,
            )
          : Text(
              value,
              style: effectiveStyle,
              textAlign: textAlign,
              maxLines: maxLines,
              overflow: overflow,
            ),
    );
  }

  TextStyle _resolveStyle(BuildContext context) {
    final base = style ?? Theme.of(context).textTheme.bodyMedium;
    if (!useTabularMono) {
      return base ?? const TextStyle();
    }
    return TextStyle(
      fontFamily: CntTheme.sansFontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ).merge(base).copyWith(fontFeatures: CntTheme.tabular);
  }
}
