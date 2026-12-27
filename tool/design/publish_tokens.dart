/// Publica `openspec/contracts/design-tokens.json` a partir do tema
/// (`tokens.md` 13 da mudança `ds-cume`). O tema usa `Color`, que depende do
/// motor do Flutter: por isso o comando é `flutter test`, e não `dart run`.
///
///     flutter test tool/design/publish_tokens.dart
///
/// `test/core/theme/design_tokens_publication_test.dart` falha quando o arquivo
/// e o tema divergem.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:comprei_no_topo_app/core/theme/app_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_palette.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const tokensPath = 'openspec/contracts/design-tokens.json';
const displayFontAsset = 'assets/fonts/BricolageGrotesque-Variable.ttf';

void main() {
  test('publica $tokensPath', () {
    File(tokensPath).writeAsStringSync(encodeTokens(designTokens()));
  });
}

/// O contrato visual completo, montado das classes de tema.
Map<String, Object> designTokens() {
  final themes = {
    'dark': CntColors.dark,
    'light': CntColors.light,
    'darkHighContrast': CntColors.darkHighContrast,
    'lightHighContrast': CntColors.lightHighContrast,
  };
  // O alto contraste não troca as cores de dado, só as dos indicadores.
  final base = {'dark': CntColors.dark, 'light': CntColors.light};
  final font = File(displayFontAsset).readAsBytesSync();
  return {
    'version': '4.0.0',
    'identity': {
      'name': 'Cume',
      'displayFamily': 'Bricolage Grotesque',
      'displayAsset': displayFontAsset,
      'displayBytes': font.length,
      'displayAxes': fontAxes(font),
      'displayMinPx': 16,
      'textFamily': CntTheme.sansFontFamily,
      'monoFamily': CntTheme.monoFontFamily,
      'monoUsagePolicy': 'kbd-and-tradingview-axis-only',
    },
    'palette': {
      for (final MapEntry(:key, :value) in CntPalette.ramps.entries)
        key: {
          'dark': value.dark.map(_color).toList(),
          'light': value.light.map(_color).toList(),
        },
    },
    'color': _each(themes, (c) => _colors(semanticColors(c))),
    'data': {
      'assetClass': _each(base, (c) => _colors(c.assetClass)),
      'benchmark': _each(base, (c) => _colors(c.benchmark)),
      'sequential': _each(base, (c) => c.sequential.map(_color).toList()),
      'diverging': _each(base, (c) => c.diverging.map(_color).toList()),
      'gainLoss': _each(base, (c) => c.gainLoss.map(_color).toList()),
      'indicators': _each(
        themes,
        (c) => _colors(CntChartTheme.fromColors(c).indicators),
      ),
    },
    'typography': _typography(),
    'space': _numbers(spaceTokens),
    'radius': _numbers(radiusTokens),
    'stroke': _numbers(strokeTokens),
    'size': _numbers({
      ...sizeTokens,
      'drawerFraction': AppLayoutTokens.drawerFraction,
    }),
    'breakpoint': {
      for (final item in CntBreakpoint.values) item.name: _number(item.min),
    },
    'elevation': {
      for (final level in CntElevation.values)
        level.name: _each(
          base,
          (c) => {
            'surface': _color(level.surface(c)),
            'border': _color(level.side(c).color),
            'shadows': [
              for (final shadow in level.shadows(c))
                {
                  'x': _number(shadow.offset.dx),
                  'y': _number(shadow.offset.dy),
                  'blur': _number(shadow.blurRadius),
                  'spread': _number(shadow.spreadRadius),
                  'color': _color(shadow.color),
                },
            ],
          },
        ),
      'layer': layerTokens,
    },
    'motion': {
      'duration': {
        for (final MapEntry(:key, :value) in durationTokens.entries)
          key: value.inMilliseconds,
      },
      'curve': {
        for (final MapEntry(:key, :value) in curveTokens.entries)
          key: [value.a, value.b, value.c, value.d].map(_number).toList(),
      },
    },
    'opacity': _numbers(opacityTokens),
    'chart': _each(themes, (c) {
      final chart = CntChartTheme.fromColors(c);
      return _colors({'ink': chart.ink, 'oppositeInk': chart.oppositeInk});
    }),
    'density': {
      'comfortable': _density(const CntDensity()),
      'compact': _density(const CntDensity(compact: true)),
    },
  };
}

/// JSON com recuo de dois espaços e listas de valores simples numa linha só.
String encodeTokens(Map<String, Object> tokens) {
  final text = const JsonEncoder.withIndent('  ').convert(tokens);
  return '${text.replaceAllMapped(RegExp(r'\[\s+([^\[\]{}]*?)\s+\]'), (m) => '[${m[1]!.replaceAll(RegExp(r'\n\s+'), ' ')}]')}\n';
}

// As listas abaixo repetem os nomes das classes porque o Flutter não tem
// reflexão. O teste de publicação confere que nenhum nome ficou de fora.

