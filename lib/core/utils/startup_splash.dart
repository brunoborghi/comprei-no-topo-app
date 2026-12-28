// A tela de abertura da Web (`web/index.html`) fica até a sessão ser
// conferida, para a abertura ter um carregamento só. Fora da Web, nada faz.
export 'startup_splash_stub.dart'
    if (dart.library.js_interop) 'startup_splash_web.dart';
