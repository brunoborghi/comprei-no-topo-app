import 'dart:async';

import 'package:comprei_no_topo_app/core/preferences/device_preferences.dart';
import 'package:comprei_no_topo_app/core/presentation/cubit/privacy_cubit.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_feedback.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Mostra um dos quatro momentos: novo Topo, meta de independência atingida,
/// importação concluída e primeiro registro. Cada [event] aparece uma vez neste
/// aparelho: devolve `false`, sem mostrar, quando ele já apareceu.
///
/// [event] identifica o acontecimento e o titular, sem levar valor nem dado
/// pessoal, porque fica gravado. Exemplo: `novo-topo/<titular>/2026-12-28`.
bool showCntMoment(
  BuildContext context, {
  required DevicePreferences preferences,
  required String event,
  required String title,
  String? message,
  double? amount,
}) {
  if (preferences.momentSeen(event)) return false;
  // O registro vem antes, para duas chamadas seguidas não mostrarem duas vezes.
  unawaited(preferences.markMomentSeen(event));
  ScaffoldMessenger.of(context).showSnackBar(
    CntToast(
      duration: CntMoment.duration,
      content: CntMoment(title: title, message: message, amount: amount),
    ),
  );
  return true;
}

/// Conteúdo do destaque. Abra com [showCntMoment].
class CntMoment extends StatefulWidget {
  const CntMoment({super.key, required this.title, this.message, this.amount});

  static const duration = Duration(seconds: 6);

  final String title;

  /// Uma frase, sem valor: ela aparece também com os valores ocultos.
  final String? message;

  /// Completa o título ("Novo topo: R$ 189.400"). Some com valores ocultos.
  final double? amount;

  @override
  State<CntMoment> createState() => _CntMomentState();
}

class _CntMomentState extends State<CntMoment>
    with SingleTickerProviderStateMixin {
  AnimationController? _ripple;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ripple != null || MediaQuery.disableAnimationsOf(context)) return;
    // Uma onda só, depois de o aviso chegar ao lugar.
    final CntMotion(:base, :ripple) = CntMotion.regular;
    _ripple = AnimationController(vsync: this, duration: base + ripple)
      ..forward();
  }

  @override
  void dispose() {
    _ripple?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final masked = context.select<PrivacyCubit, bool>((cubit) => cubit.state);
    final CntMotion(:base, :ripple) = CntMotion.regular;
    final amount = masked ? null : widget.amount;
    final art = CntPinArt(
      CntPinScene.novoTopo,
      size: CntPinArtSize.inline,
      ripple: _ripple?.drive(
        CurveTween(
          curve: Interval(
            base.inMilliseconds / (base + ripple).inMilliseconds,
            1,
          ),
        ),
      ),
    );
    final copy = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: CntSpace.x1,
      children: [
        Text(
          amount == null
              ? widget.title
              : '${widget.title}: ${CntFormat.brl(amount, decimals: 0)}',
          style: t.sectionTitle,
        ),
        if (widget.message case final message?)
          Text(
            message,
            style: t.body.copyWith(color: context.cnt.textSecondary),
          ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        CntSpace.x4,
        CntSpace.x4,
        CntSpace.x2,
        CntSpace.x4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: CntSpace.x2,
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) =>
                  box.maxWidth < MediaQuery.textScalerOf(context).scale(260)
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: CntSpace.x3,
                      children: [art, copy],
                    )
                  : Row(
                      spacing: CntSpace.x4,
                      children: [
                        art,
                        Expanded(child: copy),
                      ],
                    ),
            ),
          ),
          CntIconButton(
            icon: CntIcons.close,
            tooltip: 'Fechar',
            size: CntControlSize.sm,
            onPressed: () =>
                ScaffoldMessenger.of(context)
                    .hideCurrentSnackBar(reason: SnackBarClosedReason.dismiss),
          ),
        ],
      ),
    );
  }
}
