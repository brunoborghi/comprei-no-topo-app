import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_startup_loader.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_loading.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';

import 'package:comprei_no_topo_app/widgetbook/loading_page_preview.dart';

import 'package:comprei_no_topo_app/core/widgets/cnt_area_skeleton.dart';

import 'package:comprei_no_topo_app/widgetbook/analysis_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/arrange_prototype.dart';
import 'package:comprei_no_topo_app/widgetbook/chart_gallery.dart';
import 'package:comprei_no_topo_app/widgetbook/component_library.dart';
import 'package:comprei_no_topo_app/widgetbook/skeleton_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/design_system_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/primeira_dobra.dart';
import 'package:comprei_no_topo_app/widgetbook/foundations.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screens.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/stories.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';

import 'package:comprei_no_topo_app/shared/portfolio/portfolio_filters.dart';

import 'package:comprei_no_topo_app/features/journey/presentation/models/journey_tabs.dart';
import 'package:comprei_no_topo_app/shared/showcase/journey_habitos_fixture.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_habitos_prototype.dart';
import 'package:comprei_no_topo_app/features/journey/domain/services/journey_next.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_nota.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_prototype.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_topos.dart';
import 'package:comprei_no_topo_app/widgetbook/journey_renda.dart';
import 'package:comprei_no_topo_app/widgetbook/portfolio_filter_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/portfolio_issues_preview.dart';
import 'package:comprei_no_topo_app/widgetbook/portfolio_journey_preview.dart';

import 'package:comprei_no_topo_app/widgetbook/explore_pilot.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_scope.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