Map<String, Color> semanticColors(CntColors c) => {
  'canvas': c.canvas,
  'surface': c.surface,
  'card': c.card,
  'elevated': c.elevated,
  'overlay': c.overlay,
  'fieldWell': c.fieldWell,
  'scrim': c.scrim,
  'chrome': c.chrome,
  'chromeText': c.chromeText,
  'chromeMuted': c.chromeMuted,
  'chromeFaint': c.chromeFaint,
  'chromeElevated': c.chromeElevated,
  'chromeBorder': c.chromeBorder,
  'chromeActiveBg': c.chromeActiveBg,
  'chromeActiveBar': c.chromeActiveBar,
  'textPrimary': c.textPrimary,
  'textSecondary': c.textSecondary,
  'textTertiary': c.textTertiary,
  'textDisabled': c.textDisabled,
  'textOnPrimary': c.textOnPrimary,
  'onPrimary': c.onPrimary,
  'borderFaint': c.borderFaint,
  'borderSubtle': c.borderSubtle,
  'borderStrong': c.borderStrong,
  'borderControl': c.borderControl,
  'hover': c.hover,
  'pressed': c.pressed,
  'primary': c.primary,
  'primaryHover': c.primaryHover,
  'primaryButtonBg': c.primaryButtonBg,
  'primaryButtonHover': c.primaryButtonHover,
  'primaryButtonPressed': c.primaryButtonPressed,
  'primarySoft': c.primarySoft,
  'primarySoftHover': c.primarySoftHover,
  'primaryBorder': c.primaryBorder,
  'pin': c.pin,
  'pinHalo': c.pinHalo,
  'topLevel': c.topLevel,
  'positive': c.positive,
  'positiveSoft': c.positiveSoft,
  'negative': c.negative,
  'negativeSoft': c.negativeSoft,
  'dangerButtonBg': c.dangerButtonBg,
  'dangerButtonHover': c.dangerButtonHover,
  'dangerButtonPressed': c.dangerButtonPressed,
  'warning': c.warning,
  'warningSoft': c.warningSoft,
  'info': c.info,
  'infoSoft': c.infoSoft,
  'focus': c.focus,
  'focusOnChrome': c.focusOnChrome,
  'selection': c.selection,
};

Map<String, TextStyle> textRoles(CntTextStyles t) => {
  'hero': t.hero,
  'display': t.display,
  'pageTitle': t.pageTitle,
  'sectionTitle': t.sectionTitle,
  'kpi': t.kpi,
  'kpiSm': t.kpiSm,
  'body': t.body,
  'bodyStrong': t.bodyStrong,
  'label': t.label,
  'labelStrong': t.labelStrong,
  'caption': t.caption,
  'overline': t.overline,
  'axis': t.axis,
  'kbd': t.kbd,
};

const spaceTokens = {
  'x0_5': CntSpace.x0_5,
  'x1': CntSpace.x1,
  'x1_5': CntSpace.x1_5,
  'x2': CntSpace.x2,
  'x3': CntSpace.x3,
  'x4': CntSpace.x4,
  'x5': CntSpace.x5,
  'x6': CntSpace.x6,
  'x8': CntSpace.x8,
  'x10': CntSpace.x10,
  'x12': CntSpace.x12,
  'x16': CntSpace.x16,
};

const radiusTokens = {
  'tag': CntRadius.tag,
  'control': CntRadius.control,
  'panel': CntRadius.panel,
  'card': CntRadius.card,
  'overlay': CntRadius.overlay,
  'pill': CntRadius.pill,
};

const strokeTokens = {
  'hairline': CntStroke.hairline,
  'emphasis': CntStroke.emphasis,
  'focus': CntStroke.focus,
  'icon': CntStroke.icon,
  'iconActive': CntStroke.iconActive,
  'focusOffset': CntStroke.focusOffset,
};

const sizeTokens = {
  'touch': CntSize.touch,
  'controlSm': CntSize.controlSm,
  'controlMd': CntSize.controlMd,
  'controlLg': CntSize.controlLg,
  'iconXs': CntSize.iconXs,
  'iconSm': CntSize.iconSm,
  'iconMd': CntSize.iconMd,
  'iconLg': CntSize.iconLg,
  'iconXl': CntSize.iconXl,
  'logoSm': CntSize.logoSm,
  'logoMd': CntSize.logoMd,
  'logoLg': CntSize.logoLg,
  'avatarSm': CntSize.avatarSm,
  'avatarMd': CntSize.avatarMd,
  'dot': CntSize.dot,
  'pin': CntSize.pin,
  'pinHalo': CntSize.pinHalo,
  'endDot': CntSize.endDot,
  'progress': CntSize.progress,
  'sidebar': CntSize.sidebar,
  'sidebarRail': CntSize.sidebarRail,
  'header': CntSize.header,
  'headerMobile': CntSize.headerMobile,
  'bottomBar': CntSize.bottomBar,
  'drawerMin': CntSize.drawerMin,
  'drawerMax': CntSize.drawerMax,
  'dialog': CntSize.dialog,
  'dialogWide': CntSize.dialogWide,
  'contentMax': CntSize.contentMax,
  'readingMax': CntSize.readingMax,
};

