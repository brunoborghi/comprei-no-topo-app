/// Enums aligned 1:1 with `openspec/contracts/firestore-contract.json`.
enum AssetClass {
  acoesBr('Ações BR'),
  fiis('FIIs'),
  stocksEua('Stocks EUA'),
  tesouro('Tesouro'),
  rendaFixa('Renda Fixa'),
  previdenciaOutros('Previdência / Outros');

  const AssetClass(this.label);
  final String label;

  static AssetClass fromContract(String? raw) {
    return values.firstWhere(
      (e) => e.label == raw,
      orElse: () => AssetClass.acoesBr,
    );
  }
}

enum CurrencyCode {
  brl('BRL'),
  usd('USD');

  const CurrencyCode(this.code);
  final String code;

  static CurrencyCode fromContract(String? raw) {
    return raw?.toUpperCase() == 'USD' ? CurrencyCode.usd : CurrencyCode.brl;
  }
}

enum FxCoverage {
  confirmado('Confirmado'),
  parcial('Parcial'),
  nd('N/D');

  const FxCoverage(this.label);
  final String label;

  static FxCoverage fromContract(String? raw) {
    return values.firstWhere(
      (e) => e.label == raw,
      orElse: () => FxCoverage.nd,
    );
  }
}

enum TransactionGroup {
  negociacao('Negociação'),
  fluxoExterno('Fluxo externo'),
  renda('Renda'),
  custo('Custo');

  const TransactionGroup(this.label);
  final String label;

  static TransactionGroup fromContract(String? raw) {
    return values.firstWhere(
      (e) => e.label == raw,
      orElse: () => TransactionGroup.negociacao,
    );
  }
}

enum TransactionType {
  compra('Compra', TransactionGroup.negociacao),
  venda('Venda', TransactionGroup.negociacao),
  aporte('Aporte', TransactionGroup.fluxoExterno),
  retirada('Retirada', TransactionGroup.fluxoExterno),
  dividendo('Dividendo', TransactionGroup.renda),
  rendimento('Rendimento', TransactionGroup.renda),
  jcp('JCP', TransactionGroup.renda),
  taxaCorretagem('Taxa/Corretagem', TransactionGroup.custo);

  const TransactionType(this.label, this.defaultGroup);
  final String label;
  final TransactionGroup defaultGroup;

  bool get isIncome => defaultGroup == TransactionGroup.renda;

  static TransactionType fromContract(String? raw) {
    return values.firstWhere(
      (e) => e.label == raw,
      orElse: () => TransactionType.compra,
    );
  }
}

enum YieldCurveType {
  prefixado('prefixado', 'Prefixado'),
  pctCdi('pct_cdi', '% do CDI'),
  ipcaPlus('ipca_plus', 'IPCA +'),
  cdiPlus('cdi_plus', 'CDI +');

  const YieldCurveType(this.contractValue, this.label);
  final String contractValue;
  final String label;

  static YieldCurveType fromContract(String? raw) {
    return values.firstWhere(
      (e) => e.contractValue == raw,
      orElse: () => YieldCurveType.pctCdi,
    );
  }
}
