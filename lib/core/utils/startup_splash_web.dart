import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Pede à página que mantenha a abertura depois do primeiro quadro.
void holdStartupSplash() {
  globalContext.setProperty('cntHoldSplash'.toJS, true.toJS);
}

/// Avisa a página de que há uma tela pronta por baixo da abertura.
void releaseStartupSplash() {
  globalContext.setProperty('cntHoldSplash'.toJS, false.toJS);
  web.window.dispatchEvent(web.Event('cnt-app-ready'));
}
