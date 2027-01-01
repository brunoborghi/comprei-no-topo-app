import 'package:comprei_no_topo_app/core/copy/cnt_landing.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:material_ui/material_ui.dart';

/// As sete paradas no rodapé do palco. No celular, só a ativa tem nome.
class LandingStrip extends StatelessWidget {
  const LandingStrip({super.key, required this.active, required this.onStop});

  /// A parada ativa. Muda sete vezes na travessia, e não a cada quadro.
  final ValueListenable<int> active;
  final ValueChanged<int> onStop;

  /// Opacidade do fundo sobre a cena.
  static const _veil = .82;

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);
    final c = context.cnt.graphite;
    return LandingGraphite(
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: CntLanding.strip,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fadedInk(c.chrome, _veil),
            border: Border(top: BorderSide(color: c.chromeBorder)),
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: layout.safe.bottom),
            child: SizedBox(
              height: LandingLayout.strip,
              child: ValueListenableBuilder<int>(
                valueListenable: active,
                builder: (context, now, _) => Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final stop in LandingStop.values)
                      Expanded(
                        flex: layout.phone && stop.index == now ? 3 : 1,
                        child: _StopButton(
                          stop: stop,
                          active: stop.index == now,
                          passed: stop.index < now,
                          named: !layout.phone || stop.index == now,
                          onTap: () => onStop(stop.index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StopButton extends StatelessWidget {
  const _StopButton({
    required this.stop,
    required this.active,
    required this.passed,
    required this.named,
    required this.onTap,
  });

  final LandingStop stop;
  final bool active, passed, named;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    final t = context.cntText;
    final ink = active
        ? c.chromeText
        : passed
        ? c.chromeMuted
        : c.chromeFaint;
    return Semantics(
      container: true,
      button: true,
      selected: active,
      label: CntLanding.stopLabel(
        stop.index + 1,
        LandingStop.values.length,
        stop.copy.name,
      ),
      onTap: onTap,
      child: ExcludeSemantics(
        child: CntPressable(
          onTap: onTap,
          borderRadius: BorderRadius.zero,
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: active ? c.primary : Colors.transparent,
                  width: CntStroke.focus,
                ),
              ),
            ),
            child: Center(
              child: named
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CntSpace.x1_5,
                      ),
                      child: Text(
                        stop.copy.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (active ? t.labelStrong : t.label).copyWith(
                          color: ink,
                        ),
                      ),
                    )
                  : DecoratedBox(
                      decoration: BoxDecoration(
                        color: passed ? c.primary : ink,
                        borderRadius: CntRadius.pills,
                      ),
                      child: const SizedBox.square(dimension: CntSpace.x1_5),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
