# Design: Contratos BFF por Classe de Ativo e Motores de Valuação

## Context

Veja `proposal.md` para motivação e escopo. Hoje o backend `.NET 10` (`comprei-no-topo-api`) retorna um `PortfolioAsset` homogêneo sem metadados de apresentação, sem separação nativa/BRL para USD, sem `dailyChangePct`, sem saldo líquido de IR e com dois pontos frágeis de cálculo: (1) `FixedIncomeYieldEngine` usa CDI constante e dias úteis sem feriados ANBIMA; (2) `TreasuryPriceService` depende exclusivamente do endpoint JSON `tesourodireto.com.br` que falha para títulos apenas-resgate (como `TESOURO-IPCA45`) ou sofre bloqueio de WAF no Cloud Run. Por consequência, o Flutter (`security_raiox_pane.dart`) supria lacunas com heurísticas locais (`dy = 5.5%`, `lpa`, `vpa`, `Score`) e exibia a mesma estrutura de ações para todas as classes.

## Goals / Non-Goals

**Goals:**
- Tornar o backend `.NET 10` a fonte única de verdade (BFF) para o contrato de exibição (`displayProfile`), métricas financeiras (nativo vs BRL, bruto vs líquido de IR) e variação diária (`dailyChangePct`).
- Alcançar alta precisão no motor de Renda Fixa e Previdência usando séries históricas reais do Banco Central (BCB SGS 12 para CDI diário e SGS 433 para IPCA mensal).
- Garantir resolução confiável de PU de resgate do Tesouro Direto para todos os títulos (ativos e encerrados para compra) via Tesouro Transparente CKAN + cache compartilhado.
- Eliminar 100% da lógica de adivinhação financeira e formatação hardcoded de moeda no `SecurityRaioXPane` do Flutter.

**Non-Goals:**
- Não alterar a estratégia de autenticação, allowlist, RBAC ou estrutura de coleções do Firestore nomeado.
- Não implementar cálculo fiscal de DARF/come-cotas avançado neste ciclo (o IR em Renda Fixa/Tesouro/Previdência será a alíquota regressiva padrão estimada sobre o rendimento positivo).
- Não criar novos endpoints REST desnecessários; manter compatibilidade retroativa evoluindo `PortfolioAsset` e `UpdateAssetValuationRequest` em `/api/v1/portfolio/*`.

## Decisions

### 1. `AssetDisplayProfile` embutido em `PortfolioAsset` (vs endpoint separado de Raio-X)
- **Decisão:** Embutir `AssetDisplayProfile DisplayProfile` diretamente no `PortfolioAsset` retornado por `GET /api/v1/portfolio` e `PUT /api/v1/portfolio/assets/{ticker}/valuation`, complementado por campos explícitos (`DailyChangePct`, `InvestedNative`, `BalanceNative`, `GrossProfitBrl`, `GrossProfitPct`, `EstimatedIrBrl`, `EstimatedIrRatePct`, `NetBalanceBrl`, `NetProfitBrl`, `NetProfitPct`).
- **Racional:** Evita round-trip extra ao clicar em cada ativo no Mestre-Detalhe do Flutter, mantém o snapshot offline/cache do `PortfolioBloc` consistente e permite que a lista lateral e o Raio-X consumam exatamente o mesmo contrato.
- **Alternativa considerada:** Criar `GET /api/v1/portfolio/assets/{ticker}/raiox`. Descartada por adicionar latência em cada clique de seleção no Master-Detail e duplicar lógica de consolidação.

```text
PortfolioAsset (BFF Contract)
├── Identidade: Id, Ticker, Name, AssetClass, Sector, Currency
├── DisplayProfile:
│   ├── ProfileKind: equities_br | fii | equities_intl | etf | fixed_income | treasury | crypto
│   ├── Flags: HasUnitPrice, HasQuantity, HasAvgPrice, HasDailyChange,
│   │          HasGrossAndNetYield, HasScore, HasValuation, HasMultiples,
│   │          HasDividends, HasAiAnalysis, HasLiveChart
│   └── Tabs: ["valuation", "multiples", "dividends_statement"] | ["statement"] | ...
├── Posicao & Multi-Moeda:
│   ├── Quantity, AvgPrice (nativo), CurrentPrice (nativo), DailyChangePct
│   ├── FxRate, InvestedNative, BalanceNative
│   └── InvestedBrl, BalanceBrl (bruto)
└── Rendimento Bruto & Liquido (RF / Previdencia / Tesouro):
    ├── GrossProfitBrl, GrossProfitPct
    ├── EstimatedIrRatePct, EstimatedIrBrl
    └── NetBalanceBrl, NetProfitBrl, NetProfitPct
```

