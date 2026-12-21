# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Série histórica oficial de câmbio USD/BRL via BCB PTAX (`SGS 1`)
A API `.NET 10` MUST obter e cachear a série histórica oficial da taxa de câmbio USD/BRL do Banco Central (PTAX `bcdata.sgs.1`) e utilizá-la como fonte primária de câmbio histórico mensal no cálculo de Rentabilidade TWR em reais de ativos em `USD` (`Stocks EUA`), com fallback para `USDBRL=X` caso o BCB esteja indisponível.

#### Scenario: Cálculo de TWR em BRL para Stock EUA usando PTAX oficial do BCB
- **GIVEN** uma posição de `GOOG` (`currency = USD`) comprada em 2022 e a série histórica da PTAX BCB (`SGS 1`) disponível
- **WHEN** o motor reconcilia a carteira
- **THEN** o TWR em BRL utiliza o fechamento mensal oficial da PTAX BCB para cada mês desde a compra até o mês atual sem depender de `USDBRL=X` do Yahoo

### Requirement: Coleta oficial e gratuita de proventos B3 (Ações e FIIs) com cache em `market_corporate_events`
A API `.NET 10` MUST consultar os endpoints públicos oficiais da B3 para dividendos, JCP e rendimentos de FIIs como fonte primária de eventos corporativos de ativos B3 (mesclando com Yahoo/Brapi/Dumps sem duplicar), persistindo os eventos consolidados em `market_corporate_events/{ticker}` no Firestore compartilhado.

#### Scenario: FII B3 (`HGRU11`) com rendimentos mensais omitidos pelo Yahoo
- **GIVEN** o ticker `HGRU11` (`FIIs`) cujos proventos mensais não constam no Yahoo Finance nem no Brapi Free
- **WHEN** a API sincroniza ou consulta eventos corporativos para `HGRU11`
- **THEN** os rendimentos mensais oficiais da B3 (com `exDate`, `paymentDate` e `amountPerShare`) são retornados, persistidos em `market_corporate_events/HGRU11` e contabilizados no `totalDividendsBrl` e `profitabilityPct` (TWR)

### Requirement: Fechamentos mensais oficiais B3 via COTAHIST persistidos em `market_monthly_closes`
A API `.NET 10` MUST suportar o parsing em stream dos arquivos oficiais **B3 COTAHIST** (`COTAHIST_A{ANO}.ZIP` / `COTAHIST_D{DATA}.ZIP`) para extrair o preço de fechamento mensal oficial de tickers B3 (Ações, FIIs, BDRs, ETFs), persistindo-os na coleção global `market_monthly_closes/{ticker}` no Firestore compartilhado para consumo instantâneo pelo motor de Rentabilidade TWR.

#### Scenario: Parsing de arquivo COTAHIST da B3 para fechamentos mensais
- **GIVEN** registros de pregão no layout posicional oficial COTAHIST da B3 contendo `HGRU11` e `PETR4` em múltiplos dias do mês
- **WHEN** o parser processa o arquivo em stream
- **THEN** apenas o preço de fechamento do último pregão de cada mês (`yyyy-MM`) é retido por ticker e salvo em `market_monthly_closes/{ticker}`

### Requirement: Sincronização administrativa de dados oficiais (`POST /api/v1/admin/market/sync-official`)
A API `.NET 10` MUST expor o endpoint `POST /api/v1/admin/market/sync-official` restrito a usuários `admin` (ou token de automação configurado) para sincronizar PTAX BCB, Proventos B3 e Fechamentos COTAHIST no Firestore `/market/*` de forma assíncrona ao clique de reconciliação do usuário.

#### Scenario: Execução de sincronização oficial por administrador
- **GIVEN** uma requisição autenticada com role `admin` para `POST /api/v1/admin/market/sync-official` informando uma lista de tickers B3 e anos COTAHIST
- **WHEN** a sincronização é executada
- **THEN** a API atualiza PTAX BCB, grava proventos B3 em `market_corporate_events/{ticker}` e fechamentos mensais em `market_monthly_closes/{ticker}`, retornando um resumo com a contagem de registros atualizados
