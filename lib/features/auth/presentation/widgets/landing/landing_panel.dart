import 'dart:async';
import 'dart:math' as math;

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_trek.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/analytics/landing_action.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/models/landing_content.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_feature_panel.dart';
import 'package:comprei_no_topo_app/features/auth/presentation/widgets/landing/landing_layout.dart';
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Mostra [child] enquanto o caminhante está perto de [stop]. A opacidade e o
/// deslocamento são função do progresso: não há transição própria. Longe da
/// parada, o painel nem é montado.
class LandingPanelSlot extends StatelessWidget {
  const LandingPanelSlot({
    super.key,
    required this.progress,
    required this.stop,
    required this.child,
  });

  final ValueListenable<double> progress;
  final int stop;
  final Widget child;

  /// A partir daqui o painel responde ao toque.
  static const _answers = .6;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      child: RepaintBoundary(child: child),
      builder: (context, t, child) {
        final opacity = CntTrek.panelOpacity(t, stop);
        if (opacity == 0) return const SizedBox.shrink();
        return ExcludeSemantics(
          excluding: CntTrek.activeStop(t) != stop,
          child: IgnorePointer(
            ignoring: opacity <= _answers,
            child: Transform.translate(
              offset: Offset(0, still ? 0 : CntTrek.panelOffset(t, stop)),
              child: Opacity(opacity: opacity, child: child),
            ),
          ),
        );
      },
    );
  }
}

/// O texto e os recursos de uma parada e, ao lado, a miniatura do primeiro
/// recurso ou o cartão de acesso.
class LandingPanel extends StatefulWidget {
  const LandingPanel({
    super.key,
    required this.stop,
    required this.showcase,
    this.access,
    this.accessNotice = false,
  });

  final LandingStop stop;
  final LandingShowcase showcase;

  /// O cartão de acesso, só na Chegada.
  final Widget? access;

  /// O cartão traz um aviso e precisa de mais altura.
  final bool accessNotice;

  @override
  State<LandingPanel> createState() => _LandingPanelState();
}

class _LandingPanelState extends State<LandingPanel> {
  // No celular, a altura a partir da qual o cartão divide o painel com o título
  // e com o texto. Abaixo dela o botão sairia da vista.
  static const _titleRoom = 430.0, _bodyRoom = 510.0, _noticeRoom = 90.0;

  /// Com o texto maior que isto, a miniatura sai e o texto fica com a largura.
  static const _miniatureScale = 1.3;

  final _focus = <LandingFeature, FocusNode>{};

