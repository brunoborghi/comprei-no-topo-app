# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Contrato BFF segregado por classe de ativo (`displayProfile` e capacidades explícitas)
A API `.NET 10` MUST incluir em cada ativo de carteira um objeto `displayProfile` com o identificador do perfil (`equities_br`, `fii`, `equities_intl`, `etf`, `fixed_income`, `treasury`, `crypto`), flags booleanas de capacidades (`hasUnitPrice`, `hasQuantity`, `hasAvgPrice`, `hasDailyChange`, `hasGrossAndNetYield`, `hasScore`, `hasValuation`, `hasMultiples`, `hasDividends`, `hasAiAnalysis`, `hasLiveChart`) e a lista ordenada `tabs`, evitando inferências no cliente.

#### Scenario: Ativo de Renda Fixa ou Previdência / Outros
- **WHEN** a API serializa um ativo de classe `Renda Fixa` ou `Previdência / Outros`
- **THEN** `displayProfile.profileKind` MUST ser `"fixed_income"`, `hasUnitPrice`, `hasQuantity`, `hasAvgPrice`, `hasDailyChange`, `hasScore`, `hasValuation`, `hasMultiples`, `hasDividends` e `hasAiAnalysis` MUST ser `false`, `hasGrossAndNetYield` MUST ser `true`, e `tabs` MUST conter apenas `["statement"]`

#### Scenario: Ativo de Tesouro Direto
- **WHEN** a API serializa um ativo de classe `Tesouro`
- **THEN** `displayProfile.profileKind` MUST ser `"treasury"`, `hasUnitPrice`, `hasQuantity`, `hasAvgPrice` e `hasGrossAndNetYield` MUST ser `true`, `hasDailyChange`, `hasScore`, `hasValuation`, `hasMultiples`, `hasDividends` e `hasAiAnalysis` MUST ser `false`, e `tabs` MUST conter apenas `["statement"]`

#### Scenario: Ativo de ETF ou Cripto
- **WHEN** a API serializa um ativo de classe `ETFs` ou `Cripto`
- **THEN** `displayProfile.profileKind` MUST ser `"etf"` ou `"crypto"`, `hasScore`, `hasValuation`, `hasMultiples` e `hasAiAnalysis` MUST ser `false`, `hasUnitPrice`, `hasQuantity`, `hasAvgPrice`, `hasDailyChange` e `hasLiveChart` MUST ser `true`, `tabs` de `etf` MUST ser `["dividends_statement"]` e `tabs` de `crypto` MUST ser `["statement"]`

#### Scenario: Ativo de Ações BR, FIIs, Stocks EUA ou BDRs
- **WHEN** a API serializa um ativo de `Ações BR`, `FIIs`, `Stocks EUA` ou `BDRs`
- **THEN** `displayProfile.profileKind` MUST ser `"equities_br"`, `"fii"` ou `"equities_intl"` com `hasUnitPrice`, `hasQuantity`, `hasAvgPrice`, `hasDailyChange`, `hasScore`, `hasValuation`, `hasMultiples`, `hasDividends`, `hasAiAnalysis` e `hasLiveChart` iguais a `true`

### Requirement: Separação estrita de moeda nativa vs BRL para ativos em USD
O motor de consolidação e o contrato `PortfolioAsset` MUST separar rigorosamente os valores em moeda nativa (`currency`, `avgPrice`, `currentPrice`, `investedNative`, `balanceNative`) dos valores consolidados em reais (`investedBrl`, `balanceBrl`, `fxRate`), convertendo compras em `USD` para `BRL` no cálculo de `investedBrl` de modo que `profitPct` reflita o retorno real sem distorção cambial.

#### Scenario: Stock EUA (`IRS`) com compras em USD e cotação atual em USD
- **GIVEN** compras de `184.39` ações de `IRS` (`assetClass = Stocks EUA`, `currency = USD`) ao preço médio de `US$ 8,31` (`investedNative = 1532.91 USD`) e cotação atual de `US$ 11,76` com câmbio `USDBRL = 5.65`
- **WHEN** o motor consolida e reconcilia a posição
- **THEN** `avgPrice` MUST ser `8.31` (USD), `currentPrice` MUST ser `11.76` (USD), `balanceNative` MUST ser `2168.43` (USD), `balanceBrl` MUST ser `12251.61` (BRL), `investedBrl` MUST refletir o custo convertido em BRL (jamais `1532.91`), e o retorno percentual MUST refletir a valorização real (não `+699,57%`)

