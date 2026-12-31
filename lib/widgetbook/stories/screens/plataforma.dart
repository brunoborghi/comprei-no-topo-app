import 'package:comprei_no_topo_app/app/router/destination_gate.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/navigation/app_destination.dart';
import 'package:comprei_no_topo_app/core/theme/cnt_theme.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_page_scaffold.dart';
import 'package:comprei_no_topo_app/core/widgets/cnt_card.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/plan_statement_bloc.dart';
import 'package:comprei_no_topo_app/features/ai_import_export/presentation/bloc/smart_import_bloc.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_fixtures.dart';
import 'package:comprei_no_topo_app/widgetbook/catalog_remote_settings.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/moldura.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/panorama_noticias.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/raio_x_noticias.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/screens/screen_story.dart';
import 'package:material_ui/material_ui.dart';

/// Os recursos que o administrador desliga ou pausa. O registro pausado e a
/// Visão geral reduzida ficam nas histórias dessas telas.
const plataformaScreens = <ScreenStory>[
  ScreenStory('Plataforma, manutenção', [ScreenState('Aviso', _maintenance)]),
  ScreenStory('Plataforma, recursos desligados', [
    ScreenState('Seção desligada', _section),
    ScreenState('Notícias', _news),
    ScreenState('Notícias do ativo', _securityNews),
    ScreenState('Raio-X sem Fundamentos', _raioX),
  ]),
  ScreenStory('Plataforma, importação pausada', [
    ScreenState('Escolha do arquivo', _files),
    ScreenState('Revisão', _filesReview),
    ScreenState('Extrato da previdência', _plan),
    ScreenState('Prévia do extrato', _planReview),
  ]),
];

const _newsOff = RemoteSettings(newsEnabled: false);
const _importsPaused = RemoteSettings(pauseImports: true);

Widget _maintenance(BuildContext _) => const WithSettings(
  RemoteSettings(maintenance: true),
  child: CatalogShellPreview(
    body: CntPageScaffold(body: [CntCardSurface(child: _Lines())]),
  ),
);

/// O lugar do conteúdo: a história é só o aviso.
class _Lines extends StatelessWidget {
  const _Lines();

  @override
  Widget build(BuildContext context) =>
      Text('O conteúdo da tela continua aqui.', style: context.cntText.body);
}

Widget _section(BuildContext _) => const WithSettings(
  RemoteSettings(riskEnabled: false),
  child: DestinationGate(AppDestination.risco, child: SizedBox.shrink()),
);

Widget _news(BuildContext _) =>
    const WithSettings(_newsOff, child: NewsStory(NewsStoryKind.ready));

Widget _securityNews(BuildContext _) => const WithSettings(
  _newsOff,
  child: SecurityNewsPreview(SecurityNewsKind.ready),
);

Widget _raioX(BuildContext _) => const WithSettings(
  RemoteSettings(fundamentalsEnabled: false),
  child: RaioXPreview(),
);

Widget _files(BuildContext _) =>
    const WithSettings(_importsPaused, child: CatalogFiles(SmartImportIdle()));

Widget _filesReview(BuildContext _) => const WithSettings(
  _importsPaused,
  child: CatalogFiles(catalogImportReview),
);

Widget _plan(BuildContext _) =>
    const WithSettings(_importsPaused, child: CatalogPlan(PlanIdle()));

Widget _planReview(BuildContext _) =>
    WithSettings(_importsPaused, child: CatalogPlan(catalogPlanReview()));
