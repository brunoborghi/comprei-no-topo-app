import 'package:comprei_no_topo_app/core/widgets/cnt_popover.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum _Freshness { live, delayed, stale, closed }

/// De quando é o dado. [detail] vai no tooltip, com a fonte e o horário exato.
class CntFreshness extends StatelessWidget {
  /// Preço do momento. A cada [revision] nova o ponto faz uma onda.
  const CntFreshness.live({
    super.key,
    this.label = 'Agora',
    this.detail,
    this.revision,
  }) : _state = _Freshness.live;

  /// "Há 3 min", "Cotação de ontem", "Fechamento de 26/12".
  const CntFreshness.delayed(this.label, {super.key, this.detail})
    : revision = null,
      _state = _Freshness.delayed;

  /// "Desatualizado desde 14:02".
  const CntFreshness.stale(String since, {super.key, this.detail})
    : label = 'Desatualizado desde $since',
      revision = null,
      _state = _Freshness.stale;

  const CntFreshness.closed({
    super.key,
    this.label = 'Mercado fechado',
    this.detail,
  }) : revision = null,
       _state = _Freshness.closed;

  final String label;
  final String? detail;
  final Object? revision;
  final _Freshness _state;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    final ink = switch (_state) {
      _Freshness.live => c.textSecondary,
      _Freshness.stale => c.warning,
      _ => c.textTertiary,
    };
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: CntSpace.x1,
      children: [
        _state == _Freshness.live
            // A onda da marca vai a 35 px. Aqui ela para antes do texto.
            ? CntEndDot(
                color: c.positive,
                revision: revision,
                reach: CntSize.iconXs,
              )
            : Icon(LucideIcons.clock, size: CntSize.iconXs, color: ink),
        Flexible(
          child: Text(
            label,
            style: context.cntText.caption.copyWith(color: ink),
          ),
        ),
      ],
    );
    return CntTooltip(message: detail ?? '', child: row);
  }
}
