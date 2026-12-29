# Design: Pipeline Oficial e Gratuito de Dados de Mercado (BCB PTAX + Proventos B3 + COTAHIST)

## Context

Veja `proposal.md` para motivação. O plano gratuito da Brapi restringe proventos/fundamentos a 4 tickers de teste, e o Yahoo Finance omite a maior parte dos rendimentos de FIIs B3 e JCP de ações brasileiras. O backend `.NET 10` já possui o motor `PortfolioProfitabilityEngine`, o cache compartilhado `ISharedMarketRepository` no Firestore e o `TreasuryPriceService` consumindo BCB SGS 12/433 e Tesouro Transparente CKAN. Esta Onda 1 preenche 100% das lacunas de dados históricos para Rentabilidade TWR usando exclusivamente fontes primárias oficiais gratuitas (R\$ 0/mês).

## Goals / Non-Goals

**Goals:**
- Obter câmbio histórico oficial USD/BRL do Banco Central (**BCB SGS 1 — PTAX**) para TWR de Stocks EUA em BRL.
- Obter proventos históricos oficiais de **100% das Ações BR e FIIs** diretamente dos endpoints públicos da **B3** (`listedCompaniesProxy` e `fundsProxy`), persistindo em `market_corporate_events/{ticker}`.
- Obter fechamentos mensais oficiais de **100% da B3** diretamente do arquivo oficial **B3 COTAHIST** em leitura streaming de baixa memória, persistindo em `market_monthly_closes/{ticker}`.
- Permitir sincronização diária automática via endpoint administrativo `POST /api/v1/admin/market/sync-official` + workflow agendado no GitHub Actions (21h BRT).
- Fazer o `ReconcilePortfolioUseCase` ler primeiro do Firestore (`/market/monthly_closes/*` e `/market/corporate_events/*`) para execução rápida e determinística.

**Non-Goals:**
- Não inclui nesta Onda 1 o parser de demonstrações financeiras CVM (DFP/ITR para DRE 5 anos / LPA / VPA — planejado para a Onda 2).
- Não exige nenhuma alteração no aplicativo Flutter (o BFF já entrega `profitabilityPct`, `totalDividendsBrl` e `classSummaries` no mesmo contrato).

## Decisions

### 1. BCB PTAX (`bcdata.sgs.1`) como Câmbio Histórico Primário
- **Decisão:** Adicionar `GetHistoricalMonthlyPtaxUsdBrlAsync(CancellationToken ct)` em `ITreasuryPriceProvider` / `TreasuryPriceService`, consultando `https://api.bcb.gov.br/dados/serie/bcdata.sgs.1/dados?formato=json&dataInicial=01/01/2018&dataFinal={today}` e retendo o último fechamento PTAX de cada mês (`yyyy-MM`), cacheado por 12h em memória.
- **Racional:** É a taxa oficial brasileira usada por Receita Federal e consolidadores (Investidor10/Kinvo), gratuita, sem rate-limit agressivo e muito mais confiável que `USDBRL=X` do Yahoo.

### 2. Proventos Oficiais B3 (Ações + FIIs) em `B3OfficialMarketDataService`
- **Decisão:** Criar `CompreiNoTopo.Infrastructure/Market/B3OfficialMarketDataService.cs` encapsulando:
  - **FIIs (`*11` de fundos):** `GET https://sistemaswebb3-listados.b3.com.br/fundsProxy/fundsCall/GetListedSupplementFunds/{base64(json)}` (identificando o `acronym` de 4 letras, ex.: `HGRU`, `VISC`, `MCCI`, `BTLG`, `PMLL`, `VGIP`, `XPLG`, `GARE`), extraindo `cashDividends` (`lastDatePrior` -> `ExDate`, `paymentDate`, `rate` -> `AmountPerShare`, `label` -> `Rendimento`).
  - **Ações BR (`PETR4`, `BBSE3`, `UNIP6`, `B3SA3`, `ITSA4`, `BBAS3`, `KLBN4`, etc.):** consultar `GetInitialCompanies` / `GetListedSupplementCompany` + `GetListedCashDividends` pelo prefixo do ticker / `issuingCompany` (`PETR`, `BBSE`, `UNIP`, `B3SA`, `ITSA`, `BBAS`, `KLBN`, `VAMO`, `AURE`), extraindo `cashDividends` (`DIVIDENDO` / `JCP`) e `stockDividends` (`DESDOBRAMENTO` / `BONIFICACAO`).
  - **Mesclagem resiliente:** `MarketProxyService.GetCorporateEventsAsync` passa a consultar `B3OfficialMarketDataService` para tickers B3 e mesclar (deduplicando por `exDate + kind`) com os eventos de Yahoo/Brapi/Dumps, gravando o resultado unificado em `market_corporate_events/{ticker}` no Firestore (TTL 24h).

