# Spec Delta: assets-and-custom-curves

## ADDED Requirements

### Requirement: Raio-X de ativo declarativo dirigido pelo contrato BFF (`displayProfile`)
O `SecurityRaioXPane` no aplicativo Flutter MUST renderizar cabeçalho, faixa de posição, métricas e abas estritamente conforme o `displayProfile` e os campos calculados retornados pelo BFF, proibindo fallbacks sintéticos no cliente (como `dy = 5.5%`, `lpa` ou `vpa` estimados a partir do preço, ou `Score` calculado para classes não elegíveis).

#### Scenario: Raio-X de Renda Fixa ou Previdência / Outros
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "fixed_income"` (ex.: `RDB-NU-FII` ou `PREV-IFM-B3`)
- **THEN** o cabeçalho exibe o badge da curva contratada sem preço unitário e sem Score; a faixa de posição exibe **Saldo Bruto** (com **Saldo Líquido estimado**), **Valor Aplicado**, **Rendimento Bruto e Líquido (`R$` e `%`)** e **Curva** (sem `Qtd.`, sem `PM`, sem `YoC`); e apenas a aba `Extrato de Movimentações` é exibida (sem Valuation, Checklist, IA, Múltiplos/DRE ou Proventos)

#### Scenario: Raio-X de Tesouro Direto
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "treasury"` (ex.: `TESOURO-IPCA45`)
- **THEN** o cabeçalho exibe o PU atual em `R$` sem Score; a faixa de posição exibe Saldo Bruto/Líquido, Cotas, PU Médio vs PU Atual, Rendimento (`R$` e `%`) e Valor Aplicado; e apenas a aba `Extrato de Movimentações` é exibida

#### Scenario: Raio-X de Cripto ou ETF
- **WHEN** o usuário abre o Raio-X de um ativo com `displayProfile.profileKind == "crypto"` ou `"etf"`
- **THEN** o cabeçalho exibe preço na moeda nativa + variação do dia sem Score de ações; a faixa de posição exibe Posição, Qtd., PM vs Atual na moeda nativa, Retorno (`R$` e `%`) e Custo; e o painel omite Valuation Bazin/Graham, Checklist fundamentalista, Múltiplos/DRE e IA fundamentalista

### Requirement: Variação diária posicionada no cabeçalho junto ao preço principal
Para ativos com `displayProfile.hasDailyChange == true`, o `SecurityRaioXPane` MUST exibir a variação diária (`dailyChangePct`) ao lado do preço principal no cabeçalho do ativo, e MUST NOT exibir a variação diária dentro do card `Preço médio vs Atual`.

#### Scenario: Visualização de variação do pregão em Renda Variável
- **GIVEN** um ativo de Renda Variável com `currentPrice = 111.08`, `avgPrice = 121.87` e `dailyChangePct = -2.60`
- **WHEN** o usuário abre o Raio-X do ativo
- **THEN** `-2,60%` é exibido ao lado de `R$ 111,08` no cabeçalho superior, e o card `Preço médio vs Atual` exibe exclusivamente a comparação entre PM (`R$ 121,87`) e Atual (`R$ 111,08`) sem a variação diária misturada

### Requirement: Formatação coerente de moeda nativa (`US$` vs `R$`) no Raio-X de Stocks EUA
Para ativos com `currency == "USD"`, o `SecurityRaioXPane` MUST formatar preço principal, `PM`, `Atual`, `Saldo Nativo` e `Custo Nativo` em dólar (`US$`), exibindo a posição consolidada e o custo convertido em reais (`R$`) com indicação clara do câmbio aplicado.

#### Scenario: Visualização de Stock EUA (`IRS`) no Raio-X
- **GIVEN** o ativo `IRS` com `currency = "USD"`, `avgPrice = 8.31`, `currentPrice = 11.76`, `fxRate = 5.65` e `balanceBrl = 12251.61`
- **WHEN** o usuário abre o Raio-X de `IRS`
- **THEN** `PM` é exibido como `US$ 8,31`, `Atual` é exibido como `US$ 11,76` (nunca `R$ 8,31` ou `R$ 11,76`), e a posição consolidada em reais é exibida em `R$` junto ao retorno real calculado pelo BFF
