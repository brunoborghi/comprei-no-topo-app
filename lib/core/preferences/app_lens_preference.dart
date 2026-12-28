/// A pergunta que abre as telas de análise. Muda a ordem dos blocos, das abas e
/// das colunas, e nunca esconde um dado.
enum CntLens {
  /// Como o preço se comporta e quanto risco eu carrego.
  price('price', 'Preço'),

  /// O que é este negócio, quanto custa e quanto paga.
  business('business', 'Negócio');

  const CntLens(this.value, this.label);
  final String value, label;

  static CntLens fromStored(String? raw) =>
      raw == price.value ? CntLens.price : CntLens.business;
}
