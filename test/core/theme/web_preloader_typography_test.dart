import 'dart:io';

import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../tool/design/publish_tokens.dart' hide main;

/// `web/index.html` escreve a abertura antes de o app existir, com números
/// próprios. Aqui eles são comparados com os papéis do tema que
/// `CntStartupLoader` usa logo depois.
void main() {
  final html = File('web/index.html').readAsStringSync();
  final css = html
      .substring(html.indexOf('<style>') + 7, html.indexOf('</style>'))
      .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '');

  Map<String, String> declarations(String body) => {
    for (final line in body.split(';'))
      if (line.split(':') case [final name, final value])
        name.trim(): value.trim(),
  };

  /// As regras de [selector] em [source], sem as de seletores maiores.
  Map<String, String> rule(String source, String selector) => {
    for (final match in RegExp(
      '(?:^|[{}])\\s*${RegExp.escape(selector)}\\s*\\{([^}]*)\\}',
    ).allMatches(source))
      ...declarations(match[1]!),
  };

  final compactAt = css.indexOf('@media (width < 768px)');
  final compactEnd = css.indexOf(RegExp(r'\}\s*\}'), compactAt);
  final compact = css.substring(css.indexOf('{', compactAt), compactEnd + 1);
  final wide = css.replaceRange(compactAt, compactEnd + 1, '');

  double px(String value) => double.parse(value.replaceFirst('px', ''));
  double em(String value) => double.parse(value.replaceFirst('em', ''));

  for (final (isMobile, name) in [(false, 'computador'), (true, 'celular')]) {
    final text = CntTextStyles.fromColors(CntColors.dark, isMobile: isMobile);
    for (final (selector, role, style, family) in [
      ('.cnt-wordmark', 'pageTitle', text.pageTitle, 'Bricolage Grotesque'),
      ('.cnt-status', 'label', text.label, CntTheme.sansFontFamily),
    ]) {
      test('$selector tem as medidas de $role no $name', () {
        final web = {
          ...rule(wide, selector),
          if (isMobile) ...rule(compact, selector),
        };
        final axes = {
          for (final axis in style.fontVariations ?? const <FontVariation>[])
            axis.axis: axis.value,
        };
        expect(web['font-family'], startsWith('"$family"'));
        expect(px(web['font-size']!), style.fontSize);
        expect(double.parse(web['line-height']!), style.height);
        expect(
          em(web['letter-spacing']!) * style.fontSize!,
          closeTo(style.letterSpacing!, 1e-9),
        );
        expect(
          double.parse(web['font-weight']!),
          axes['wght'] ?? style.fontWeight!.value,
        );
        expect({
          for (final axis in RegExp(
            r'"(\w+)" ([\d.]+)',
          ).allMatches(web['font-variation-settings'] ?? ''))
            axis[1]!: double.parse(axis[2]!),
        }, axes);
      });
    }
  }

  test('as fontes vêm dos arquivos do app, com preload e sem troca', () {
    final faces = [
      for (final match in RegExp(r'@font-face\s*\{([^}]*)\}').allMatches(css))
        declarations(match[1]!),
    ];
    expect(faces.map((face) => face['font-family']), [
      '"Bricolage Grotesque"',
      '"${CntTheme.sansFontFamily}"',
    ]);
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final face in faces) {
      final url = RegExp(r'url\("([^"]+)"\)').firstMatch(face['src']!)![1]!;
      // O build serve cada recurso do pubspec sob `assets/`.
      final asset = url.replaceFirst('assets/', '');
      expect(pubspec, contains('- asset: $asset'));
      expect(File(asset).existsSync(), isTrue, reason: asset);
      expect(
        html,
        contains(
          '<link rel="preload" as="font" type="font/ttf" crossorigin href="$url">',
        ),
      );
      expect(face['font-display'], 'block');
    }
    final axes = fontAxes(File(displayFontAsset).readAsBytesSync());
    expect(faces.first['font-weight'], axes['wght']!.join(' '));
    expect(
      faces.first['font-stretch'],
      axes['wdth']!.map((v) => '$v%').join(' '),
    );
    expect(faces.last['src'], contains('IBMPlexSans-Medium.ttf'));
    expect(faces.last['font-weight'], '500');
  });
}
