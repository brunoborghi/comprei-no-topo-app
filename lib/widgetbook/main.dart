import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_analytical_charts.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_primitives.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  await CatalogScope.ensureReady();
  runApp(const CatalogApp());
}

class CatalogApp extends StatelessWidget {
  const CatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      directories: catalogDirectories,
      addons: [
        ViewportAddon(const [
          ViewportData(
            name: 'Mobile 390',
            width: 390,
            height: 844,
            pixelRatio: 1,
            platform: TargetPlatform.android,
          ),
          ViewportData(
            name: 'Desktop 1200',
            width: 1200,
            height: 900,
            pixelRatio: 1,
            platform: TargetPlatform.windows,
          ),
        ]),
        ThemeAddon<String>(
          initialTheme: const WidgetbookTheme(
            name: 'Grafite sóbrio',
            data: 'dark',
          ),
          themes: const [
            WidgetbookTheme(name: 'Grafite sóbrio', data: 'dark'),
            WidgetbookTheme(name: 'Papel quente', data: 'light'),
            WidgetbookTheme(name: 'Grafite alto contraste', data: 'dark-hc'),
            WidgetbookTheme(name: 'Papel alto contraste', data: 'light-hc'),
          ],
          themeBuilder: (context, theme, child) {
            final highContrast = theme.endsWith('-hc');
            final data = theme.startsWith('light')
                ? CntTheme.light(highContrast: highContrast)
                : CntTheme.dark(highContrast: highContrast);
            return Theme(data: data, child: child);
          },
        ),
        TextScaleAddon(min: 1, max: 2, divisions: 4, initialScale: 1),
        // ignore: experimental_member_use
        SemanticsAddon(),
      ],
    );
  }
}

Widget _scoped(
  Widget child, {
  bool masked = false,
  bool compact = false,
  bool highContrast = false,
  double textScale = 1,
}) {
  return CatalogScope(
    masked: masked,
    compact: compact,
    highContrast: highContrast,
    textScale: textScale,
    child: child,
  );
}

List<WidgetbookNode> get catalogDirectories => [
  WidgetbookFolder(
    name: 'Foundations',
    children: [
      WidgetbookUseCase(
        name: 'Tokens e tipografia',
        builder: (context) => _scoped(const CatalogFoundations()),
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Primitives',
    children: [
      WidgetbookUseCase(
        name: 'Cards, logos e pager',
        builder: (context) => _scoped(const CatalogPrimitives()),
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Patterns',
    children: [
      WidgetbookUseCase(
        name: 'Lista paginada',
        builder: (context) => _scoped(const CatalogPrimitives()),
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Charts',
    children: [
      WidgetbookUseCase(
        name: 'Patrimônio e alocação',
        builder: (context) => _scoped(const CatalogCharts()),
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Shell',
    children: [
      WidgetbookUseCase(
        name: 'Chrome e conteúdo',
        builder: (context) =>
            _scoped(const CatalogShellPreview(body: CatalogFoundations())),
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Overlays',
    children: [
      WidgetbookUseCase(
        name: 'Drawer de conteúdo',
        builder: (context) => _scoped(const CatalogOverlayPreview()),
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Sections',
    children: [
      for (final section in _sections)
        WidgetbookFolder(
          name: section.$1,
          children: [
            WidgetbookUseCase(
              name: 'Populado',
              builder: (context) => CatalogSectionCanvas(
                title: section.$1,
                subtitle: section.$2,
                state: CatalogSectionState.populated,
                chart: section.$3,
              ),
            ),
            WidgetbookUseCase(
              name: 'Vazio',
              builder: (context) => CatalogSectionCanvas(
                title: section.$1,
                subtitle: section.$2,
                state: CatalogSectionState.empty,
              ),
            ),
            WidgetbookUseCase(
              name: 'Privacidade',
              builder: (context) => CatalogSectionCanvas(
                title: section.$1,
                subtitle: section.$2,
                state: CatalogSectionState.privacy,
                chart: section.$3,
              ),
            ),
          ],
        ),
    ],
  ),
  WidgetbookFolder(
    name: 'Login',
    children: [
      WidgetbookUseCase(
        name: 'Gate Google',
        builder: (context) => _scoped(const CatalogLoginPreview()),
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Admin',
    children: [
      WidgetbookUseCase(
        name: 'Populado',
        builder: (context) => const CatalogAdminPreview(),
      ),
      WidgetbookUseCase(
        name: 'Vazio',
        builder: (context) =>
            const CatalogAdminPreview(state: CatalogSectionState.empty),
      ),
      WidgetbookUseCase(
        name: 'Privacidade',
        builder: (context) =>
            const CatalogAdminPreview(state: CatalogSectionState.privacy),
      ),
    ],
  ),
  WidgetbookFolder(
    name: 'Accessibility',
    children: [
      WidgetbookUseCase(
        name: 'Alto contraste',
        builder: (context) =>
            _scoped(const CatalogFoundations(), highContrast: true),
      ),
      WidgetbookUseCase(
        name: 'Densidade compacta',
        builder: (context) => _scoped(const CatalogPrimitives(), compact: true),
      ),
      WidgetbookUseCase(
        name: 'Texto 200%',
        builder: (context) => _scoped(
          const CatalogShellPreview(body: CatalogFoundations()),
          textScale: 2,
        ),
      ),
      WidgetbookUseCase(
        name: 'Chrome claro 390',
        builder: (context) => Theme(
          data: CntTheme.light(),
          child: _scoped(const CatalogShellPreview(body: CatalogFoundations())),
        ),
      ),
      WidgetbookUseCase(
        name: 'Chrome claro 1200',
        builder: (context) => Theme(
          data: CntTheme.light(),
          child: _scoped(const CatalogShellPreview(body: CatalogFoundations())),
        ),
      ),
    ],
  ),
];

final _sections = <(String, String, Widget?)>[
  (
    'Visão Geral',
    'KPIs, patrimônio e alocação fictícios',
    CntSectionCard(
      title: 'Evolução',
      child: CntWealthEvolutionChart(data: catalogWealth, isMasked: false),
    ),
  ),
  ('Meus Ativos', 'Posições e logos em monograma', null),
  ('Proventos e Extrato', 'Agenda e pagadores fictícios', null),
  ('Risco e Metas', 'Sharpe, volatilidade e Cerrado fictícios', null),
  ('Mercado ao Vivo', 'Cotações e busca com fixtures', null),
  ('Notícias', 'Feed, Focus e calendário fictícios', null),
  ('Explorar Ativos', 'Screener e comparador fictícios', null),
  (
    'Simulador FIRE',
    'Projeção de independência com dados fictícios',
    CntSectionCard(
      title: 'Projeção',
      child: CntFireProjectionChart(
        data: const [
          FireChartPoint(
            yearLabel: '2026',
            baseBrl: 428750,
            conservativeBrl: 390000,
            optimisticBrl: 470000,
          ),
          FireChartPoint(
            yearLabel: '2030',
            baseBrl: 890000,
            conservativeBrl: 760000,
            optimisticBrl: 1020000,
          ),
          FireChartPoint(
            yearLabel: '2035',
            baseBrl: 1620000,
            conservativeBrl: 1310000,
            optimisticBrl: 1980000,
          ),
        ],
        fireTargetBrl: 1800000,
        isMasked: false,
        showScenarios: true,
      ),
    ),
  ),
  ('Imposto de Renda', 'DARF, isenções e compensações fictícias', null),
];
