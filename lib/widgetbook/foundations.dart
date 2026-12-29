import 'package:comprei_no_topo_app/core/theme/cnt_palette.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_chart_theme.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_chart_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_icon.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_art.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_pin_marks.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/palette_math.dart';
import 'package:comprei_no_topo_app/widgetbook/token_tables.dart';
import 'package:material_ui/material_ui.dart';

/// Páginas de Fundamentos. Todos os valores vêm do tema e das classes de
/// medida, pelos mapas de `token_tables.dart`.
enum FoundationPage {
  semantic('Cores semânticas', 'Cada cor pelo papel. O número é o contraste.'),
  ramps(
    'Rampas',
    'Doze passos por matiz, no tema atual. Widgets não leem daqui.',
  ),
  data(
    'Cores de dados',
    'Classes, índices e escalas, com simulação de daltonismo.',
  ),
  type('Tipografia', 'Os 14 papéis, no tamanho da largura atual.'),
  space('Espaço', 'Escala única e medidas que mudam com a densidade.'),
  shape('Raio e traço', 'Cantos por tipo de superfície e espessuras.'),
  depth('Profundidade', 'Três níveis e a ordem das camadas.'),
  motion('Movimento', 'Toque em Repetir para ver cada duração e curva.'),
  icons('Ícones', 'Um desenho por conceito, em cinco tamanhos.'),
  brand('Marca', 'A linha e o alfinete, e onde cada marca pode aparecer.');

  const FoundationPage(this.title, this.description);
  final String title, description;
}

class Foundations extends StatelessWidget {
  const Foundations(this.page, {super.key});

  final FoundationPage page;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    return Scaffold(
      backgroundColor: context.cnt.canvas,
      body: ListView(
        padding: const EdgeInsets.all(CntSpace.x4),
        children: [
          Text(page.title, style: t.pageTitle),
          const SizedBox(height: CntSpace.x1),
          Text(page.description, style: t.label),
          for (final (title, child) in _sections(context)) ...[
            const SizedBox(height: CntSpace.x4),
            CntSectionCard(title: title, child: child),
          ],
        ],
      ),
    );
  }

  List<(String, Widget)> _sections(BuildContext context) => switch (page) {
    FoundationPage.semantic => _semantic(context),
    FoundationPage.ramps => _ramps(context),
    FoundationPage.data => _data(context),
    FoundationPage.type => _type(context),
    FoundationPage.space => _space(context),
    FoundationPage.shape => _shape(context),
    FoundationPage.depth => _depth(context),
    FoundationPage.motion => [('Durações e curvas', const _MotionDemo())],
    FoundationPage.icons => _icons(context),
    FoundationPage.brand => _brand(context),
  };
}

/// Largura de cada amostra.
const _cell = 152.0;

Widget _flow(List<Widget> children) =>
    Wrap(spacing: CntSpace.x4, runSpacing: CntSpace.x4, children: children);

String _hex(Color color) {
  final argb = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
  final alpha = color.a < 1 ? ' · ${(color.a * 100).round()}%' : '';
  return '#${argb.substring(2)}$alpha';
}

String _decimal(double value, int digits) =>
    value.toStringAsFixed(digits).replaceAll('.', ',');

String _px(double value) =>
    '${value == value.roundToDouble() ? value.toInt() : _decimal(value, 2)} px';

/// Contraste de [color] sobre [ground], os dois compostos sobre [base].
double _ratio(Color color, Color ground, Color base) {
  final fill = blend(ground.toARGB32(), base.toARGB32());
  return contrast(blend(color.toARGB32(), fill), fill);
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.color, {this.note, this.ink});

  final String name;
  final Color color;
  final String? note;

  /// Cor do "Aa" escrito sobre a amostra.
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    return SizedBox(
      width: _cell,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: CntSpace.x12,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: CntRadius.controls,
              border: Border.all(color: c.borderSubtle),
            ),
            child: ink == null
                ? null
                : Text('Aa', style: t.bodyStrong.copyWith(color: ink)),
          ),
          const SizedBox(height: CntSpace.x1),
          Text(name, style: t.labelStrong),
          Text(_hex(color), style: t.caption),
          if (note != null) Text(note!, style: t.caption),
        ],
      ),
    );
  }
}