  @override
  void dispose() {
    for (final node in _focus.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _focusOf(LandingFeature feature) =>
      _focus[feature] ??= FocusNode(debugLabel: feature.id);

  void _open(LandingFeature feature) {
    // O toque não dá foco, e a miniatura não tem um. Sem isto, fechar o painel
    // não teria a quem devolvê-lo.
    _focusOf(feature).requestFocus();
    unawaited(
      showLandingFeature(
        context,
        feature: feature,
        origin: LandingFeatureOrigin.stop,
        showcase: widget.showcase,
      ),
    );
  }

  Widget? _miniature(BuildContext context) {
    if (MediaQuery.textScalerOf(context).scale(1) > _miniatureScale) {
      return null;
    }
    final feature = widget.stop
        .featuresOn(Theme.of(context).platform)
        .firstOrNull;
    if (feature == null) return null;
    final miniature = widget.showcase.miniature(context, feature, large: false);
    if (miniature == null) return null;
    // A miniatura não responde: o toque abre o detalhe e a rolagem é da página.
    // Pelo teclado e pelo leitor de tela, quem abre é o recurso ao lado.
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: () => _open(feature),
        child: IgnorePointer(child: RepaintBoundary(child: miniature)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final LandingPanel(:stop, :access, :accessNotice) = widget;
    final layout = LandingLayout.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        if (layout.phone) {
          final room =
              (box.maxHeight - (accessNotice ? _noticeRoom : 0)) /
              MediaQuery.textScalerOf(context).scale(1);
          final alone = access != null && room < _titleRoom;
          return _Scroll(
            padding: EdgeInsets.fromLTRB(
              layout.gutter,
              CntSpace.x2,
              layout.gutter,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CntSpace.x4,
              children: [
                if (!alone)
                  _Copy(
                    stop: stop,
                    focusOf: _focusOf,
                    onFeature: _open,
                    showBody: access == null || room >= _bodyRoom,
                  ),
                ?access,
              ],
            ),
          );
        }
        final miniature = access == null ? _miniature(context) : null;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            layout.gutter,
            layout.panelPadding,
            layout.gutter,
            0,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: layout.gutter,
            children: [
              Expanded(
                child: _Scroll(
                  child: _Copy(stop: stop, focusOf: _focusOf, onFeature: _open),
                ),
              ),
              // A Partida não tem miniatura, e o título usa a largura toda.
              // Sem miniatura por causa do texto grande, também.
              if (access != null || miniature != null)
                SizedBox(
                  width: layout.aside,
                  child: access != null
                      ? _Scroll(child: access)
                      : miniature == null
                      ? null
                      : _Cropped(child: miniature),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Numa janela baixa demais, a miniatura é cortada por baixo com esmaecimento.
/// Quando cabe, aparece inteira.
class _Cropped extends StatefulWidget {
  const _Cropped({required this.child});

  final Widget child;

  @override
  State<_Cropped> createState() => _CroppedState();
}

class _CroppedState extends State<_Cropped> {
  var _cut = false;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (box) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      stops: [1 - (CntSpace.x16 / box.height).clamp(0.0, 1.0), 1],
      colors: [Colors.black, _cut ? Colors.transparent : Colors.black],
    ).createShader(box),
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: (notice) {
        final cut = notice.metrics.maxScrollExtent > 0;
        if (cut != _cut) setState(() => _cut = cut);
        return true;
      },
      child: SingleChildScrollView(
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        child: widget.child,
      ),
    ),
  );
}

/// Com texto grande ou janela baixa, o painel rola por dentro. Quando cabe, o
/// gesto é da página.
class _Scroll extends StatelessWidget {
  const _Scroll({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) =>
      SingleChildScrollView(primary: false, padding: padding, child: child);
}

class _Copy extends StatelessWidget {
  const _Copy({
    required this.stop,
    required this.onFeature,
    required this.focusOf,
    this.showBody = true,
  });

  final LandingStop stop;
  final ValueChanged<LandingFeature> onFeature;
  final FocusNode Function(LandingFeature) focusOf;
  final bool showBody;

  /// Largura máxima do título, em corpos da fonte.
  static const _titleWidth = 9.5;

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);
    final c = context.cnt.graphite;
    final t = context.cntText;
    final copy = stop.copy;
    final scaler = CntTextStyles.displayScaler(context);
    // O cartaz da Partida é um papel maior, e a janela baixa e a do celular
    // descem um cada.
    final roles = [t.poster, t.posterSm, t.hero, t.display];
    final title =
        roles[(stop == LandingStop.partida ? 0 : 1) +
            (layout.phone ? 1 : 0) +
            (layout.short ? 1 : 0)];
    final features = stop.featuresOn(Theme.of(context).platform);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(copy.overline, style: t.overline.copyWith(color: c.primary)),
        const SizedBox(height: CntSpace.x2),
        Semantics(
          header: true,
          child: _BalancedText(
            copy.title,
            style: title.copyWith(color: c.chromeText),
            textScaler: scaler,
            maxWidth: scaler.scale(title.fontSize!) * _titleWidth,
          ),
        ),
        if (copy.lead case final lead?) ...[
          const SizedBox(height: CntSpace.x3),
          Text(
            lead,
            textScaler: scaler,
            style: t.lead.copyWith(color: c.chromeText),
          ),
        ],
        if (showBody) ...[
          const SizedBox(height: CntSpace.x3),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: CntSize.readingMax),
            child: Text(
              copy.body,
              style: t.body.copyWith(color: c.chromeMuted),
            ),
          ),
        ],
        if (features.isNotEmpty) ...[
          const SizedBox(height: CntSpace.x4),
          Wrap(
            spacing: CntSpace.x2,
            runSpacing: CntSpace.x2,
            children: [
              for (final feature in features)
                _FeatureChip(
                  feature: feature,
                  focusNode: focusOf(feature),
                  onTap: () => onFeature(feature),
                ),
            ],
          ),
        ],
        if (copy.hint case final hint?) ...[
          const SizedBox(height: CntSpace.x4),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: CntSpace.x1_5,
            children: [
              Flexible(
                child: Text(
                  hint,
                  style: t.caption.copyWith(color: c.chromeMuted),
                ),
              ),
              Icon(
                LucideIcons.arrowDown,
                size: CntSize.iconXs,
                color: c.chromeMuted,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Um título com as linhas de comprimento parecido: usa a menor largura que não
/// aumenta o número de linhas.
class _BalancedText extends StatelessWidget {
  const _BalancedText(
    this.text, {
    required this.style,
    required this.textScaler,
    required this.maxWidth,
  });

  final String text;
  final TextStyle style;
  final TextScaler textScaler;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: textScaler,
      );
      double heightAt(double width) =>
          (painter..layout(maxWidth: width)).height;
      var high = math.min(maxWidth, box.maxWidth), low = high / 2;
      final height = heightAt(high);
      while (high - low > 1) {
        final middle = (low + high) / 2;
        heightAt(middle) > height ? low = middle : high = middle;
      }
      painter.dispose();
      return SizedBox(
        width: high.ceilToDouble(),
        child: Text(text, style: style, textScaler: textScaler),
      );
    },
  );
}

/// O nome de um recurso. Abre o detalhe dele.
class _FeatureChip extends StatelessWidget {
  const _FeatureChip({
    required this.feature,
    required this.focusNode,
    required this.onTap,
  });

  final LandingFeature feature;
  final FocusNode focusNode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cnt.graphite;
    return LandingGraphite(
      child: CntPressable(
        onTap: onTap,
        focusNode: focusNode,
        borderRadius: CntRadius.pills,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.chromeElevated,
            borderRadius: CntRadius.pills,
            border: Border.all(color: c.chromeBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CntSpace.x3,
              vertical: CntSpace.x1_5,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: CntSpace.x1_5,
              children: [
                Icon(feature.icon, size: CntSize.iconXs, color: c.primary),
                Flexible(
                  child: Text(
                    feature.label,
                    style: context.cntText.label.copyWith(color: c.chromeText),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
