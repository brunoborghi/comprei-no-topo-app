import 'dart:async';

import 'package:comprei_no_topo_app/features/insights/domain/entities/mirror_reading.dart';
import 'package:comprei_no_topo_app/features/insights/domain/services/behavior_mirror.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

part 'mirror_state.dart';

/// Avalia as compras contra os preços e emite o resultado uma vez, no fim.
/// Cancelar a assinatura cancela as requisições pendentes. Com [retryFailed],
/// pede de novo só o que falhou; sem, só o que ainda não foi pedido na sessão.
typedef MirrorPriceLoad = Stream<MirrorPrices> Function({bool retryFailed});

/// Uma leitura da carteira para o Espelho. Sem [input], ela ainda não chegou.
typedef MirrorWallet = ({
  String ownerId,
  bool authenticated,
  int? revision,

  /// A última leitura da carteira falhou, e [input] é o de antes.
  bool unavailable,
  MirrorInput? input,
  MirrorPriceLoad prices,
});

/// As leituras do histórico de compras. Lê a rede só com a aba visível e com
/// compras que bastem. Sair, trocar de titular ou fechar cancela o que está
/// pendente.
@injectable
final class MirrorCubit extends Cubit<MirrorState> {
  MirrorCubit() : super(const MirrorLoading());

  StreamSubscription<MirrorPrices>? _loading;
  MirrorWallet? _wallet;
  MirrorPrices? _prices;
  bool _visible = false;

  void show(MirrorWallet wallet) {
    final before = _wallet;
    final sameSession =
        before != null &&
        before.ownerId == wallet.ownerId &&
        before.authenticated == wallet.authenticated;
    _wallet = wallet;
    final ready =
        wallet.authenticated && wallet.revision != null && wallet.input != null;
    if (!sameSession || before.revision != wallet.revision || !ready) {
      _stop();
      _prices = null;
    }
    if (!sameSession || !wallet.authenticated) emit(const MirrorLoading());
    if (!ready) {
      _waiting(wallet);
      return;
    }
    if (_loading == null && _prices == null) _start();
    _publish();
  }

  /// A aba apareceu ou saiu da tela.
  void setVisible(bool visible) {
    if (visible == _visible) return;
    _visible = visible;
    if (!visible) {
      _stop();
    } else if (_prices == null || _prices!.failed > 0) {
      // O que outra tela já leu nesta sessão não é pedido de novo.
      _start();
    }
    _publish();
  }

  /// Pede de novo só os ativos que falharam.
  void retryPrices() {
    if (_loading != null || (_prices?.failed ?? 0) == 0) return;
    _start(retryFailed: true);
    _publish();
  }

  /// A carteira não chegou, ou chegou sem a história inteira.
  void _waiting(MirrorWallet wallet) {
    if (!wallet.authenticated) return;
    if (wallet.input != null) {
      emit(const MirrorPartial());
    } else if (state case final MirrorReady shown) {
      emit(shown.copyWith(stale: wallet.unavailable, retrying: false));
    } else {
      emit(wallet.unavailable ? const MirrorFailure() : const MirrorLoading());
    }
  }

  void _start({bool retryFailed = false}) {
    final wallet = _wallet, input = wallet?.input;
    if (!_visible ||
        isClosed ||
        wallet == null ||
        input == null ||
        !wallet.authenticated ||
        wallet.revision == null ||
        input.purchases < BehaviorMirror.minPurchases) {
      return;
    }
    _stop();
    _loading = wallet
        .prices(retryFailed: retryFailed)
        .listen(
          (prices) => _prices = prices,
          onDone: () {
            _loading = null;
            _publish();
          },
        );
  }

  void _stop() {
    unawaited(_loading?.cancel());
    _loading = null;
  }

  void _publish() {
    final wallet = _wallet, input = wallet?.input;
    if (isClosed ||
        wallet == null ||
        input == null ||
        !wallet.authenticated ||
        wallet.revision == null) {
      return;
    }
    if (input.purchases == 0) {
      emit(const MirrorEmpty());
      return;
    }
    final prices = _prices;
    if (input.purchases < BehaviorMirror.minPurchases) {
      emit(
        MirrorReady(
          purchases: input.purchases,
          readings: const [],
          stale: wallet.unavailable,
        ),
      );
    } else if (prices != null) {
      emit(
        MirrorReady(
          purchases: input.purchases,
          readings: BehaviorMirror.read(input, prices),
          skipped: BehaviorMirror.skipped(input, prices),
          failedPrices: prices.failed,
          stale: wallet.unavailable,
          retrying: _loading != null,
        ),
      );
    } else if (state is! MirrorReady) {
      // Numa revisão nova, o que já estava na tela fica até os preços chegarem.
      emit(const MirrorLoading());
    }
  }

  @override
  Future<void> close() async {
    await _loading?.cancel();
    return super.close();
  }
}
