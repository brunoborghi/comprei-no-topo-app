import 'dart:async';

import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_screens.g.dart';
import 'package:comprei_no_topo_app/core/analytics/data/firebase_analytics_sink.dart';
import 'package:comprei_no_topo_app/core/analytics/data/web_tag.dart';
import 'package:comprei_no_topo_app/core/analytics/noop_analytics.dart';
import 'package:comprei_no_topo_app/core/analytics/recording_analytics.dart';
import 'package:comprei_no_topo_app/core/config/env_config.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_test/flutter_test.dart';

/// O plugin falso. Anota o que recebeu, na ordem. [answer] demora ou falha.
class _Sdk implements FirebaseAnalytics {
  _Sdk([this.answer]);
  final Future<void> Function()? answer;
  final calls = <String>[];

  Future<void> _take(String call) async {
    calls.add(call);
    await answer?.call();
  }

  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
    List<AnalyticsEventItem>? items,
    AnalyticsCallOptions? callOptions,
  }) => _take('$name $parameters');

  @override
  Future<void> logScreenView({
    String? screenClass,
    String? screenName,
    Map<String, Object>? parameters,
    AnalyticsCallOptions? callOptions,
  }) => _take('tela $screenName $parameters');

  @override
  Future<void> setAnalyticsCollectionEnabled(bool enabled) =>
      _take('coleta $enabled');

  @override
  Future<void> setUserId({String? id, AnalyticsCallOptions? callOptions}) =>
      _take('conta $id');

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
    AnalyticsCallOptions? callOptions,
  }) => _take('$name=$value');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _page = Uri.parse('https://app.exemplo.com/?q=aluguel#/extrato');

/// A tag falsa da página. Anota na mesma lista do plugin, para a ordem.
class _Tag implements WebTag {
  _Tag(this.calls);
  final List<String> calls;
  bool held = false;

  @override
  void hold() {
    held = true;
    calls.add('prende');
  }

  @override
  void set(Map<String, Object?> values) => calls.add('global $values');

  @override
  void userProperties(Map<String, String?> values) =>
      calls.add('propriedades $values');

  @override
  Future<void> release(bool Function() wanted) async {
    if (wanted()) held = false;
    calls.add('solta ${wanted()}');
  }
}

/// A tag que ainda não carregou: guarda a pergunta para depois.
class _Late extends _Tag {
  _Late(super.calls, this.pending);
  final List<bool Function()> pending;

  @override
  Future<void> release(bool Function() wanted) async => pending.add(wanted);
}