### 3. Parser Streaming B3 COTAHIST (`COTAHIST_A{ANO}.ZIP`)
- **Decisão:** Implementar `ParseCotahistStream(Stream textStream, IReadOnlySet<string>? filterTickers)` em `B3OfficialMarketDataService`:
  - Layout posicional fixo oficial da B3 (245 bytes por linha, registro `TIPREG == "01"`):
    - Data pregão: `[2..10]` (`yyyyMMdd`)
    - Código BDI: `[10..12]` (`02` lote padrão, `12` FIIs, `14` ETFs, `78`/`96` fracionário/BDR — aceitar `02`, `12`, `14`, `78`)
    - Ticker (`CODNEG`): `[12..24]` trimmed
    - Preço fechamento (`PREULT`): `[108..121]` dividido por `100.0`
  - Manter em memória apenas `(DateOnly LastDay, double Close)` por `(Ticker, yyyy-MM)` — streaming de um ZIP anual inteiro (~15 MB compactado) usa `< 5 MB` de RAM e roda em ~1–2 segundos!
  - Persistir em `market_monthly_closes/{ticker}` no Firestore (`ISharedMarketRepository.GetCachedMonthlyClosesAsync` / `SaveCachedMonthlyClosesAsync`).

### 4. Endpoint `POST /api/v1/admin/market/sync-official` + GitHub Actions Diário
- **Decisão:** Expor `POST /api/v1/admin/market/sync-official` em `AdminEndpoints.cs` aceitando `{ tickers: string[], years: int[], syncCotahist: bool, syncDividends: bool, syncPtax: bool }`.
- Autenticação: aceita policy `AdminInvestor` **ou** header `X-Sync-Secret` correspondendo à env var `MARKET_SYNC_SECRET` (para o workflow GitHub Actions executar 1x/dia às 21h BRT sem precisar de token OAuth interativo!).

## Risks / Trade-offs

- **[Endpoints públicos da B3 exigem `User-Agent` de navegador e parâmetros em Base64]** → Configurar `HttpClient` dedicado com `User-Agent` padrão e timeouts curtos (6s), com fallback gracioso para Yahoo/Brapi caso a B3 esteja em manutenção.
- **[URL direta do `COTAHIST_A{ANO}.ZIP` da B3 pode oscilar em horário comercial]** → Executar o workflow GitHub Actions às 21h BRT (após fechamento) com retry exponencial e manter o último snapshot válido em `market_monthly_closes/{ticker}` no Firestore sem apagar histórico antigo.
- **[Mapeamento de ticker B3 -> `issuingCompany` (ex.: `PETR4` -> `PETR`, `KLBN11` -> `KLBN`)]** → Extrair o radical alfabético de 4 letras (`Regex ^[A-Z]{4}`) com cache em memória do lookup da B3.

## Migration Plan

1. Implementar `B3OfficialMarketDataService`, `GetHistoricalMonthlyPtaxUsdBrlAsync`, `market_monthly_closes` em `FirestoreSharedMarketRepository`, integração em `MarketProxyService`/`ReconcilePortfolioUseCase` e endpoint `POST /api/v1/admin/market/sync-official`.
2. Validar com testes unitários cobrindo layout posicional COTAHIST, parsing JSON B3 FIIs/Ações, PTAX BCB e merge sem duplicação.
3. Adicionar `.github/workflows/sync-official-market-data.yml` no `comprei-no-topo-api`.
4. Após deploy, acionar `POST /api/v1/admin/market/sync-official` para os tickers da carteira e rodar `POST /api/v1/portfolio/reconcile`.