List<(String, Widget)> _semantic(BuildContext context) {
  final c = context.cnt, colors = semanticColors(c);
  bool starts(String name, List<String> prefixes) =>
      prefixes.any(name.startsWith);
  final groups = <String, List<String>>{};
  for (final name in colors.keys) {
    final group = switch (name) {
      _ when starts(name, ['chrome', 'focusOnChrome']) => 'Moldura',
      _ when starts(name, ['text', 'onPrimary']) => 'Texto',
      _ when starts(name, ['border', 'hover', 'pressed']) =>
        'Bordas e estados de toque',
      _ when starts(name, ['primary', 'pin', 'topLevel', 'focus', 'selec']) =>
        'Ação e marca',
      _
          when starts(name, [
            'positive',
            'negative',
            'danger',
            'warning',
            'info',
          ]) =>
        'Significado',
      _ => 'Superfícies',
    };
    (groups[group] ??= []).add(name);
  }

  // O fundo de cada medida: o botão para o texto do botão, a moldura para o
  // que fica nela e o card para o resto.
  (String, Color)? ground(String name) => switch (name) {
    'textOnPrimary' => ('no botão', c.primaryButtonBg),
    'onPrimary' => ('no acento', c.primary),
    'chrome' || 'scrim' => null,
    _ when starts(name, ['chrome', 'focusOnChrome']) => (
      'na moldura',
      c.chrome,
    ),
    _ when groups['Superfícies']!.contains(name) => null,
    _ => ('no card', c.card),
  };
  // Fundos recebem o texto que fica sobre eles.
  Color? ink(String name) => switch (name) {
    'primaryButtonBg' ||
    'primaryButtonHover' ||
    'primaryButtonPressed' ||
    'dangerButtonBg' ||
    'dangerButtonHover' ||
    'dangerButtonPressed' => c.textOnPrimary,
    'chrome' || 'chromeElevated' || 'chromeActiveBg' => c.chromeText,
    'positiveSoft' => c.positive,
    'negativeSoft' => c.negative,
    'warningSoft' => c.warning,
    'infoSoft' => c.info,
    'primarySoft' || 'primarySoftHover' => c.primary,
    'scrim' => null,
    _ when groups['Superfícies']!.contains(name) => c.textPrimary,
    _ => null,
  };
  return [
    for (final MapEntry(:key, :value) in groups.entries)
      (
        key,
        _flow([
          for (final name in value)
            _Swatch(
              name,
              colors[name]!,
              ink: ink(name),
              note: switch ((ink(name), ground(name))) {
                (final text?, _) =>
                  'texto ${_decimal(_ratio(text, colors[name]!, name.startsWith('chrome') ? c.chrome : c.card), 2)}:1',
                (_, (final label, final fill)) =>
                  '$label ${_decimal(_ratio(colors[name]!, fill, c.card), 2)}:1',
                _ => null,
              },
            ),
        ]),
      ),
  ];
}

List<(String, Widget)> _ramps(BuildContext context) {
  final dark = context.cnt.isDarkPalette;
  return [
    for (final MapEntry(:key, :value) in CntPalette.ramps.entries)
      (
        key,
        _flow([
          for (final (i, color) in (dark ? value.dark : value.light).indexed)
            _Swatch('${i + 1}', color),
        ]),
      ),
  ];
}

/// Uma linha de cores como cada pessoa as vê, e a menor distância entre elas.
class _VisionRows extends StatelessWidget {
  const _VisionRows(this.colors);

  final Map<String, Color> colors;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText;
    final values = [for (final color in colors.values) color.toARGB32()];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (vision, label) in const [
          (Vision.normal, 'Visão comum'),
          (Vision.protanopia, 'Protanopia'),
          (Vision.deuteranopia, 'Deuteranopia'),
        ]) ...[
          Text(
            '$label · menor distância ${_decimal(_closest(values, vision), 3)}'
            ' (mínimo ${_decimal(vision == Vision.normal ? dataDistance : dataDistanceColorBlind, 2)})',
            style: t.caption,
          ),
          const SizedBox(height: CntSpace.x1),
          Row(
            children: [
              for (final color in values)
                Expanded(
                  child: Container(
                    height: CntSpace.x8,
                    color: Color(simulated(color, vision)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: CntSpace.x3),
        ],
      ],
    );
  }

  static double _closest(List<int> values, Vision vision) {
    var closest = double.infinity;
    for (final (i, a) in values.indexed) {
      for (final b in values.skip(i + 1)) {
        final d = distance(a, b, vision);
        if (d < closest) closest = d;
      }
    }
    return closest;
  }
}

