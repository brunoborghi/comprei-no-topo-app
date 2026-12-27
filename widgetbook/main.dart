import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';

import 'package:comprei_no_topo_app/widgetbook/loading_page_preview.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import 'package:comprei_no_topo_app/widgetbook/analysis_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/management_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/chart_gallery.dart';
import 'package:comprei_no_topo_app/widgetbook/component_library.dart';
import 'package:comprei_no_topo_app/widgetbook/skeleton_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/design_system_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/direcao_cume.dart';

import 'package:comprei_no_topo_app/shared/portfolio/portfolio_filters.dart';

import 'package:comprei_no_topo_app/widgetbook/portfolio_filter_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/portfolio_journey_preview.dart';

import 'package:comprei_no_topo_app/widgetbook/explore_pilot.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const CatalogApp());
}

class CatalogApp extends StatelessWidget {
  const CatalogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Widgetbook.material(
      // Widgetbook uses SDK Material, while the product uses material_ui.
      // Supply the matching localizations and overlay for fields and menus.
      appBuilder: (_, child) => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Material(child: child),
      ),
      initialRoute: const bool.fromEnvironment('CATALOG_LEGACY')
          ? '/'
          : '/?path=01-fundamentos%2Fcores-e-superf%C3%ADcies%2Fexemplo',
      directories: catalogDirectories,
      addons: [
        ViewportAddon([
          const ViewportData(
            name: 'Mobile 320',
            width: 320,
            height: 640,
            pixelRatio: 1,
            platform: TargetPlatform.android,
          ),
          const ViewportData(
            name: 'Desktop 1440',
            width: 1440,
            height: 960,
            pixelRatio: 1,
            platform: TargetPlatform.windows,
          ),
          const ViewportData(
            name: 'Mobile 390',
            width: 390,
            height: 844,
            pixelRatio: 1,
            platform: TargetPlatform.android,
          ),
          const ViewportData(
            name: 'Desktop 1200',
            width: 1200,
            height: 900,
            pixelRatio: 1,
            platform: TargetPlatform.windows,
          ),
          for (final width in [
            360.0,
            432.0,
            679.0,
            680.0,
            768.0,
            1039.0,
            1040.0,
          ])
            ViewportData(
              name: 'Responsivo ${width.toInt()}',
              width: width,
              height: 900,
              pixelRatio: 1,
              platform: width < 768
                  ? TargetPlatform.android
                  : TargetPlatform.windows,
            ),
        ]),
        ThemeAddon<String>(
          initialTheme: const WidgetbookTheme(
            name: 'Grafite sóbrio',
            data: 'dark',
          ),
          themes: const [
            WidgetbookTheme(name: 'Grafite sóbrio', data: 'dark'),
            WidgetbookTheme(name: 'Claro', data: 'light'),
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
        TextScaleAddon(min: 1, max: 2, divisions: 20, initialScale: 1),
        // ignore: experimental_member_use
        SemanticsAddon(),
      ],
    );
  }
}

Widget _scoped(Widget child, {bool masked = false, bool compact = false}) {
  return CatalogScope(
    masked: masked,
    compact: compact,

    key: ValueKey((child.runtimeType, child.key, masked, compact)),
    child: Navigator(
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => Material(color: Colors.transparent, child: child),
      ),
    ),
  );
}

WidgetbookUseCase _case(
  String name,
  Widget child, {
  bool masked = false,
  bool compact = false,
}) => WidgetbookUseCase(
  name: name,
  builder: (_) => _scoped(child, masked: masked, compact: compact),
);
WidgetbookUseCase _example(LibraryCase example) => _case(
  example.title,
  ComponentLibrary(key: ValueKey(example), example: example),
);
WidgetbookUseCase _pilot(String name, PilotMode mode) => _case(
  name,
  CntLoadingHost(
    key: ValueKey(mode),
    child: ExplorePilot(key: ValueKey(mode), mode: mode),
  ),
);
WidgetbookFolder _folder(String name, List<WidgetbookNode> children) =>
    WidgetbookFolder(
      name: name,
      isInitiallyExpanded: name.startsWith('01 '),
      children: [
        for (final node in children)
          if (node is WidgetbookUseCase)
            WidgetbookComponent(
              name: node.name,
              useCases: [
                WidgetbookUseCase(name: 'Exemplo', builder: node.builder),
              ],
            )
          else
            node,
      ],
    );

