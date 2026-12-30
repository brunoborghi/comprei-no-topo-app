import 'package:comprei_no_topo_app/core/navigation/cnt_path.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_crossing_span.dart';
import 'package:comprei_no_topo_app/core/utils/cnt_format.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_button.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_key_value.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/assets/domain/services/purchase_crossing.dart';
import 'package:comprei_no_topo_app/features/assets/presentation/bloc/purchase_reading_cubit.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// As compras perto da máxima, da mais recente à mais antiga, com o que
/// aconteceu depois de cada uma. Usa as velas que o Raio-X já carregou. Sem
/// compra assim, não ocupa altura: o respiro acima é dela. A linha de uma compra
/// em travessia leva à aba Topos.
class PurchaseCrossings extends StatefulWidget {
  const PurchaseCrossings({
    super.key,
    required this.state,
    required this.holding,
  });

  final PurchaseReadingState state;

  /// Ainda há posição no ativo.
  final bool holding;

  static const _first = 5;

  @override
  State<PurchaseCrossings> createState() => _PurchaseCrossingsState();
}

class _PurchaseCrossingsState extends State<PurchaseCrossings> {
  late List<PurchaseCrossing> _crossings = _read();
  var _all = false;

  List<PurchaseCrossing> _read() => readCrossings(
    widget.state.reading,
    widget.state.series?.bars ?? const [],
    holding: widget.holding,
  ).reversed.toList();

  @override
  void didUpdateWidget(PurchaseCrossings old) {
    super.didUpdateWidget(old);
    if (widget.state.reading != old.state.reading ||
        !identical(widget.state.series, old.state.series) ||
        widget.holding != old.holding) {
      _crossings = _read();
    }
  }

  static String? _situation(PurchaseCrossing crossing) {
    final span = crossingSpan(crossing.days);
    return switch (crossing.status) {
      CrossingStatus.overcome => 'Superada em $span',
      CrossingStatus.crossing => 'Em travessia há $span',
      CrossingStatus.held || CrossingStatus.closed => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_crossings.isEmpty) return const SizedBox.shrink();
    final hidden = _crossings.length - PurchaseCrossings._first;
    final toTops = CntPathOpener.actionOf(context, CntPathTarget.tops);
    final shown = _all ? _crossings : _crossings.take(PurchaseCrossings._first);
    return Padding(
      padding: const EdgeInsets.only(top: CntSpace.x4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            explicitChildNodes: true,
            label: 'Compras perto da máxima',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, crossing) in shown.indexed)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: i == 0
                          ? null
                          : Border(
                              top: BorderSide(color: context.cnt.borderFaint),
                            ),
                    ),
                    child: _CrossingRow(
                      date: CntFormat.dateBr(crossing.boughtOn),
                      situation: _situation(crossing) ?? '',
                      onTap: crossing.status == CrossingStatus.crossing
                          ? toTops
                          : null,
                    ),
                  ),
              ],
            ),
          ),
          if (hidden > 0)
            Align(
              alignment: Alignment.centerLeft,
              child: CntButton.ghost(
                label: _all ? 'Ver menos' : 'Ver mais $hidden',
                size: CntControlSize.sm,
                onPressed: () => setState(() => _all = !_all),
              ),
            ),
        ],
      ),
    );
  }
}

/// A data da compra e o que aconteceu depois. Com [onTap], a linha inteira é o
/// alvo.
class _CrossingRow extends StatelessWidget {
  const _CrossingRow({
    required this.date,
    required this.situation,
    required this.onTap,
  });

  final String date, situation;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return CntKeyValue(label: date, value: Text(situation));
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: CntPressable(
          onTap: onTap,
          borderRadius: BorderRadius.zero,
          pressedScale: CntPressable.pressScale,
          bleed: const EdgeInsets.symmetric(horizontal: CntSpace.x3),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: CntSize.touch),
            child: CntKeyValue(
              label: date,
              value: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: CntSpace.x2,
                children: [
                  Flexible(child: Text(situation)),
                  Icon(
                    LucideIcons.arrowRight,
                    size: CntSize.iconMd,
                    color: context.cnt.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
