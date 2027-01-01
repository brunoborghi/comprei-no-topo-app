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
import 'package:comprei_no_topo_app/widgetbook/token_tables.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

export 'package:comprei_no_topo_app/widgetbook/token_tables.dart';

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
  final scopes = {
    'journeyDark': CntColors.journeyDark,
    'journeyLight': CntColors.journeyLight,
    'stage': CntColors.stage,
  };
  final font = File(displayFontAsset).readAsBytesSync();
  return {
    'version': '5.1.0',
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
    // Só na Travessia. Em alto contraste valem as cores do tema.
    'scope': {
      ..._each(scopes, (c) => _colors(semanticColors(c))),
      'stageGround': CntColors.stageGround.map(_color).toList(),
    },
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
    // O fundo da entrada, igual nos dois temas.
    'aurora': {
      'sky': [
        for (final (:at, :top, :horizon) in CntAurora.sky)
          {'at': _number(at), 'top': _color(top), 'horizon': _color(horizon)},
      ],
      ..._colors(auroraColors),
    },
    'typography': _typography(),
    'space': _numbers(spaceTokens),
    'radius': _numbers(radiusTokens),
    'stroke': _numbers(strokeTokens),
    'size': _numbers({
      ...sizeTokens,
      'drawerFraction': AppLayoutTokens.drawerFraction,
    }),
    'arrange': {..._numbers(arrangeTokens), 'dash': CntArrange.dash},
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
    'chart': {
      ..._each(themes, (c) {
        final chart = CntChartTheme.fromColors(c);
        return {
          ..._colors(chartColors(chart)),
          'areaTop': _number(chart.areaTop),
          'glow': _number(chart.glow),
        };
      }),
      'marks': {
        for (final MapEntry(:key, :value) in chartTokens.entries)
          key: _number(value.toDouble()),
      },
      'dash': {
        'invested': CntChartTheme.investedDash,
        'benchmark': CntChartTheme.benchmarkDash,
        'assetClass': CntChartTheme.classDash,
      },
      'pattern': {
        for (final MapEntry(:key, :value) in CntChartTheme.classPattern.entries)
          key: value.name,
      },
    },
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