### 2. Motor de Renda Fixa & Previdência com Série Histórica BCB (SGS 12 e SGS 433)
- **Decisão:** Criar um provedor de séries históricas macro no `Infrastructure` que busca e faz cache (em memória 12h + persistência opcional em `/market/snapshots/macro_series`) das séries públicas do Banco Central:
  - **SGS 12 (`bcdata.sgs.12`):** taxa CDI diária (% ao dia útil) desde `2018-01-01` até hoje. Cada entrada representa um dia útil bancário real ANBIMA — eliminando completamente o erro de feriados e o erro de CDI constante retroativo.
  - **SGS 433 (`bcdata.sgs.433`):** IPCA mensal (% ao mês) para curvas `ipca_plus` (composto pro-rata por dias úteis no mês + spread anual `252 DU`).
- **Cálculo de lotes e IR regressivo (Bruto + Líquido):**
  - Aportes são acompanhados por lotes cronológicos `(Date, PrincipalBrl, AccruedBrl)` (ou FIFO no resgate).
  - Para cada dia útil `d` presente na série SGS 12 entre o aporte e `asOfDate`:
    - `pct_cdi`: `fator = 1 + (cdiDailyPct / 100) * (rateValue / 100)`
    - `cdi_plus`: `fator = (1 + cdiDailyPct / 100) * Math.Pow(1 + rateValue / 100, 1.0 / 252.0)`
    - `prefixado`: `fator = Math.Pow(1 + rateValue / 100, 1.0 / 252.0)`
    - `ipca_plus`: `fator = ipcaDailyProRata(month) * Math.Pow(1 + rateValue / 100, 1.0 / 252.0)`
  - Em resgates (`Venda`/`Retirada`), aplica-se dedução proporcional (ou FIFO por lote) evitando saldos negativos.
  - **IR regressivo estimado:** calculado sobre o ganho positivo de cada lote remanescente conforme dias corridos desde o aporte (`<= 180d: 22.5%`, `<= 360d: 20.0%`, `<= 720d: 17.5%`, `> 720d: 15.0%`), zerado (`0%`) quando o ticker/nome indicar título isento (`LCI`, `LCA`, `CRI`, `CRA`, `DEBENTURE INCENTIVADA`).
  - Se a API do BCB estiver indisponível e não houver cache, mantém fallback gracioso para a taxa de referência anual atual (com calendário de dias úteis).
- **Alternativa considerada:** Manter tabela fixa de feriados ANBIMA com CDI único. Descartada porque não corrige a variação histórica da Selic/CDI (ex.: 2% em 2020 vs 13,75% em 2023 vs 10,5% em 2024 vs 14%+ em 2025/2026).

### 3. Limpeza explícita de `ManualBalanceBrl` em Previdência e Renda Fixa
- **Decisão:** Adicionar `bool ClearManualBalance = false` em `UpdateAssetValuationRequest`. Quando `ClearManualBalance == true`, o `UpdateAssetValuationUseCase` grava `ManualBalanceBrl = null`, fazendo o `PortfolioConsolidationEngine` voltar a calcular o saldo dinamicamente via `FixedIncomeYieldEngine` usando a `YieldCurve` configurada.
- No Flutter, o campo "Saldo atual manual em R$ (opcional)" só é pré-preenchido se `asset.manualBalanceBrl != null`; caso contrário abre vazio, e salvar com o campo vazio envia `clearManualBalance: true`.