### Requirement: Exposição de variação diária (`dailyChangePct`) no contrato `PortfolioAsset`
A API `.NET 10` MUST preencher e retornar `dailyChangePct` no `PortfolioAsset` para ativos listados durante a reconciliação e enriquecimento de cotações ao vivo, mantendo-o `null` para classes sem negociação intradiária (`Renda Fixa`, `Previdência / Outros`, `Tesouro`).

#### Scenario: Reconciliação de ativo listado com variação do pregão
- **GIVEN** um ativo listado (`Ações BR`, `FIIs`, `Stocks EUA`, `BDRs`, `ETFs` ou `Cripto`) cuja cotação ao vivo reporta variação diária de `-2.60%`
- **WHEN** a API reconcilia ou retorna o snapshot da carteira
- **THEN** `dailyChangePct` MUST ser `-2.60` no ativo correspondente

## MODIFIED Requirements

### Requirement: Rentabilidade de Renda Fixa por curva contratada e PU de mercado secundário do Tesouro Direto
A API `.NET 10` MUST persistir e hidratar `yieldCurve`, calcular a rentabilidade composta diária de `Renda Fixa` e `Previdência / Outros` usando séries históricas oficiais do BCB (CDI diário SGS 12 com calendário ANBIMA e IPCA mensal SGS 433), expor saldos e rendimentos **Brutos** e **Líquidos de IR regressivo estimado** (respeitando isenção LCI/LCA/CRI/CRA), e resolver o PU de resgate do `Tesouro` via API do Tesouro Direto + fallback oficial do Tesouro Transparente (CKAN).

#### Scenario: Caixinha Nubank com curva `120% CDI`
- **GIVEN** um ativo de `Renda Fixa` (`RDB-NU-TURBOUV`) com `yieldCurve = { curveType: "pct_cdi", rateValue: 120 }` e aportes realizados em datas anteriores
- **WHEN** o motor consolida a carteira
- **THEN** o `yieldCurve` permanece persistido no Firestore e o `balanceBrl` reflete o principal ajustado pela rentabilidade composta acumulada de `120%` do CDI histórico no período (maior que o `investedBrl`)

#### Scenario: Título do Tesouro Direto com PU de mercado secundário
- **GIVEN** uma posição consolidada de `TESOURO-IPCA45` com quantidade `11.87` títulos
- **WHEN** o motor consolida ou reconcilia a carteira com a taxa/PU do mercado secundário disponível
- **THEN** `currentPrice` é atualizado com o PU de mercado secundário vigente e `balanceBrl` reflete `quantidade × PU`

#### Scenario: RDB pós-fixado (`100% CDI` ou `120% CDI`) com aportes e resgates históricos
- **GIVEN** um ativo de `Renda Fixa` (`RDB-NU-FII`, `100% CDI`) com aportes e resgates ao longo de múltiplos anos e a série histórica diária do BCB SGS 12 carregada no backend
- **WHEN** o motor consolida a posição
- **THEN** cada dia útil bancário real entre movimentações aplica o fator diário histórico correspondente do CDI (sem usar a taxa atual retroativamente e sem contar feriados nacionais), e o `PortfolioAsset` expõe `balanceBrl` (bruto), `grossProfitBrl`, `grossProfitPct`, `estimatedIrBrl`, `estimatedIrRatePct`, `netBalanceBrl`, `netProfitBrl` e `netProfitPct`

#### Scenario: Título do Tesouro Direto suspenso para compra / apenas resgate (`TESOURO-IPCA45`)
- **GIVEN** uma posição consolidada de `TESOURO-IPCA45` com quantidade `11.87` títulos cujo PU não consta na listagem de compra ativa ou cuja consulta direta à API do Tesouro Direto falha
- **WHEN** o motor consolida ou reconcilia a carteira
- **THEN** o serviço resolve o PU oficial de resgate a partir do dataset do Tesouro Transparente (CKAN) em cache compartilhado, atualiza `currentPrice` com o PU vigente (diferente de `avgPrice`), calcula `balanceBrl = quantidade × PU` e expõe rendimento bruto e líquido estimado

