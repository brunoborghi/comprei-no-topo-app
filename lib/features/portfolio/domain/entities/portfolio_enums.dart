/// Enums aligned 1:1 with `openspec/contracts/firestore-contract.json`.
enum AssetClass {
  acoesBr('Ações BR'),
  fiis('FIIs'),
  etfs('ETFs'),

  /// FI-Infra, Fiagro, FIP e FIDC negociados em bolsa.
  fundosListados('Fundos Listados'),
  bdrs('BDRs'),
  stocksEua('Stocks EUA'),
  cripto('Cripto'),
  tesouro('Tesouro'),
  rendaFixa('Renda Fixa'),
  previdenciaOutros('Previdência / Outros');

  const AssetClass(this.label);
  final String label;

  static AssetClass fromContract(String? raw) {
    if (raw == null || raw.trim().isEmpty) return AssetClass.acoesBr;
    final trimmed = raw.trim();
    for (final value in values) {
      if (value.label.toLowerCase() == trimmed.toLowerCase()) {
        return value;
      }
    }
    return switch (trimmed.toLowerCase()) {
      'ações br' || 'acoes br' || 'ações' || 'acoes' => AssetClass.acoesBr,
      'etfs' || 'etf' => AssetClass.etfs,
      'fiis' ||
      'fii' ||
      'fundos imobiliários' ||
      'fundos imobiliarios' => AssetClass.fiis,
      'fundo listado' ||
      'fi-infra' ||
      'fi-agro' ||
      'fiagro' ||
      'fip' ||
      'fidc' => AssetClass.fundosListados,
      'bdrs' || 'bdr' => AssetClass.bdrs,
      'stocks eua' ||
      'stocks' ||
      'ações eua' ||
      'acoes eua' ||
      'reits' ||
      'reit' ||
      'etfs internacionais' ||
      'etf internacional' => AssetClass.stocksEua,
      'cripto' || 'criptomoedas' || 'crypto' => AssetClass.cripto,
      'tesouro' || 'tesouro direto' => AssetClass.tesouro,
      'renda fixa' ||
      'cdb' ||
      'lci' ||
      'lca' ||
      'rdb' ||
      'debêntures' ||
      'debentures' => AssetClass.rendaFixa,
      'previdência / outros' ||
      'previdencia / outros' ||
      'previdência' ||
      'previdencia' ||
      'previdência privada' ||
      'previdencia privada' ||
      'outros' => AssetClass.previdenciaOutros,
      _ => AssetClass.acoesBr,
    };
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
  conversao('Conversão'),
  fluxoExterno('Fluxo externo'),
  renda('Renda'),
  custo('Custo'),
  eventoCorporativo('Evento corporativo');

  const TransactionGroup(this.label);
  final String label;

  static TransactionGroup fromContract(String? raw) {
    if (raw == null || raw.trim().isEmpty) return TransactionGroup.negociacao;
    final lower = raw.trim().toLowerCase();
    return values.firstWhere(
      (e) => e.label.toLowerCase() == lower,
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
  taxaCorretagem('Taxa/Corretagem', TransactionGroup.custo),
  desdobramento('Desdobramento', TransactionGroup.eventoCorporativo),
  grupamento('Grupamento', TransactionGroup.eventoCorporativo),
  bonificacao('Bonificação', TransactionGroup.eventoCorporativo),

  /// Devolução de principal de um título de renda fixa. Não é retorno nem provento.
  amortizacao('Amortização', TransactionGroup.eventoCorporativo);

  const TransactionType(this.label, this.defaultGroup);
  final String label;
  final TransactionGroup defaultGroup;

  bool get isIncome => defaultGroup == TransactionGroup.renda;
  bool get isCorporateEvent =>
      defaultGroup == TransactionGroup.eventoCorporativo;

  static TransactionType fromContract(String? raw) {
    if (raw == null || raw.trim().isEmpty) return TransactionType.compra;
    final lower = raw.trim().toLowerCase();
    for (final value in values) {
      if (value.label.toLowerCase() == lower) return value;
    }
    return switch (lower) {
      'bonificacao' ||
      'bonificação' ||
      'bonus' ||
      'bônus' => TransactionType.bonificacao,
      'amortizacao' => TransactionType.amortizacao,
      'desdobramento' || 'split' => TransactionType.desdobramento,
      'grupamento' || 'inplit' || 'reverse split' => TransactionType.grupamento,
      _ => TransactionType.compra,
    };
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