List<WidgetbookNode> get catalogDirectories {
  if (const bool.fromEnvironment('CATALOG_LEGACY')) return _legacyDirectories;
  return [
    _folder('01 Fundamentos', [
      for (final example in [
        LibraryCase.colors,
        LibraryCase.type,
        LibraryCase.space,
      ])
        _example(example),
      _case('Direção Cume', const DirecaoCume()),
    ]),
    _folder('02 Ações', [
      _example(LibraryCase.actions),
      _case('Seleção, abas e foco', const CatalogControlsPreview()),
      _case(
        'Densidade compacta',
        const CatalogControlsPreview(),
        compact: true,
      ),
    ]),
    _folder('03 Formulários', [
      _case('Período do extrato', const CatalogPeriod()),
      _case('Campo monetário e validação', const CatalogFormPreview()),
      WidgetbookComponent(
        name: 'Revisão de movimentação',
        useCases: [
          _case('Compra em dólar', const CatalogComposerPreview(sale: false)),
          _case('Venda no extrato', const CatalogComposerPreview(sale: true)),
        ],
      ),
      _example(LibraryCase.fields),
      _example(LibraryCase.choice),
    ]),
    _folder('04 Dados financeiros', [
      _case('Patrimônio parcial', const CatalogPricingPreview()),
      WidgetbookComponent(
        name: 'Rentabilidade gerencial',
        useCases: [
          _case(
            'TWR diário com RDB',
            const ManagementPreview(
              ManagementExample.daily,
              key: ValueKey('daily'),
            ),
          ),
          _case(
            'Lacuna no histórico',
            const ManagementPreview(
              ManagementExample.gap,
              key: ValueKey('gap'),
            ),
          ),
          _case(
            'Dietz mensal legado',
            const ManagementPreview(
              ManagementExample.legacy,
              key: ValueKey('legacy'),
            ),
          ),
        ],
      ),
      _case('Cards e KPIs', const CatalogKpiPreview()),
      _case('Valores e indicadores', const CatalogFinancialPreview()),
      WidgetbookComponent(
        name: 'Proventos por mês',
        useCases: [
          _case(
            'Recebimentos, ajustes e cobertura',
            const CatalogIncomePreview(),
          ),
          _case('Privacidade', const CatalogIncomePreview(), masked: true),
        ],
      ),
      _case(
        'Máscara de privacidade',
        const CatalogFinancialPreview(),
        masked: true,
      ),
    ]),
    _folder('05 Visualização', [
      _case('Comparação por indicador', const CatalogComparison()),
      _pilot('Tabela e cartões', PilotMode.loaded),
      _example(LibraryCase.paging),
      _pilot('Lista paginada', PilotMode.pages),
      WidgetbookComponent(
        name: 'Gráficos',
        isInitiallyExpanded: false,
        useCases: [
          for (final example in ChartCase.values)
            _case(
              example.title,
              ChartGallery(key: ValueKey(example), example: example),
            ),
        ],
      ),
    ]),
    _folder('06 Navegação', [_example(LibraryCase.paths)]),
    _folder('07 Feedback', [
      _case('Gravação de preferências', const CatalogAccountStatus()),
      _example(LibraryCase.notices),
      for (final mode in [
        PilotMode.loading,
        PilotMode.empty,
        PilotMode.failed,
        PilotMode.stale,
        PilotMode.refresh,
      ])
        _pilot(mode.label, mode),
      WidgetbookComponent(
        name: 'Carregamento por componente',
        useCases: [
          _case('Abertura do aplicativo', const CntStartupLoader()),
          for (final destination in AppDestination.values)
            _case(
              destination.label,
              LoadingPagePreview(
                key: ValueKey(destination),
                destination: destination,
              ),
            ),
        ],
      ),
      WidgetbookComponent(
        name: 'Skeletons',
        useCases: [
          for (final area in SkeletonArea.values)
            _case(area.title, SkeletonPreview(key: ValueKey(area), area: area)),
        ],
      ),
    ]),
    _folder('08 Sobreposições', [
      _example(LibraryCase.layers),
      _case('Painel adaptativo', const CatalogAdaptiveDrawer()),
    ]),
    _folder('09 Busca e filtros', [
      _pilot('Explorar Ativos', PilotMode.filters),
      for (final area in FilterArea.values)
        _case(
          area.title,
          PortfolioFilterPreview(key: ValueKey(area), area: area),
        ),
    ]),
  ];
}

List<WidgetbookNode> get _legacyDirectories => [
  WidgetbookFolder(
    name: 'Sections',
    children: [
      for (final section in CatalogSection.values)
        WidgetbookFolder(
          name: section.label,
          children: [
            WidgetbookUseCase(
              name: 'Populado',
              builder: (context) => CatalogSectionCanvas(
                section: section,
                state: CatalogSectionState.populated,
              ),
            ),
            WidgetbookUseCase(
              name: 'Vazio',
              builder: (context) => CatalogSectionCanvas(
                section: section,
                state: CatalogSectionState.empty,
              ),
            ),
            WidgetbookUseCase(
              name: 'Privacidade',
              builder: (context) => CatalogSectionCanvas(
                section: section,
                state: CatalogSectionState.privacy,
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
      WidgetbookUseCase(
        name: 'Boas-vindas após o login',
        builder: (context) => _scoped(const CatalogWelcomePreview()),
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
];
