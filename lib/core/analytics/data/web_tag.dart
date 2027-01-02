export 'web_tag_stub.dart' if (dart.library.js_interop) 'web_tag_web.dart';

/// O comando direto à tag do Google na página. Só existe na Web.
///
/// O SDK define conta e propriedades por uma configuração repetida, que a tag
/// ignora, e a primeira configuração dele dispara um `page_view` com o
/// endereço inteiro. Por aqui os valores vão pelo comando global, e o envio
/// fica preso até essa configuração passar.
abstract interface class WebTag {
  /// Prende o envio.
  void hold();

  /// Vale para todo evento seguinte.
  void set(Map<String, Object?> values);

  /// As propriedades de uma vez: a tag troca o conjunto inteiro.
  void userProperties(Map<String, String?> values);

  /// Solta o envio depois da configuração do SDK na fila da tag, se [wanted].
  /// Termina quando a liberação entra na fila: o que vier depois já sai.
  Future<void> release(bool Function() wanted);
}
