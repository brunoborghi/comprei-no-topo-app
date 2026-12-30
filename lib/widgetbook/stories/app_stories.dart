import 'package:comprei_no_topo_app/app/cnt_command_bar.dart';
import 'package:comprei_no_topo_app/app/portfolio_scope.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:comprei_no_topo_app/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:comprei_no_topo_app/widgetbook/stories/story.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Componentes da moldura, de `lib/app`.
final appStories = <CatalogStory>[
  CatalogStory(
    'CntCommandBar',
    StoryFamily.layers,
    'Busca global, por ⌘K ou Ctrl K: ações, posições, seções e mercado.\n'
        'No alto da janela e, no celular, em tela cheia.',
    (_) => const [
      (
        'Computador, sem busca',
        StoryStage(size: Size(1280, 720), child: _CommandBar()),
      ),
      ('Celular', StoryStage(size: Size(390, 720), child: _CommandBar())),
    ],
  ),
];

/// A barra lê a carteira. Aqui ela está vazia e nada é consultado.
class _CommandBar extends StatefulWidget {
  const _CommandBar();

  @override
  State<_CommandBar> createState() => _CommandBarState();
}

class _CommandBarState extends State<_CommandBar> {
  final _portfolio = _EmptyPortfolio();

  @override
  void dispose() {
    _portfolio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AppPortfolioScope.value(value: _portfolio, child: const CntCommandBar());
}

class _EmptyPortfolio extends Cubit<PortfolioState> implements PortfolioBloc {
  _EmptyPortfolio() : super(const PortfolioState(isAuthenticated: true));

  @override
  Object? noSuchMethod(Invocation invocation) => null;
}
