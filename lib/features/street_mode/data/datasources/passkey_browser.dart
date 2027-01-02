import 'dart:typed_data';

/// O que o navegador respondeu ao pedido da passkey.
typedef PasskeyAssertion = ({bool verified, Uint8List? userHandle});

/// A parte do navegador que a passkey usa. As duas chamadas lançam quando a
/// pessoa recusa, e o erro pode vir sem nome e sem mensagem.
abstract interface class PasskeyBrowser {
  bool get isSupported;

  /// Cria a passkey e devolve o identificador da credencial.
  Future<Uint8List> create(Uint8List userId);

  Future<PasskeyAssertion> ask();
}
