import 'dart:async';

import 'package:clock/clock.dart';
import 'package:comprei_no_topo_app/core/config/remote_settings.dart';
import 'package:comprei_no_topo_app/core/contracts/cancellation_signal.dart';
import 'package:comprei_no_topo_app/core/contracts/market/market_sessions.dart';
import 'package:comprei_no_topo_app/core/contracts/remote_settings_source.dart';
import 'package:comprei_no_topo_app/core/error/failure.dart';
import 'package:comprei_no_topo_app/core/error/result.dart';
import 'package:comprei_no_topo_app/core/presentation/bloc/settings_cubit.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

final class _Source implements RemoteSettingsSource {
  Result<SettingsRead> reply = const Success(SettingsUnchanged());
  final etags = <String?>[];
  final signals = <CancellationSignal?>[];
  Completer<Result<SettingsRead>>? held;

  @override
  Future<Result<SettingsRead>> read({
    String? etag,
    CancellationSignal? signal,
  }) {
    etags.add(etag);
    signals.add(signal);
    return held?.future ?? Future.value(reply);
  }
}

SettingsChanged _changed(
  int revision, {
  MarketSessions? sessions,
  String? etag,
}) => SettingsChanged(
  RemoteSettings(revision: revision),
  sessions: sessions,
  etag: etag,
);

MarketSessions _b3(bool open, DateTime? next) => MarketSessions(
  b3: MarketSession(open: open, nextChangeAt: next),
  us: const MarketSession(open: false),
  fx: const MarketSession(open: true),
  crypto: const MarketSession(open: true),
);

