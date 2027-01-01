import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:material_ui/material_ui.dart';

/// As cores da Travessia, para a página e para o cabeçalho do app sobre ela. Com
/// [active] falso, [child] fica como está, no mesmo lugar da árvore.
class CntJourneyScope extends StatelessWidget {
  const CntJourneyScope({
    super.key,
    this.active = true,
    this.ground = false,
    required this.child,
  });

  final bool active;

  /// Pinta o fundo da página.
  final bool ground;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt;
    return Theme(
      data: !active || c.highContrast
          ? Theme.of(context)
          : CntTheme.scopeOf(context, c.journey),
      child: ground
          ? Builder(
              builder: (context) =>
                  ColoredBox(color: context.cnt.canvas, child: child),
            )
          : child,
    );
  }
}

/// O palco da Travessia: o bloco principal de cada aba, em gradiente violeta nos
/// dois temas. Um por aba. Em alto contraste é um card comum.
class CntStage extends StatelessWidget {
  const CntStage({super.key, this.padding, required this.builder});

  /// Nulo, a margem de card.
  final EdgeInsetsGeometry? padding;

  /// Recebe o contexto com as cores do palco.
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    if (context.cnt.highContrast) {
      return CntCardSurface(
        padding: padding,
        clipBehavior: Clip.antiAlias,
        child: Builder(builder: builder),
      );
    }
    final stage = CntColors.stage;
    return Theme(
      data: CntTheme.scopeOf(context, stage),
      child: Container(
        padding: padding ?? EdgeInsets.all(context.cntDensity.cardPadding),
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: CntColors.stageGround,
          ),
          shape: CntShape.border(
            CntRadius.cards,
            side: BorderSide(color: stage.borderSubtle),
          ),
        ),
        // O texto e o ícone sem cor própria herdam a do palco, não a da página.
        child: DefaultTextStyle.merge(
          style: TextStyle(color: stage.textPrimary),
          child: CntGround(
            CntGroundTone.stage,
            child: Builder(builder: builder),
          ),
        ),
      ),
    );
  }
}