### 4. Resolução resiliente de PU do Tesouro Direto (CKAN Tesouro Transparente)
- **Decisão:** Evoluir `TreasuryPriceService` para consultar duas fontes em ordem de confiabilidade:
  1. **Primária / Fallback oficial:** CSV de Dados Abertos do Tesouro Transparente (`PrecoTaxaTesouroDireto.csv`, via URL oficial do portal CKAN `tesourotransparente.gov.br`), parseando a data mais recente disponível por título (`Tipo Titulo` + `Data Vencimento` -> `PU Base Manha` / `PU Venda Manha`). Esse dataset inclui **todos** os títulos (inclusive encerrados para compra como `Tesouro IPCA+ 2045`, cujo PU de resgate continua sendo publicado diariamente).
  2. **Complemento intradiário:** `treasurybondsinfo.json` com headers HTTP completos (`User-Agent` compatível + `Accept-Language`) para títulos em negociação ativa.
  3. **Persistência compartilhada:** Salvar o mapa resultante no `ISharedMarketRepository` (`/market/snapshots/treasury`) com TTL de 12h, garantindo que reinícios de instância do Cloud Run nunca zerem os PUs do Tesouro.
  4. **Normalização flexível de aliases:** Normalizar tanto `TESOURO-IPCA45`, `TESOURO-IPCA-2045`, `TESOURO IPCA+ 2045` quanto `TESOURO-SELIC29` para uma chave canônica única.

### 5. Consolidação Multi-Moeda Estrita (USD vs BRL)
- **Decisão:** No `PortfolioConsolidationEngine`:
  - Para transações com `Currency == "USD"` (ex.: `Stocks EUA`, `REITs`, `ETFs Internacionais`):
    - Acumular `InvestedNative` em USD (`qty * unitPrice` ou `totalBrl` quando a transação importada gravou o total em USD sem conversão — detectável comparando `totalBrl` com `qty * unitPrice`: se `|totalBrl - qty * unitPrice| / (qty * unitPrice) < 0.05`, o valor registrado está em USD nativo).
    - `AvgPrice` é sempre em **moeda nativa** (`InvestedNative / Quantity`).
    - `CurrentPrice` é sempre em **moeda nativa** (USD para Stocks EUA).
    - `BalanceNative = Quantity * CurrentPrice`.
    - `BalanceBrl = BalanceNative * FxRate`.
    - `InvestedBrl`: se a transação já trouxe `TotalBrl` convertido em BRL, soma-se direto; se o valor da transação estava em USD nativo, converte-se pelo `FxRate` vigente (evitando a divisão absurda BRL / USD que gerou `+699,57%`).
    - `ProfitPct` é calculado de forma coerente na mesma moeda (`(BalanceBrl - InvestedBrl) / InvestedBrl * 100`).

## Risks / Trade-offs

- **[Rate limit / instabilidade temporária da API BCB SGS ou portal CKAN Tesouro Transparente]** → Cache em memória (12h) + persistência em Firestore (`/market/snapshots/treasury` e `/market/snapshots/macro`) + fallback gracioso para taxa atual de referência.
- **[Tamanho do CSV histórico do Tesouro Transparente (~25-40MB se baixar histórico completo desde 2002)]** → Usar leitura em stream linha a linha mantendo em memória apenas o registro de data mais recente por `(TipoTitulo, AnoVencimento)` (uso de RAM < 1 MB) e executar com timeout adequado + cache de 12h em Firestore.
- **[Transações legadas de Stocks EUA já gravadas no Firestore com `totalBrl` em USD]** → Heurística determinística na consolidação (`|totalBrl - qty * unitPrice| < 5%` quando `currency == "USD"` e `fxRate > 2`) garante correção automática na primeira reconciliação sem exigir reimportação manual do usuário.
- **[Compatibilidade retroativa de clientes Flutter antigos]** → Todos os novos campos em `PortfolioAsset` têm valores padrão seguros na desserialização JSON/Firestore (`fromJson` faz fallback de `displayProfile` por `assetClass` apenas se o campo estiver ausente em snapshots antigos antes da reconciliação).

## Migration Plan

1. Implementar e testar as mudanças no backend `.NET 10` (`comprei-no-topo-api`) com testes unitários cobrindo todos os cenários (RF histórico BCB, IR bruto/líquido, Previdência com limpeza de saldo manual, Tesouro IPCA45 via CKAN, Stocks USD/BRL e `AssetDisplayProfile`).
2. Atualizar `openspec/contracts/openapi.yaml` e `openspec/contracts/firestore-contract.json`.
3. Implementar o consumo declarativo no Flutter (`comprei-no-topo-app`), atualizando `PortfolioAssetEntity`, `PortfolioAssetModel`, `SecurityRaioXPane` e testes de widget/unitários.
4. Após deploy do backend, executar `POST /api/v1/portfolio/reconcile` para materializar os novos campos (`displayProfile`, `dailyChangePct`, `netBalanceBrl`, PU do Tesouro e USD/BRL corrigidos) no snapshot da carteira.
