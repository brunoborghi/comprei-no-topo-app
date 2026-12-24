# Proposal: Mercado ao Vivo, Notícias, Focus, Tesouro, Fluxo B3 e Calendário

## Why

Mercado ao Vivo esconde a carteira numa fita de tickers sem classe nem preço, e a faixa macro tem só cinco índices fixos. Notícias sempre param em 28 itens. O Boletim Focus mistura taxas reais com medianas hardcoded. Tesouro e Fluxo B3 dividem a mesma aba. O calendário mostra quatro eventos constantes e não filtra pela carteira.

## What Changes

- Em Mercado ao Vivo, filtrar a carteira por classe e mostrar cotação e variação de cada papel.
- Tornar a faixa macro personalizável (índices, moedas, commodities e outros ativos de referência), com atualização animada no estilo home broker.
- Renomear `Notícias Reais` para `Notícias` e paginar o feed além do teto atual de 28.
- Fazer o Boletim Focus ler o snapshot macro ao vivo, com visão mais completa, cache e botão Atualizar.
- Separar Tesouro e Fluxo B3; deixar o Fluxo mais completo e cacheado.
- Substituir o calendário constante por agenda real, com filtro pela carteira e paginação.

## Capabilities

### New Capabilities

*(Nenhuma.)*

### Modified Capabilities

- `live-market-and-news-focus`: carteira filtrável, faixa macro personalizada, feed de notícias paginado, Focus ao vivo, calendário real.
- `dados-de-mercado-public-and-dumps`: Focus, Tesouro e Fluxo B3 passam a ser superfícies distintas, com cache visível e atualização manual.
- `portfolio-api-and-persistence`: `GET /api/market/news` MUST aceitar página; o calendário MUST ter endpoint autenticado em vez de lista local.

## Impact

- **`comprei-no-topo-app`:** `live_market_page.dart`, `news_focus_page.dart`, repositórios de mercado, cubit de inteligência, testes.
- **`comprei-no-topo-api`:** `NewsAndLogoService`, endpoint de notícias, novo endpoint de calendário, contratos OpenAPI. Fontes concretas (Yahoo/B3/BCB/dumps) reutilizam o que já existe; a escolha definitiva de origem permanece na outra frente.
- **Dependência:** fundação de paginação e pulse; hidratação de ativo novo da change de carteira melhora o filtro de notícias/calendário.
