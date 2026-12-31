import 'package:comprei_no_topo_app/firebase_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // `flutterfire configure` regrava o arquivo com o domínio padrão do projeto.
  test('o login da Web usa o domínio próprio', () {
    expect(
      DefaultFirebaseOptions.web.authDomain,
      'auth.compreinotopo.borghi.dev.br',
      reason:
          'Refaça a troca do authDomain após gerar firebase_options.dart. '
          'Veja "Domínio do login na Web" no README.',
    );
  });

  test('Android e iOS não definem domínio de login', () {
    expect(DefaultFirebaseOptions.android.authDomain, isNull);
    expect(DefaultFirebaseOptions.ios.authDomain, isNull);
  });
}
