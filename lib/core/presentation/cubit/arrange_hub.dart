import 'package:comprei_no_topo_app/core/preferences/screen_layout.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// A tela à vista que sabe se organizar.
abstract interface class ArrangeHost {
  CntArrangeSurface get surface;
  bool get arranging;
  void start();

  /// Sai do modo sem gravar. Com mudanças, pergunta antes. Falso: a pessoa quer
  /// continuar organizando.
  Future<bool> leave();
  void cancel();

  /// Mostra um bloco oculto nesta visita, e rola até ele.
  void reveal(String block);
}

final class ArrangeHubState extends Equatable {
  const ArrangeHubState({this.host, this.active = false});

  /// Nula numa tela que não se organiza.
  final ArrangeHost? host;
  final bool active;

  @override
  List<Object?> get props => [host, active];
}

/// Liga o cabeçalho, a navegação e a busca à tela à vista, sem que uma conheça
/// a outra.
@lazySingleton
class ArrangeHub extends Cubit<ArrangeHubState> {
  ArrangeHub() : super(const ArrangeHubState());

  /// As telas à vista. Um painel aberto fica por cima da que está atrás.
  final _hosts = <ArrangeHost>[];
  ({String surface, String block})? _wanted;

  void show(ArrangeHost host) {
    if (!_hosts.contains(host)) _hosts.add(host);
    refresh();
    final wanted = _wanted;
    if (wanted == null || host.surface.id != wanted.surface) return;
    _wanted = null;
    host.reveal(wanted.block);
  }

  void hide(ArrangeHost host) {
    if (_hosts.remove(host)) refresh();
  }

  /// O modo da tela abriu ou fechou.
  void refresh() {
    if (isClosed) return;
    final host = _hosts.lastOrNull;
    emit(ArrangeHubState(host: host, active: host?.arranging ?? false));
  }

  /// Antes de ir para outra tela. Falso: fique.
  Future<bool> leave() async => await state.host?.leave() ?? true;

  /// Mostra [block] na tela de [surface], agora ou quando ela abrir.
  void want(String surface, String block) {
    final host = state.host;
    if (host != null && host.surface.id == surface) {
      host.reveal(block);
    } else {
      _wanted = (surface: surface, block: block);
    }
  }

  /// A conta saiu: nenhum rascunho passa para a próxima.
  void signedOut() {
    _wanted = null;
    for (final host in [..._hosts]) {
      host.cancel();
    }
  }
}