### Requirement: Consolidação fiel de Previdência Privada e ativos sem cotação em bolsa
O motor de consolidação MUST NOT congelar o preço de `Previdência / Outros` no primeiro aporte. Quando houver `yieldCurve` configurada sem `manualBalanceBrl` ativo, MUST aplicar capitalização composta global sobre todas as movimentações históricas; sem curva nem saldo manual, `balanceBrl` MUST igualar `investedBrl`. Quando `manualBalanceBrl` for informado, prevalece até ser limpo explicitamente.

#### Scenario: 76 aportes mensais de Previdência Privada (`PREV-IFM-B3`)
- **GIVEN** 76 aportes mensais de `PREV-IFM-B3` (2020–2026) com `quantidade = 1` por aporte e soma total de `R$ 63.007,54`
- **WHEN** o motor consolida a posição sem curva nem saldo manual prévio
- **THEN** `investedBrl` é `R$ 63.007,54` e `balanceBrl` é `R$ 63.007,54` (jamais `76 × valor_do_primeiro_aporte`)

#### Scenario: Atualização manual de saldo atual da Previdência Privada
- **GIVEN** a posição consolidada `PREV-IFM-B3` com `investedBrl = R$ 63.007,54`
- **WHEN** o investidor atualiza o saldo atual para `R$ 82.058,66` via `PUT /api/v1/portfolio/assets/PREV-IFM-B3/valuation`
- **THEN** o ativo passa a refletir `balanceBrl = R$ 82.058,66` e mantém o valor atualizado após novas leituras e consolidações

#### Scenario: Previdência Privada com curva configurada e sem saldo manual
- **GIVEN** a posição `PREV-IFM-B3` com 76 aportes mensais totalizando `R$ 63.007,54`, `yieldCurve = { curveType: "pct_cdi", rateValue: 100 }` e `manualBalanceBrl = null`
- **WHEN** o motor consolida a posição
- **THEN** `balanceBrl` reflete a capitalização composta acumulada sobre cada um dos 76 aportes conforme suas datas reais (maior que `investedBrl`), e `grossProfitBrl` / `netBalanceBrl` são calculados automaticamente

#### Scenario: Limpeza de saldo manual para reativar cálculo por curva
- **GIVEN** a posição `PREV-IFM-B3` previamente salva com `manualBalanceBrl = 82058.66`
- **WHEN** o investidor envia `PUT /api/v1/portfolio/assets/PREV-IFM-B3/valuation` com `yieldCurve` preenchida e `clearManualBalance: true`
- **THEN** a API limpa `manualBalanceBrl` para `null`, recalcula o saldo pela curva composta sobre as movimentações e retorna o ativo atualizado

### Requirement: Edição de curva de juros e saldo atual para Previdência e Renda Fixa
O aplicativo Flutter MUST disponibilizar no Raio-X de `Previdência / Outros` e `Renda Fixa` a edição de curva de juros anual (`% CDI`, `IPCA +`, `Prefixado`, `CDI +`) e saldo manual opcional, mantendo o campo de saldo manual **vazio** quando não houver override manual explícito e enviando `clearManualBalance: true` ao salvar com o campo vazio para `PUT /api/v1/portfolio/assets/{ticker}/valuation`.

#### Scenario: Configuração de curva anual ou saldo atual em `PREV-IFM-B3`
- **GIVEN** o ativo `PREV-IFM-B3` (`Previdência / Outros`) selecionado no Raio-X
- **WHEN** o usuário configura uma curva anual (ex.: `Prefixado 12% a.a.` ou `100% CDI`) ou informa o saldo atual (`R$ 82.058,66`) e salva
- **THEN** o aplicativo envia `PUT /api/v1/portfolio/assets/PREV-IFM-B3/valuation`, a API persiste e reconsolida o ativo com a curva/saldo configurado e atualiza a carteira na tela

#### Scenario: Configuração apenas da curva em `PREV-IFM-B3` sem travar saldo manual
- **GIVEN** o ativo `PREV-IFM-B3` aberto no modal de edição de curva
- **WHEN** o usuário escolhe `100% CDI`, deixa o campo de saldo manual vazio e clica em salvar
- **THEN** o aplicativo envia `PUT /api/v1/portfolio/assets/PREV-IFM-B3/valuation` com `yieldCurve = { curveType: "pct_cdi", rateValue: 100 }` e `clearManualBalance = true`, e o saldo passa a ser calculado dinamicamente pela curva composta sobre todas as movimentações
