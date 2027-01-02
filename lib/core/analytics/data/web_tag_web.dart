import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:comprei_no_topo_app/core/analytics/data/web_tag.dart';
import 'package:web/web.dart' as web;

WebTag openPageTag(String measurementId) => _PageTag(measurementId);

final class _PageTag implements WebTag {
  _PageTag(this._id) : _off = 'ga-disable-$_id'.toJS;

  final String _id;
  final JSString _off;

  JSObject get _page => web.window as JSObject;

  // O SDK cria `gtag` e `dataLayer` ao abrir. Sem eles não há o que enviar.
  void _gtag(JSAny? first, [JSAny? second]) => _page
      .getProperty<JSFunction?>('gtag'.toJS)
      ?.callAsFunction(null, 'set'.toJS, first, second);

  @override
  void hold() => _page.setProperty(_off, true.toJS);

  @override
  void set(Map<String, Object?> values) => _gtag(values.jsify());

  @override
  void userProperties(Map<String, String?> values) {
    if (values.isNotEmpty) _gtag('user_properties'.toJS, values.jsify());
  }

  @override
  Future<void> release(bool Function() wanted) async {
    for (var left = _tries; wanted(); left--) {
      final queue = _page.getProperty<JSArray<JSAny?>?>('dataLayer'.toJS);
      if (queue != null && _configured(queue)) {
        void open() {
          if (wanted()) _page.setProperty(_off, false.toJS);
        }

        // A tag executa a função na ordem da fila, depois da configuração.
        (queue as JSObject).callMethod<JSAny?>('push'.toJS, open.toJS);
        return;
      }
      // Sem a configuração na fila o envio continua preso.
      if (left == 0) return;
      await Future<void>.delayed(_pause);
    }
  }

  // O SDK põe a configuração na fila sem avisar: em geral leva menos de 1 s.
  static const _tries = 200;
  static const _pause = Duration(milliseconds: 50);

  bool _configured(JSArray<JSAny?> queue) {
    for (final entry in queue.toDart) {
      if (entry == null || entry.isA<JSFunction>()) continue;
      final command = entry as JSObject;
      if (command.getProperty<JSAny?>('0'.toJS).dartify() == 'config' &&
          command.getProperty<JSAny?>('1'.toJS).dartify() == _id) {
        return true;
      }
    }
    return false;
  }
}
