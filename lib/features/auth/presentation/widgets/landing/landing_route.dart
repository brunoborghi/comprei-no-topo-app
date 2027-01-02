import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart' show NoTransitionPage;

/// O navegador da entrada. O portão fica acima do roteador, e sem isto não
/// haveria onde abrir o painel de detalhe. A página troca de conteúdo sem ser
/// remontada, e quem sai da entrada leva junto o painel aberto.
class LandingRoute extends StatefulWidget {
  const LandingRoute({super.key, required this.child});

  final Widget child;

  @override
  State<LandingRoute> createState() => _LandingRouteState();
}

class _LandingRouteState extends State<LandingRoute>
    with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// O "voltar" do Android é do roteador, que aqui não está montado. Com o
  /// painel aberto, ele fecha o painel. Sem painel, sai do app.
  @override
  Future<bool> didPopRoute() async =>
      await _navigator.currentState?.maybePop() ?? false;

  @override
  Widget build(BuildContext context) => HeroControllerScope.none(
    child: Navigator(
      key: _navigator,
      onDidRemovePage: (_) {},
      pages: [NoTransitionPage<void>(child: widget.child)],
    ),
  );
}
