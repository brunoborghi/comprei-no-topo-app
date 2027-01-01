import 'dart:async';

import 'package:comprei_no_topo_app/core/presentation/cubit/arrange_hub.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Com uma organização não concluída, pergunta antes de trocar de tela: no
/// voltar do navegador, num endereço digitado e nos links da página. Fora do
/// modo não espera nada.
GoRouterRedirect arrangeExit(GoRouter Function() router) {
  Future<bool>? asking;
  return (context, next) {
    final hub = context.read<ArrangeHub?>();
    final now = router().routerDelegate.currentConfiguration;
    if (hub == null ||
        !hub.state.active ||
        now.isEmpty ||
        next.uri.path == now.uri.path) {
      return null;
    }
    // Um segundo "voltar" com a pergunta aberta espera a mesma resposta.
    final answer = asking ??= hub.leave().whenComplete(() => asking = null);
    return answer.then((left) => left ? null : now.uri.toString());
  };
}