const layerTokens = {
  'content': CntLayer.content,
  'stickyHeader': CntLayer.stickyHeader,
  'chrome': CntLayer.chrome,
  'menu': CntLayer.menu,
  'drawer': CntLayer.drawer,
  'dialog': CntLayer.dialog,
  'toast': CntLayer.toast,
  'topProgress': CntLayer.topProgress,
};

const opacityTokens = {
  'disabled': CntOpacity.disabled,
  'dimmed': CntOpacity.dimmed,
  'hatch': CntOpacity.hatch,
  'areaTop': CntOpacity.areaTop,
  'areaTopLight': CntOpacity.areaTopLight,
  'glow': CntOpacity.glow,
};

final durationTokens = {
  'instant': CntMotion.regular.instant,
  'fast': CntMotion.regular.fast,
  'base': CntMotion.regular.base,
  'slow': CntMotion.regular.slow,
  'deliberate': CntMotion.regular.deliberate,
  'ripple': CntMotion.regular.ripple,
  'story': CntMotion.regular.story,
  'skeleton': CntMotion.regular.skeleton,
  'debounce': CntMotion.debounce,
  'tooltipWait': CntMotion.tooltipWait,
};

final curveTokens = {
  'standard': CntMotion.standard as Cubic,
  'enter': CntMotion.enter as Cubic,
  'exit': CntMotion.exit as Cubic,
  'expressive': CntMotion.expressive as Cubic,
};

/// `size` vale a partir de 768 px e `sizeCompact`, abaixo. A entreletra é em
/// `em`. `opsz` acompanha sempre o corpo; o publicado é o do computador.
Map<String, Object> _typography() {
  final desktop = textRoles(CntTextStyles.fromColors(CntColors.dark));
  final mobile = textRoles(
    CntTextStyles.fromColors(CntColors.dark, isMobile: true),
  );
  return {
    for (final MapEntry(:key, value: style) in desktop.entries)
      key: () {
        final axes = {
          for (final axis in style.fontVariations ?? const <FontVariation>[])
            axis.axis: _number(axis.value),
        };
        return {
          'family': style.fontFamily == CntTheme.displayFontFamily
              ? 'Bricolage Grotesque'
              : style.fontFamily!,
          'size': _number(style.fontSize!),
          'sizeCompact': _number(mobile[key]!.fontSize!),
          'weight': axes.remove('wght') ?? style.fontWeight!.value,
          'lineHeight': _number(style.height!),
          'letterSpacing': _number(style.letterSpacing! / style.fontSize!),
          'variations': axes,
        };
      }(),
  };
}

Map<String, num> _density(CntDensity d) => _numbers({
  'cardPadding': d.cardPadding,
  'sectionGap': d.sectionGap,
  'titleGap': d.titleGap,
  'labelGap': d.labelGap,
  'rowMinHeight': d.rowMinHeight,
  'listGap': d.listGap,
  'controlHeight': d.controlHeight,
});

/// Faixa de cada eixo variável, lida da tabela `fvar` do arquivo embarcado.
Map<String, List<num>> fontAxes(Uint8List font) {
  final data = ByteData.sublistView(font);
  String tag(int at) => ascii.decode(font.sublist(at, at + 4));
  double fixed(int at) => data.getInt32(at) / 65536;
  for (var i = 0; i < data.getUint16(4); i++) {
    final record = 12 + i * 16;
    if (tag(record) != 'fvar') continue;
    final table = data.getUint32(record + 8);
    final first = table + data.getUint16(table + 4);
    final count = data.getUint16(table + 8);
    final size = data.getUint16(table + 10);
    return {
      for (var axis = first; axis < first + count * size; axis += size)
        tag(axis): [_number(fixed(axis + 4)), _number(fixed(axis + 12))],
    };
  }
  throw const FormatException('A fonte de display não é variável');
}

Map<String, Object> _each(
  Map<String, CntColors> themes,
  Object Function(CntColors) build,
) => {for (final MapEntry(:key, :value) in themes.entries) key: build(value)};

Map<String, String> _colors(Map<String, Color> colors) => {
  for (final MapEntry(:key, :value) in colors.entries) key: _color(value),
};

/// `#RRGGBB`, ou `rgba()` quando há transparência.
String _color(Color color) {
  final argb = color.toARGB32();
  if (color.a == 1) {
    final hex = (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '#${hex.toUpperCase()}';
  }
  final rgb = [argb >> 16 & 0xFF, argb >> 8 & 0xFF, argb & 0xFF].join(', ');
  return 'rgba($rgb, ${_number(color.a)})';
}

Map<String, num> _numbers(Map<String, double> values) => {
  for (final MapEntry(:key, :value) in values.entries) key: _number(value),
};

/// Sem ruído de ponto flutuante e sem `.0`.
num _number(double value) {
  final rounded = double.parse(value.toStringAsFixed(4));
  return rounded == rounded.roundToDouble() ? rounded.round() : rounded;
}