void main() {
  const minute = Duration(minutes: 1);
  // Domingo: nenhum mercado muda nas próximas horas.
  final sunday = DateTime.utc(2027, 1, 10, 12);

  void run(
    void Function(FakeAsync time, SettingsCubit cubit, _Source source) body, {
    DateTime? at,
  }) => fakeAsync((time) {
    final source = _Source();
    final cubit = SettingsCubit(source);
    body(time, cubit, source);
    unawaited(cubit.close());
    time.flushMicrotasks();
    expect(time.pendingTimers, isEmpty);
  }, initialTime: at ?? sunday);

  test('começa nos padrões e não lê antes da entrada', () {
    run((time, cubit, source) {
      expect(cubit.state, SettingsState.initial(sunday));
      unawaited(cubit.refresh());
      time.elapse(minute * 20);
      expect(source.etags, isEmpty);
    });
  });

  test('lê na entrada e a cada 300 segundos', () {
    run((time, cubit, source) {
      source.reply = Success(_changed(1, etag: 'a'));
      cubit.signedIn('u1');
      time.flushMicrotasks();
      expect(cubit.state.settings.revision, 1);
      // A mesma conta não relê.
      cubit.signedIn('u1');
      time.elapse(const Duration(seconds: 299));
      expect(source.etags, [null]);
      time.elapse(const Duration(seconds: 1));
      expect(source.etags, [null, 'a']);
    });
  });

  test('304 e falha mantêm o estado, e a leitura seguinte continua', () {
    run((time, cubit, source) {
      source.reply = Success(_changed(1, etag: 'a'));
      cubit.signedIn('u1');
      time.flushMicrotasks();
      final known = cubit.state;
      source.reply = const Success(SettingsUnchanged());
      time.elapse(minute * 5);
      expect(cubit.state, known);
      source.reply = const Err(NetworkFailure());
      time.elapse(minute * 5);
      expect(cubit.state, known);
      source.reply = Success(_changed(2, etag: 'b'));
      time.elapse(minute * 5);
      expect(cubit.state.settings.revision, 2);
      expect(source.etags, [null, 'a', 'a', 'a']);
    });
  });

  test('falha desde a entrada fica nos padrões', () {
    run((time, cubit, source) {
      source.reply = const Err(NetworkFailure());
      cubit.signedIn('u1');
      time.flushMicrotasks();
      expect(cubit.state, SettingsState.initial(sunday));
    });
  });

  test('em segundo plano não lê; na volta, só se passaram 60 segundos', () {
    run((time, cubit, source) {
      cubit.signedIn('u1');
      time.flushMicrotasks();
      cubit.setForeground(false);
      time.elapse(minute);
      cubit.setForeground(true);
      time.flushMicrotasks();
      expect(source.etags, hasLength(1));
      // A leitura de 300 segundos volta a valer, contada da última.
      time.elapse(minute * 4);
      expect(source.etags, hasLength(2));
      cubit.setForeground(false);
      time.elapse(minute * 30);
      expect(source.etags, hasLength(2));
      cubit.setForeground(true);
      time.flushMicrotasks();
      expect(source.etags, hasLength(3));
    });
  });

  test('lê 5 segundos depois da mudança de mercado mais próxima', () {
    run((time, cubit, source) {
      final opens = sunday.add(minute);
      source.reply = Success(_changed(1, sessions: _b3(false, opens)));
      cubit.signedIn('u1');
      time.flushMicrotasks();
      expect(cubit.state.sessions.b3.open, isFalse);
      source.reply = Success(
        _changed(1, sessions: _b3(true, sunday.add(minute * 60))),
      );
      time.elapse(const Duration(seconds: 64));
      expect(source.etags, hasLength(1));
      time.elapse(const Duration(seconds: 1));
      expect(source.etags, hasLength(2));
      expect(cubit.state.sessions.b3.open, isTrue);
      time.elapse(minute * 5);
      expect(source.etags, hasLength(3));
    });
  });

  test('sem a API na abertura, a regra local abre o mercado', () {
    // Segunda, 11 de janeiro, um minuto antes da abertura da B3.
    final monday = DateTime.utc(2027, 1, 11, 12, 59);
    run(at: monday, (time, cubit, source) {
      source.reply = Success(
        _changed(1, sessions: _b3(false, DateTime.utc(2027, 1, 11, 13))),
      );
      cubit.signedIn('u1');
      time.flushMicrotasks();
      source.reply = const Err(NetworkFailure());
      time.elapse(minute * 2);
      expect(cubit.state.settings.revision, 1);
      expect(cubit.state.sessions.b3.open, isTrue);
      // Só a leitura da abertura: nada de repetir sem parar.
      expect(source.etags, hasLength(2));
    });
  });

  test('sem estado da API, a regra local acompanha o relógio', () {
    run(at: DateTime.utc(2027, 1, 11, 12, 59), (time, cubit, source) {
      source.reply = Success(_changed(1));
      cubit.signedIn('u1');
      time.flushMicrotasks();
      expect(cubit.state.sessions.b3.open, isFalse);
      time.elapse(minute * 2);
      expect(cubit.state.sessions.b3.open, isTrue);
    });
  });

  test('a troca de conta limpa, cancela e ignora a resposta antiga', () {
    run((time, cubit, source) {
      source.reply = Success(_changed(1, etag: 'a'));
      cubit.signedIn('u1');
      time.flushMicrotasks();
      final late = source.held = Completer();
      unawaited(cubit.refresh());
      source.held = null;
      source.reply = Success(_changed(2));
      cubit.signedIn('u2');
      expect(cubit.state, SettingsState.initial(clock.now()));
      expect(source.signals[1]!.cancelled, isTrue);
      time.flushMicrotasks();
      expect(source.etags, [null, 'a', null]);
      late.complete(Success(_changed(9)));
      time.flushMicrotasks();
      expect(cubit.state.settings.revision, 2);
    });
  });

  test('a saída volta aos padrões e para de ler', () {
    run((time, cubit, source) {
      source.reply = Success(_changed(1));
      cubit.signedIn('u1');
      time.flushMicrotasks();
      cubit.signedOut();
      time.elapse(minute * 20);
      expect(source.etags, hasLength(1));
      expect(cubit.state.settings, RemoteSettings.defaults);
    });
  });

  test('pedidos ao mesmo tempo esperam a mesma leitura', () {
    run((time, cubit, source) {
      cubit.signedIn('u1');
      unawaited(cubit.refresh());
      unawaited(cubit.refresh());
      time.flushMicrotasks();
      expect(source.etags, hasLength(1));
    });
  });
}