List<(String, Widget)> _data(BuildContext context) {
  final c = context.cnt, chart = context.cntChart;
  Widget scale(List<Color> steps) => _flow([
    for (final (i, color) in steps.indexed)
      _Swatch(
        '${i + 1}',
        color,
        ink: chart.inkOn(color),
        note:
            'texto ${_decimal(_ratio(chart.inkOn(color), color, c.card), 2)}:1',
      ),
  ]);
  return [
    (
      'Classes de ativo',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _VisionRows(c.assetClass),
          _flow([
            for (final MapEntry(:key, :value) in c.assetClass.entries)
              _Swatch(
                key,
                value,
                note: 'no card ${_decimal(_ratio(value, c.card, c.card), 2)}:1',
              ),
          ]),
        ],
      ),
    ),
    (
      'Índices',
      _flow([
        for (final MapEntry(:key, :value) in c.benchmark.entries)
          _Swatch(key, value),
      ]),
    ),
    ('Escala sequencial', scale(c.sequential)),
    ('Escala divergente', scale(c.diverging)),
    ('Ganho e perda', scale(c.gainLoss)),
    (
      'Indicadores do gráfico de preço',
      _flow([
        for (final MapEntry(:key, :value) in chart.indicators.entries)
          _Swatch(key, value),
      ]),
    ),
  ];
}

const _samples = {
  'posterXl': '+38%',
  'poster': '2026',
  'posterSm': '14 meses',
  'lead': 'Aportes em todos os meses.',
  'figure': '6 meses',
  'heading': 'Primeira compra',
  'hero': 'R\$ 428.750,42',
  'display': 'Acompanhe sua carteira',
  'pageTitle': 'Visão geral',
  'sectionTitle': 'Próximos proventos',
  'kpi': 'R\$ 29.840,00',
  'kpiSm': '21,3%',
  'body': 'Sua carteira subiu mais que o CDI em 12 meses.',
  'bodyStrong': 'R\$ 1.811,11',
  'label': 'Última atualização às 14h32',
  'labelStrong': 'WEGE3',
  'caption': 'Dados com atraso de 15 minutos',
  'overline': 'TOPO',
  'command': 'Buscar ativo ou seção',
  'axis': 'jan.   fev.   mar.',
  'kbd': 'Ctrl K',
};

/// A fonte de display guarda o peso no eixo variável.
int _weight(TextStyle style) {
  for (final axis in style.fontVariations ?? const <FontVariation>[]) {
    if (axis.axis == 'wght') return axis.value.round();
  }
  return style.fontWeight?.value ?? 400;
}

List<(String, Widget)> _type(BuildContext context) {
  final t = context.cntText;
  return [
    for (final MapEntry(key: name, value: style) in textRoles(t).entries)
      (
        name,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_samples[name] ?? name, style: style),
            const SizedBox(height: CntSpace.x2),
            Text(
              '${style.fontFamily?.split('/').last} · ${_px(style.fontSize!)}'
              ' · peso ${_weight(style)}'
              ' · linha ${_decimal(style.height ?? 1, 2)}'
              ' · espaço ${_decimal(style.letterSpacing ?? 0, 2)}',
              style: t.caption,
            ),
          ],
        ),
      ),
  ];
}

/// Nome, valor e uma barra com a medida real, cortada na largura da linha.
Widget _bar(BuildContext context, String name, double value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: CntSpace.x1_5),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$name · ${_px(value)}', style: context.cntText.label),
      const SizedBox(height: CntSpace.x1),
      Container(width: value, height: CntSpace.x2, color: context.cnt.primary),
    ],
  ),
);

Widget _bars(BuildContext context, Map<String, double> values) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    for (final MapEntry(:key, :value) in values.entries)
      _bar(context, key, value),
  ],
);

List<(String, Widget)> _space(BuildContext context) => [
  ('Escala', _bars(context, spaceTokens)),
  for (final d in const [CntDensity(), CntDensity(compact: true)])
    (
      d.compact ? 'Densidade compacta' : 'Densidade confortável',
      _bars(context, {
        'Intervalo da lista': d.listGap,
        'Interior do card': d.cardPadding,
        'Entre seções': d.sectionGap,
        'Entre título e conteúdo': d.titleGap,
        'Entre rótulo e valor': d.labelGap,
        'Altura do controle': d.controlHeight,
        'Altura mínima da linha': d.rowMinHeight,
      }),
    ),
  ('Tamanhos', _bars(context, sizeTokens)),
];