void main() {
  test('o build comum não mede', () => expect(EnvConfig.analyticsOn, isFalse));

  test('envia evento e tela, e nunca a marca interna', () async {
    final sdk = _Sdk();
    final sink = FirebaseAnalyticsSink(sdk: () => sdk, web: false);
    unawaited(sink.setEnabled(true));
    sink
      ..log(CntEvents.markStart('importacao'))
      ..log(CntEvents.logout())
      ..screen(CntScreen.travessia, tab: 'topos')
      ..screen(
        CntScreen.raioX,
        tab: 'inventada',
        ticker: 'petr4',
        assetClass: AssetClassTag.acoesBr,
      )
      ..screen(CntScreen.fire, unavailable: true);
    await sink.identify('a');
    expect(sdk.calls, [
      'coleta true',
      'conta null',
      'logout {}',
      'tela travessia/topos {area: travessia, tab: topos}',
      'tela raio-x {area: raio-x, ticker: PETR4, asset_class: acoesBr}',
      'tela fire/indisponivel {area: fire}',
      'conta a',
    ]);
  });

  test('desligar vale já para o próximo evento', () async {
    final sdk = _Sdk();
    final sink = FirebaseAnalyticsSink(sdk: () => sdk, web: false);
    unawaited(sink.setEnabled(true));
    sink.log(CntEvents.analyticsOptOut());
    final off = sink.setEnabled(false);
    sink
      ..log(CntEvents.logout())
      ..screen(CntScreen.ativos);
    await off;
    expect(sdk.calls.sublist(2), ['analytics_opt_out {}', 'coleta false']);
  });

  test('um envio lento não deixa o próximo passar à frente', () async {
    final gate = Completer<void>();
    final sdk = _Sdk(() => gate.future);
    final sink = FirebaseAnalyticsSink(sdk: () => sdk, web: false);
    unawaited(sink.identify('b'));
    final done = sink.setEnabled(true);
    sink.log(CntEvents.logout());
    await Future<void>.delayed(Duration.zero);
    expect(sdk.calls, ['conta b']);
    gate.complete();
    await done;
    await Future<void>.delayed(Duration.zero);
    expect(sdk.calls, ['conta b', 'coleta true', 'conta b', 'logout {}']);
  });

  test('ao ligar, repete o que o SDK desligado teria ignorado', () async {
    final sdk = _Sdk();
    final sink = FirebaseAnalyticsSink(sdk: () => sdk, web: false)
      ..userProperty(CntUserProperty.theme, 'dark')
      ..userProperty(CntUserProperty.lens, 'price')
      ..userProperty(CntUserProperty.lens, null);
    unawaited(sink.identify('a'));
    await sink.setEnabled(true);
    expect(sdk.calls, [
      'theme=dark',
      'lens=price',
      'lens=null',
      'conta a',
      'coleta true',
      'theme=dark',
      'conta a',
    ]);
  });

  test('na Web o SDK só abre quando a coleta liga', () async {
    var opened = 0;
    final sdk = _Sdk();
    final tag = _Tag(sdk.calls);
    final sink = FirebaseAnalyticsSink(
      sdk: () {
        opened++;
        return sdk;
      },
      web: true,
      tag: () => tag,
      page: () => _page,
    )..userProperty(CntUserProperty.theme, null);
    await sink.identify(null);
    await sink.setEnabled(false);
    expect(opened, 0);
    expect(sdk.calls, isEmpty);
  });

  test('na Web o envio fica preso até a configuração do SDK passar', () async {
    final sdk = _Sdk();
    final tag = _Tag(sdk.calls);
    final sink = FirebaseAnalyticsSink(
      sdk: () => sdk,
      web: true,
      tag: () => tag,
      page: () => _page,
    )..userProperty(CntUserProperty.theme, 'dark');
    await sink.identify('a');
    await sink.setEnabled(true);
    final config = FirebaseAnalyticsSink.webOptions(_page)['config'];
    expect(sdk.calls, [
      'prende',
      'coleta false',
      'global $config',
      'propriedades {theme: dark}',
      'global {user_id: a}',
      'solta true',
    ]);
    expect(tag.held, isFalse);
  });

  test('na Web conta e propriedades vão pelo comando global', () async {
    final sdk = _Sdk();
    final tag = _Tag(sdk.calls);
    final sink = FirebaseAnalyticsSink(
      sdk: () => sdk,
      web: true,
      tag: () => tag,
      page: () => _page,
    );
    await sink.setEnabled(true);
    sdk.calls.clear();
    sink
      ..userProperty(CntUserProperty.theme, 'dark')
      ..userProperty(CntUserProperty.lens, 'price')
      ..userProperty(CntUserProperty.theme, null)
      ..log(CntEvents.logout());
    await sink.identify(null);
    await sink.identify('b');
    await sink.identify(null);
    await sink.identify(null);
    await sink.setEnabled(false);
    expect(sdk.calls, [
      'propriedades {theme: dark}',
      'propriedades {theme: dark, lens: price}',
      'propriedades {lens: price, theme: null}',
      'logout {}',
      'global {user_id: b}',
      'global {user_id: null}',
      'coleta false',
    ]);
  });

  test('na Web quem desliga antes de a tag carregar não é solto', () async {
    final sdk = _Sdk();
    final pending = <bool Function()>[];
    final tag = _Late(sdk.calls, pending);
    final sink = FirebaseAnalyticsSink(
      sdk: () => sdk,
      web: true,
      tag: () => tag,
      page: () => _page,
    );
    await sink.setEnabled(true);
    await sink.setEnabled(false);
    expect(pending.single(), isFalse);
  });

  test('na Web não há page_view, e o endereço vai sem query nem fragmento', () {
    final options = FirebaseAnalyticsSink.webOptions(
      Uri.parse('https://app.exemplo.com/?a=1#/extrato?q=aluguel&ticker=PETR4'),
    );
    expect(options, {
      'config': {
        'send_page_view': false,
        'page_location': 'https://app.exemplo.com/',
        'allow_google_signals': false,
        'allow_ad_personalization_signals': false,
      },
    });
  });

  test('erro do SDK não sai, na abertura nem em cada chamada', () async {
    final failing = _Sdk(() => Future.error(StateError('plugin')));
    for (final open in <FirebaseAnalytics Function()>[
      () => failing,
      () => throw StateError('sem Firebase'),
    ]) {
      final sink = FirebaseAnalyticsSink(sdk: open, web: false);
      await sink.setEnabled(true);
      sink
        ..log(CntEvents.logout())
        ..screen(CntScreen.ativos)
        ..userProperty(CntUserProperty.theme, 'dark');
      await sink.identify('a');
      await sink.setEnabled(false);
    }
    expect(failing.calls.last, 'coleta false');
  });

  test('a implementação padrão aceita tudo e não faz nada', () async {
    const noop = NoopAnalytics();
    await noop.setEnabled(true);
    await noop.identify('a');
    noop
      ..log(CntEvents.logout())
      ..screen(CntScreen.ativos)
      ..userProperty(CntUserProperty.theme, 'dark');
  });

  test('a gravação de teste segue a mesma regra', () async {
    final recording = RecordingAnalytics(enabled: false)
      ..log(CntEvents.logout());
    await recording.setEnabled(true);
    await recording.identify('a');
    recording
      ..log(CntEvents.markStart('x'))
      ..log(CntEvents.logout())
      ..screen(CntScreen.ativos, tab: 'x');
    expect(recording.sent, [(userId: 'a', event: CntEvents.logout())]);
    expect(recording.screens.single.hit, CntScreenHit(CntScreen.ativos));
  });
}
