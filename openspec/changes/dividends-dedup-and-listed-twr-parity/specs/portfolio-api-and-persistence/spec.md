# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Identidade canônica de provento multi-fonte
A API `.NET 10` MUST consolidar dividendos, JCP e rendimentos de FIIs provenientes de B3, Yahoo, Brapi e CVM em um único fato econômico por `ticker`, tipo, competência mensal e valor por cota. Eventos do mesmo pagamento MUST NOT permanecer duplicados só porque a `exDate` ou a fonte diferem em um dia ou um mês.

#### Scenario: FII com rendimento mensal publicado por B3 e CVM
- **GIVEN** `HGRU11` com rendimento de competência `2026-06` presente na B3 com `exDate` de fim de mês e na CVM com `exDate` de referência deslocada
- **WHEN** a API sincroniza ou consulta os eventos corporativos do ticker
- **THEN** o cache `market_corporate_events/HGRU11` contém um único evento daquela competência, com a fonte oficial B3 prevalecendo quando disponível

#### Scenario: Duas fontes com a mesma exDate e valores arredondados diferentes
- **GIVEN** o mesmo dividendo de `PETR4` retornado pela B3 e pelo Yahoo com `amountPerShare` diferindo apenas no arredondamento
- **WHEN** o merge de eventos é persistido
- **THEN** um único evento é mantido e o valor por cota da B3 é o utilizado no cálculo

### Requirement: Ledger e TWR consomem a mesma série deduplicada de proventos
O motor de consolidação MUST usar a série canônica de proventos, já deduplicada por competência, tanto no ledger `dividendsSummary` quanto no cálculo de `totalDividendsBrl` e `profitabilityPct` de cada ativo listado e de cada classe listada.

#### Scenario: Rendimento de FII duplicado nas fontes não infla TWR nem ledger
- **GIVEN** `VISC11` com dois eventos brutos da mesma competência mensal e posição histórica de `360` cotas
- **WHEN** a carteira é reconciliada
- **THEN** o ledger registra um único pagamento daquela competência e o TWR do ativo e da classe `FIIs` incorpora esse rendimento uma única vez

### Requirement: Status Pago e A Receber preservado no resumo consolidado
O resumo `dividendsSummary.entries` MUST expor `status` `Pago` quando a data de pagamento for menor ou igual à data de corte e `A Receber` quando a data de pagamento for posterior. Totais de renda recebida MUST NOT incluir lançamentos `A Receber`.

#### Scenario: Dividendo de PETR4 com pagamento futuro
- **GIVEN** um evento de `PETR4` com `paymentDate` posterior à data de reconciliação e quantidade histórica elegível
- **WHEN** o BFF materializa `consolidated/summary`
- **THEN** o lançamento aparece com `status = A Receber`, entra em `upcomingTotalBrl` e fica de fora dos totais de renda já recebida

### Requirement: Paridade de Rentabilidade das classes listadas após reconciliação
Após `POST /api/v1/portfolio/reconcile`, `classSummaries[].profitabilityPct` das classes listadas (`FIIs`, `Ações BR`, `Stocks EUA`, `BDRs`, `Cripto`) MUST refletir o TWR da classe com proventos canônicos, fechamentos mensais e, quando aplicável, PTAX. A `variationPct` da classe permanece o retorno simples sobre o custo remanescente.

#### Scenario: Classe FIIs da carteira real após correção de proventos
- **GIVEN** a carteira real com posições de FIIs e série canônica de rendimentos mensais sem duplicata
- **WHEN** a API reconcilia a carteira
- **THEN** `classSummaries` de `FIIs` expõe `variationPct` próxima da variação de preço sobre o custo e `profitabilityPct` distinta, alinhada ao TWR da classe e sem o salto causado por rendimento contado duas vezes
