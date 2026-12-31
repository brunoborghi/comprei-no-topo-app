import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// O recado de `web/firebase-messaging-sw.js`: um toque com o app já aberto em
/// uma aba. Fechado, o toque abre `/avisos`.
const pushTapMessage = 'cnt-open-notices';

Stream<void> pushTaps() {
  // Em página sem HTTPS o navegador não tem este objeto.
  final JSAny? container = web.window.navigator.serviceWorker as JSAny?;
  if (container == null) return const Stream.empty();
  late final StreamController<void> taps;
  final listener = ((web.MessageEvent event) {
    if (event.data.dartify() == pushTapMessage) taps.add(null);
  }).toJS;
  final workers = container as web.ServiceWorkerContainer;
  taps = StreamController(
    onListen: () => workers.addEventListener('message', listener),
    onCancel: () => workers.removeEventListener('message', listener),
  );
  // Sem isto, os recados esperam o fim do carregamento da página.
  workers.startMessages();
  return taps.stream;
}