List<(String, Widget)> _shape(BuildContext context) {
  final c = context.cnt, t = context.cntText;
  return [
    (
      'Raio',
      _flow([
        for (final MapEntry(:key, :value) in radiusTokens.entries)
          Container(
            width: _cell,
            height: CntSpace.x16,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.primarySoft,
              border: Border.all(color: c.primary),
              borderRadius: CntRadius.all(value),
            ),
            child: Text('$key · ${_px(value)}', style: t.label),
          ),
      ]),
    ),
    (
      'Traço',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final MapEntry(:key, :value) in strokeTokens.entries) ...[
            Text('$key · ${_px(value)}', style: t.label),
            const SizedBox(height: CntSpace.x1),
            Container(height: value, color: c.textPrimary),
            const SizedBox(height: CntSpace.x3),
          ],
        ],
      ),
    ),
    (
      'Opacidade',
      _flow([
        for (final MapEntry(:key, :value) in opacityTokens.entries)
          SizedBox(
            width: _cell,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Opacity(
                  opacity: value,
                  child: Container(height: CntSpace.x8, color: c.primary),
                ),
                Text('$key · ${_decimal(value, 2)}', style: t.label),
              ],
            ),
          ),
      ]),
    ),
    (
      'Traço e padrão de cada classe no gráfico',
      _flow([
        for (final MapEntry(:key, :value) in CntChartTheme.classPattern.entries)
          SizedBox(
            width: _cell,
            child: CustomPaint(
              painter: _ClassMark(
                c.assetClassColor(key),
                context.cntChart.inkOn(c.assetClassColor(key)),
                value,
                CntChartTheme.classDash[key],
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: CntSpace.x12),
                child: Text(key, style: t.label),
              ),
            ),
          ),
      ]),
    ),
  ];
}

/// Uma linha e uma barra com o segundo sinal da classe.
class _ClassMark extends CustomPainter {
  const _ClassMark(this.color, this.ink, this.pattern, this.dash);
  final Color color, ink;
  final CntAreaPattern pattern;
  final List<int>? dash;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = color;
    for (final (from, to) in dashSpans(size.width, dash)) {
      canvas.drawRect(
        Rect.fromLTRB(from, CntSpace.x1, to, CntSpace.x1 + CntStroke.focus),
        fill,
      );
    }
    final bar = CntRadius.tags.toRRect(
      Rect.fromLTWH(0, CntSpace.x3, size.width, CntSpace.x8),
    );
    canvas.drawRRect(bar, fill);
    paintAreaPattern(canvas, bar, pattern, ink);
  }

  @override
  bool shouldRepaint(_ClassMark old) =>
      old.color != color || old.pattern != pattern || old.ink != ink;
}

