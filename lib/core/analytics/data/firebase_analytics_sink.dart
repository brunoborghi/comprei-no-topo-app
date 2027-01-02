import 'package:comprei_no_topo_app/core/analytics/analytics.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_event.dart';
import 'package:comprei_no_topo_app/core/analytics/cnt_screens.g.dart';
import 'package:comprei_no_topo_app/core/analytics/data/web_tag.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;

/// A medição pelo Google Analytics. O único lugar que conhece o SDK.
///
/// Erro do SDK não sai daqui. As chamadas vão em fila: no Android o plugin usa
/// várias threads, e um evento poderia passar à frente da troca de conta.
final class FirebaseAnalyticsSink implements Analytics {
  FirebaseAnalyticsSink({
    FirebaseAnalytics Function()? sdk,
    bool web = kIsWeb,
    WebTag Function()? tag,
    Uri Function()? page,
  }) : _open = sdk ?? _instance,
       _tag = web ? tag ?? _pageTag : null,
       _page = page ?? _address,
       _started = !web;

  static FirebaseAnalytics _instance() => FirebaseAnalytics.instanceFor(
    app: Firebase.app(),
    webOptions: kIsWeb ? webOptions(Uri.base) : null,
  );

  static Uri _address() => Uri.base;

  static WebTag _pageTag() =>
      openPageTag(Firebase.app().options.measurementId ?? '');

  /// Na Web o SDK mandaria um `page_view` ao iniciar e levaria o endereço em
  /// cada evento. O primeiro fica desligado e o endereço vai sem query nem
  /// fragmento, que trazem o texto da busca e o ticker.
  ///
  /// A tag só obedece a estes valores pelo comando global ([WebTag.set]).
  @visibleForTesting
  static Map<String, Map<String, Object?>> webOptions(Uri page) => {
    'config': {
      'send_page_view': false,
      'page_location': '${page.origin}${page.path}',
      'allow_google_signals': false,
      'allow_ad_personalization_signals': false,
    },
  };

  final FirebaseAnalytics Function() _open;

  /// Só na Web.
  final WebTag Function()? _tag;
  final Uri Function() _page;
  Future<void> _queue = Future.value();
  bool _enabled = false;

  /// Na Web, a primeira chamada ao SDK já carrega o script do Google: ela espera
  /// a coleta ser ligada uma vez. No aparelho o SDK já está no processo.
  bool _started;

  // O SDK ignora identidade e propriedades enquanto a coleta está desligada.
  String? _userId;
  final _properties = <CntUserProperty, String>{};

  Future<void> _run(Future<void> Function(FirebaseAnalytics sdk) call) =>
      _queue = _queue.then((_) async {
        try {
          await call(_open());
        } catch (_) {
          // Medir nunca atrapalha o uso.
        }
      });

  @override
  void log(CntEvent event) {
    if (!_enabled || event.mark != null) return;
    _run((sdk) => sdk.logEvent(name: event.name, parameters: event.params));
  }

  @override
  void screen(
    CntScreen screen, {
    String? tab,
    String? ticker,
    AssetClassTag? assetClass,
    bool unavailable = false,
  }) {
    if (!_enabled) return;
    final hit = CntScreenHit(
      screen,
      tab: tab,
      ticker: ticker,
      assetClass: assetClass,
      unavailable: unavailable,
    );
    _run(
      (sdk) => sdk.logScreenView(screenName: hit.name, parameters: hit.params),
    );
  }

  @override
  void userProperty(CntUserProperty property, String? value) {
    if (value == null) {
      _properties.remove(property);
    } else {
      _properties[property] = value;
    }
    if (_started) _sendProperty(property, value);
  }

  void _sendProperty(CntUserProperty property, String? value) {
    final tag = _tag;
    if (tag == null) {
      _run((sdk) => sdk.setUserProperty(name: property.id, value: value));
      return;
    }
    final all = {
      for (final entry in _properties.entries) entry.key.id: entry.value,
      if (value == null) property.id: null,
    };
    _run((_) async => tag().userProperties(all));
  }

  @override
  Future<void> identify(String? userId) {
    _userId = userId;
    return _started ? _sendUser(userId) : Future.value();
  }

  // Sem conta anterior não há o que limpar, e o evento iria com a conta vazia.
  bool _tagged = false;

  void _tagUser(WebTag tag, String? userId) {
    if (userId == null && !_tagged) return;
    _tagged = userId != null;
    tag.set({'user_id': userId});
  }

  Future<void> _sendUser(String? userId) {
    final tag = _tag;
    return tag == null
        ? _run((sdk) => sdk.setUserId(id: userId))
        : _run((_) async => _tagUser(tag(), userId));
  }

  @override
  Future<void> setEnabled(bool enabled) {
    _enabled = enabled;
    if (!enabled) {
      return _started
          ? _run((sdk) => sdk.setAnalyticsCollectionEnabled(false))
          : Future.value();
    }
    _started = true;
    final tag = _tag;
    if (tag == null) {
      _run((sdk) => sdk.setAnalyticsCollectionEnabled(true));
      _properties.forEach(_sendProperty);
      return _sendUser(_userId);
    }
    // Desligar pelo SDK abre o SDK e põe a configuração dele na fila da tag,
    // com o envio preso: o `page_view` que ela dispara não sai.
    _run((sdk) {
      tag().hold();
      return sdk.setAnalyticsCollectionEnabled(false);
    });
    _run((_) async {
      final page = tag()
        ..set(webOptions(_page())['config']!)
        ..userProperties({
          for (final entry in _properties.entries) entry.key.id: entry.value,
        });
      _tagUser(page, _userId);
      await page.release(() => _enabled);
    });
    return _queue;
  }
}