import 'settings_addon.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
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
      initialRoute: '/?path=fundamentos%2Fcores-sem%C3%A2nticas%2Fexemplo',
      directories: catalogDirectories,
      addons: [
        ViewportAddon([
          for (final width in const [
            390.0,
            768.0,
            1200.0,
            1440.0,
            1920.0,
            2560.0,
            // Limites em que alguma tela muda de forma.
            320.0,
            360.0,
            432.0,
            679.0,
            680.0,
            1039.0,
            1040.0,
          ])
            ViewportData(
              name: '${width.toInt()}',
              width: width,
              height: width < 768 ? 844 : 900,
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
            // A tela não pinta o próprio fundo: no app, quem pinta é a moldura.
            return Theme(
              data: data,
              child: ColoredBox(
                color: data.scaffoldBackgroundColor,
                child: child,
              ),
            );
          },
        ),
        ...catalogSettingsAddons(),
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

/// Um caso solto vira uma página com o próprio nome.
WidgetbookComponent _page(WidgetbookUseCase example) => WidgetbookComponent(
  name: example.name,
  useCases: [WidgetbookUseCase(name: 'Exemplo', builder: example.builder)],
);

WidgetbookFolder _group(
  String name,
  List<WidgetbookNode> children, {
  bool open = false,
}) => WidgetbookFolder(
  name: name,
  isInitiallyExpanded: open,
  children: [
    for (final node in children) node is WidgetbookUseCase ? _page(node) : node,
  ],
);

/// A página de cada componente. O nome do caso separa as pranchas dos exemplos
/// interativos nos testes.
const boardCase = 'Estados';

List<WidgetbookNode> _stories(StoryFamily family) => [
  for (final story in catalogStories)
    if (story.family == family)
      WidgetbookComponent(
        name: story.component,
        useCases: [
          _case(boardCase, StoryPage(story, key: ValueKey(story.component))),
        ],
      ),
];

/// As oito famílias de `componentes.md`: primeiro os componentes, depois os
/// exemplos em que eles aparecem juntos.
Map<StoryFamily, List<WidgetbookNode>> get _examples => {
  StoryFamily.actions: [
    _example(LibraryCase.actions),
    _case('Seleção, abas e foco', const CatalogControlsPreview()),
  ],
  StoryFamily.input: [
    _example(LibraryCase.fields),
    _example(LibraryCase.choice),
    _case('Período do extrato', const CatalogPeriod()),
  ],
  StoryFamily.navigation: [
    _example(LibraryCase.paging),
    _example(LibraryCase.paths),
  ],
  StoryFamily.data: [
    _case('Cards e KPIs', const CatalogKpiPreview()),
    _case('Valores e indicadores', const CatalogFinancialPreview()),
    _case('Proventos por mês', const CatalogIncomePreview()),
  ],
  StoryFamily.feedback: [
    _example(LibraryCase.notices),
    _case('Gravação de preferências', const CatalogAccountStatus()),
  ],
  StoryFamily.layers: [_example(LibraryCase.layers)],
};

List<WidgetbookNode> get catalogDirectories {
  final examples = _examples;
  return [
    _group('Fundamentos', open: true, [
      for (final page in FoundationPage.values)
        _case(page.title, Foundations(page, key: ValueKey(page))),
    ]),
    _group('Componentes', [
      for (final family in StoryFamily.values)
        if (family != StoryFamily.charts)
          _group(family.label, [..._stories(family), ...?examples[family]]),
    ]),
    _group('Gráficos', [
      ..._stories(StoryFamily.charts),
      _case('Comparação por indicador', const CatalogComparison()),
      WidgetbookComponent(
        name: 'Exemplos interativos',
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
    _group('Padrões', [
      _page(_case('Primeira dobra', const PrimeiraDobra())),
      _group('Estados de página', [
        for (final mode in [
          PilotMode.loading,
          PilotMode.empty,
          PilotMode.failed,
          PilotMode.stale,
          PilotMode.refresh,
        ])
          _pilot(mode.label, mode),
        WidgetbookComponent(
          name: 'Carregamento por tela',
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
              _case(
                area.title,
                SkeletonPreview(key: ValueKey(area), area: area),
              ),
          ],
        ),
      ]),
      _group('Formulário', [
        _case('Campo monetário e validação', const CatalogFormPreview()),
        WidgetbookComponent(
          name: 'Revisão de movimentação',
          useCases: [
            for (final sale in [false, true])
              _case(
                sale ? 'Venda no extrato' : 'Compra em dólar',
                CatalogComposerPreview(sale: sale, key: ValueKey(sale)),
              ),
          ],
        ),
      ]),
      _group('Tabela que vira lista', [
        _pilot('Tabela e cartões', PilotMode.loaded),
        _pilot('Lista paginada', PilotMode.pages),
      ]),
      _page(_case('Painel com rodapé', const CatalogAdaptiveDrawer())),
      _group('Filtros aplicados', [
        _pilot('Explorar Ativos', PilotMode.filters),
        for (final area in FilterArea.values)
          _case(
            area.title,
            PortfolioFilterPreview(key: ValueKey(area), area: area),
          ),
      ]),
    ]),
    _group('Telas', _screens),
  ];
}

/// Composições com `catalog_fixtures.dart`. A largura vem do controle global.
List<WidgetbookNode> get _screens => [
  for (final screen in screenStories)
    WidgetbookComponent(
      name: screen.name,
      useCases: [
        for (final state in screen.states)
          WidgetbookUseCase(
            name: state.name,
            builder: (_) =>
                _scoped(Builder(builder: state.builder), masked: state.masked),
          ),
      ],
    ),
  for (final section in CatalogSection.values)
    WidgetbookComponent(
      name: section.label,
      useCases: [
        for (final (name, state) in _screenStates)
          WidgetbookUseCase(
            name: name,
            builder: (_) =>
                CatalogSectionCanvas(section: section, state: state),
          ),
      ],
    ),
  WidgetbookComponent(
    name: 'Pendências',
    useCases: [
      _case(
        'A conferir e automáticas',
        const CatalogIssues(key: ValueKey('review')),
      ),
      _case(
        'Só automáticas',
        const CatalogIssues(key: ValueKey('automatic'), review: false),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Travessia (protótipo)',
    useCases: [
      for (final tab in JourneyTab.values)
        _case(
          'Página, ${tab.label}',
          CatalogJourneyPage(key: ValueKey(tab), tab: tab),
        ),
      _case(
        'Página, valores ocultos',
        const CatalogJourneyPage(key: ValueKey('masked')),
        masked: true,
      ),
      _case('Cartão de compartilhar', const CatalogJourneyShareCard()),
      _case('Renda', const CatalogJourneyIncome()),
      _case(
        'Renda, tom descontraído e valores ocultos',
        const CatalogJourneyIncome(playful: true),
        masked: true,
      ),
      _case('Próximo degrau', const CatalogJourneyNextStep()),
      _case(
        'Próximo degrau, tom descontraído',
        const CatalogJourneyNextStep(playful: true),
      ),
    ],
  ),
  WidgetbookComponent(
    name: 'Travessia, topos (protótipo)',
    useCases: [
      for (final part in CatalogJourneyPart.values) ...[
        _case(part.label, CatalogJourneyTops(part)),
        _case(
          '${part.label}, valores ocultos',
          CatalogJourneyTops(part),
          masked: true,
        ),
      ],
    ],
  ),
  _page(_case('Organizar telas (protótipo)', const ArrangePrototype())),
  WidgetbookComponent(
    name: 'Entrada',
    useCases: [
      _case('Conta Google', const CatalogLoginPreview()),
      _case('Boas-vindas após o login', const CatalogWelcomePreview()),
    ],
  ),
  WidgetbookComponent(
    name: 'Administração',
    useCases: [
      for (final (name, state) in _screenStates)
        WidgetbookUseCase(
          name: name,
          builder: (_) => CatalogAdminPreview(state: state),
        ),
    ],
  ),
  WidgetbookComponent(
    name: 'Travessia: hábitos e nota (protótipo)',
    useCases: [
      _case('Hábitos, mês aberto', const CatalogJourneyHabits()),
      _case(
        'Hábitos, mês fechado',
        const CatalogJourneyHabits(key: ValueKey('closed'), closed: true),
      ),
      _case(
        'Fechamento com passos sem dado',
        CatalogJourneyHabits(
          key: const ValueKey('gaps'),
          closing: journeyClosingWithGaps,
        ),
      ),
      _case(
        'Falha ao gravar o fechamento',
        const CatalogJourneyHabits(
          key: ValueKey('failure'),
          failure: NetworkFailure(),
        ),
      ),
      _case(
        'Sequência encerrada, fechamentos não lidos',
        const CatalogJourneyHabitsEnded(),
      ),
      _case('Com nota e próximos passos', const CatalogJourneyNote()),
      _case(
        'Sem nota',
        const CatalogJourneyNote(key: ValueKey('no-note'), withNote: false),
      ),
      _case(
        'Sem próximos passos',
        const CatalogJourneyNote(key: ValueKey('no-steps'), withSteps: false),
      ),
      _case(
        'Sem nota, aporte e topo',
        const CatalogJourneySteps([
          NextContribution(),
          NextTop(ticker: 'WEGE3', distancePct: 3),
        ]),
      ),
      _case('Sua travessia, no boletim', const CatalogBriefingWithNote()),
    ],
  ),
];

const _screenStates = [
  ('Populado', CatalogSectionState.populated),
  ('Vazio', CatalogSectionState.empty),
  ('Privacidade', CatalogSectionState.privacy),
];