List<(String, Widget)> _depth(BuildContext context) {
  final c = context.cnt, t = context.cntText;
  return [
    (
      'Elevação',
      Padding(
        padding: const EdgeInsets.all(CntSpace.x6),
        child: Wrap(
          spacing: CntSpace.x12,
          runSpacing: CntSpace.x12,
          children: [
            for (final (level, use) in const [
              (CntElevation.flat, 'Card, seção e tabela'),
              (CntElevation.raised, 'Menu, tooltip e aviso'),
              (CntElevation.floating, 'Painel, diálogo e folha'),
            ])
              Container(
                width: 200,
                padding: const EdgeInsets.all(CntSpace.x4),
                decoration: level.decoration(c, CntRadius.cards),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(level.name, style: t.bodyStrong),
                    Text(use, style: t.label),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
    (
      'Ordem das camadas',
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final MapEntry(:key, :value) in layerTokens.entries)
            Text('$value · $key', style: t.label),
        ],
      ),
    ),
  ];
}

List<(String, Widget)> _icons(BuildContext context) {
  final t = context.cntText;
  Widget sample(Widget icon, String label) => SizedBox(
    width: _cell,
    child: Row(
      spacing: CntSpace.x2,
      children: [
        icon,
        Expanded(child: Text(label, style: t.label)),
      ],
    ),
  );
  return [
    (
      'Tamanhos',
      _flow([
        for (final size in CntIconSize.values)
          sample(
            CntIcon(CntIcons.search, size: size),
            '${size.name} · ${_px(size.pixels)}',
          ),
      ]),
    ),
    (
      'Vocabulário',
      _flow([
        for (final MapEntry(:key, :value) in CntIcons.all.entries)
          sample(CntIcon(value), key),
      ]),
    ),
  ];
}

List<(String, Widget)> _brand(BuildContext context) {
  final t = context.cntText;
  Widget rule(Widget mark, String title, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: CntSpace.x2),
    child: Row(
      spacing: CntSpace.x4,
      children: [
        SizedBox(
          width: CntSpace.x12,
          child: Center(child: mark),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: t.bodyStrong),
              Text(text, style: t.label),
            ],
          ),
        ),
      ],
    ),
  );
  return [
    (
      'Marcas',
      Column(
        children: [
          rule(
            const CntBrandMark(size: CntSize.logoLg),
            'Logotipo',
            'Travessia: a linha, o alfinete da compra e o topo antigo. '
                'Sem fundo próprio e sem gradiente.',
          ),
          rule(
            const CntPin(),
            'Alfinete',
            'Compra perto da máxima, num gráfico ou na ilustração.',
          ),
          rule(
            const CntPin(nearTop: false),
            'Alfinete neutro',
            'As demais compras, na cor do texto.',
          ),
          rule(
            const CntEndDot(),
            'Ponto de chegada',
            'Fim da série principal, chegada da projeção e preço do momento.',
          ),
        ],
      ),
    ),
    (
      'Logotipo por tamanho',
      _flow([
        for (final (size, use) in const [
          (CntSize.iconSm, 'Micro, abaixo de 22: aba do navegador'),
          (CntSize.logoSm, 'Pequeno, de 22 a 29: cabeçalho e cartão'),
          (CntSpace.x12, 'Padrão, de 30 a 119: ganha o topo antigo'),
          (CntSpace.x16 * 2, 'Vitrine, de 120 em diante: ganha o vale'),
        ])
          SizedBox(
            width: CntPinArtSize.section.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x1,
              children: [
                CntBrandMark(size: size),
                Text(use, style: t.label),
              ],
            ),
          ),
      ]),
    ),
    (
      'Recortes da ilustração',
      _flow([
        for (final (scene, use) in const [
          (CntPinScene.inicio, 'Primeiro uso'),
          (CntPinScene.queda, 'Falha'),
          (CntPinScene.paciencia, 'Nada encontrado ou em espera'),
          (CntPinScene.novoTopo, 'Sucesso e conclusão'),
        ])
          SizedBox(
            width: CntPinArtSize.section.width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CntSpace.x1,
              children: [
                CntPinArt(scene),
                Text(scene.name, style: t.bodyStrong),
                Text(use, style: t.label),
              ],
            ),
          ),
      ]),
    ),
    (
      'Onde não usar',
      Text(
        'Card, menu, título e navegação não levam alfinete. A arte nunca fica '
        'atrás de número ou tabela.',
        style: t.body,
      ),
    ),
  ];
}

class _MotionDemo extends StatefulWidget {
  const _MotionDemo();

  @override
  State<_MotionDemo> createState() => _MotionDemoState();
}

class _MotionDemoState extends State<_MotionDemo> {
  bool _end = false;

  @override
  Widget build(BuildContext context) {
    final t = context.cntText, c = context.cnt;
    final still = MediaQuery.disableAnimationsOf(context);
    Widget run(String name, Duration duration, Curve curve) => Padding(
      padding: const EdgeInsets.symmetric(vertical: CntSpace.x2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('$name · ${duration.inMilliseconds} ms', style: t.label),
          const SizedBox(height: CntSpace.x1),
          AnimatedAlign(
            duration: still ? Duration.zero : duration,
            curve: curve,
            alignment: _end ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: CntSize.iconXl,
              height: CntSize.iconXl,
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: CntRadius.tags,
              ),
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () => setState(() => _end = !_end),
            child: const Text('Repetir'),
          ),
        ),
        if (still)
          Text('Movimento reduzido: tudo muda na hora.', style: t.label),
        for (final MapEntry(:key, :value) in durationTokens.entries)
          run(key, value, CntMotion.standard),
        for (final MapEntry(:key, :value) in curveTokens.entries)
          run(
            '$key (${[value.a, value.b, value.c, value.d].map((v) => _decimal(v, 2)).join('; ')})',
            CntMotion.regular.ripple,
            value,
          ),
      ],
    );
  }
}
