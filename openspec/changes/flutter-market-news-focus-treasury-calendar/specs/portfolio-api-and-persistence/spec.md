# Spec Delta: portfolio-api-and-persistence

## ADDED Requirements

### Requirement: Notícias paginadas no endpoint de mercado
`GET /api/market/news` e o alias `/api/v1/market/news` MUST aceitar `page` e `limit` além de `tickers`. A resposta MUST incluir `items`, `page`, `limit`, `total`, `cached` e `fetchedAt`. O teto fixo de 28 itens MUST deixar de ser o único recorte. A busca MUST considerar mais do que os 3 primeiros tickers da carteira, até o limite seguro já usado para quotes.

#### Scenario: Segunda página de notícias
- **GIVEN** o feed deduplicado tem 45 itens
- **WHEN** o cliente chama `GET /api/market/news?page=2&limit=20`
- **THEN** a API retorna os itens 21 a 40, `total = 45` e `page = 2`

### Requirement: Endpoint autenticado de calendário de mercado
A API MUST expor `GET /api/market/calendar` (e alias v1) autenticado, com filtros `from`, `to`, `tickers`, `category`, `page` e `limit`. Os itens MUST incluir data, título, categoria e ticker quando houver. Eventos macro sem ticker MUST ser retornados mesmo com filtro de carteira, salvo `portfolioOnly` estrito documentado.

#### Scenario: Calendário da carteira no mês corrente
- **GIVEN** um investidor autenticado com `WEGE3` na carteira
- **WHEN** o cliente chama `GET /api/market/calendar?tickers=WEGE3&from=2026-12-01&to=2026-12-31`
- **THEN** a resposta inclui eventos de `WEGE3` no intervalo e os eventos macro do mesmo período
- **AND** um cliente sem Bearer recebe `401`
