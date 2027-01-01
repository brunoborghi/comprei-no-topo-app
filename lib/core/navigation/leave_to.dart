import 'dart:async';

import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Vai a outra tela e fecha o que estiver por cima dela: painel, folha ou
/// página. `go` sozinho só troca a tela de baixo. Sem nada por cima, só navega.
///
/// Fecha sem perguntar: não use com um formulário aberto. Uma organização não
/// concluída, na tela ou num painel sobre ela, pergunta antes.
void leaveTo(GoRouter router, String location) {
  final hub = router.routerDelegate.navigatorKey.currentContext
      ?.read<ArrangeHub?>();
  if (hub == null || !hub.state.active) return _leave(router, location);
  unawaited(
    hub.leave().then((left) {
      if (left) _leave(router, location);
    }),
  );
}

void _leave(GoRouter router, String location) {
  _closeLayers(router);
  router.go(location);
  // A aba de destino pode guardar uma página aberta numa visita anterior.
  WidgetsBinding.instance.addPostFrameCallback((_) => _closeLayers(router));
}

/// O navegador raiz e o da aba atual, até a tela do endereço.
void _closeLayers(GoRouter router) {
  final delegate = router.routerDelegate;
  void close(NavigatorState? navigator) => navigator?.popUntil(
    (route) => route.isFirst || route.settings is Page<Object?>,
  );
  close(delegate.navigatorKey.currentState);
  var match = delegate.currentConfiguration.matches.lastOrNull;
  while (match is ShellRouteMatch) {
    close(match.navigatorKey.currentState);
    match = match.matches.lastOrNull;
  }
}
