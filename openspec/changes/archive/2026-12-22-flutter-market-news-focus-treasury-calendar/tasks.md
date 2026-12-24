# Tasks: Mercado ao Vivo, Notícias, Focus, Tesouro, Fluxo B3 e Calendário

## 1. Contratos de API

- [x] 1.1 Fazer `GET /api/market/news` (e alias v1) aceitar `page` e `limit`, devolver `items`, `page`, `limit`, `total`, `cached`, `fetchedAt` e deixar de cortar em 28; verificar com teste de API em que 45 itens na página 2 devolvem os itens 21–40.
- [x] 1.2 Ampliar a busca de notícias além dos 3 primeiros tickers, até o teto seguro de quotes; verificar com teste em que o 4º ticker da carteira entra na consulta.
- [x] 1.3 Expor `GET /api/market/calendar` autenticado com `from`, `to`, `tickers`, `category`, `page`, `limit`; verificar com teste `401` sem Bearer e com teste de eventos de `WEGE3` + macro no intervalo.
- [x] 1.4 Atualizar `openspec/contracts/openapi.yaml` para notícias paginadas e o novo calendário; verificar que o documento descreve os parâmetros `page`/`limit` e a rota `/api/market/calendar`.

## 2. Mercado ao Vivo

- [x] 2.1 Filtrar a carteira por classe e mostrar cotação e variação em cada chip; verificar com widget test em que FIIs escondem ações e cada FII visível mostra preço.
- [x] 2.2 Persistir a faixa macro personalizável com padrão IBOV, S&P 500, Dólar, IFIX e BTC; verificar com teste em que Nasdaq substitui BTC e a escolha permanece ao reabrir a tela.
- [x] 2.3 Isolar o flash de direção da faixa para não reconstruir o gráfico; verificar com widget test em que uma cotação nova anima só o strip.

## 3. Notícias, Focus, Tesouro, Fluxo e Calendário

- [x] 3.1 Renomear a aba para `Notícias` e paginar o feed com o contrato de plataforma; verificar com widget test em que a 2ª página desktop mostra o próximo lote e o total não fica em 28.
- [x] 3.2 Ler Focus de `GET /api/market/macro`, com origem, horário e Atualizar; verificar com widget test em que Selic 2026 diferente de 12,25 aparece e a constante antiga some.
- [x] 3.3 Separar `Tesouro` e `Fluxo B3`, com período, cache e Atualizar no Fluxo; verificar com widget test em que abrir Fluxo não lista títulos do Tesouro.
- [x] 3.4 Carregar o calendário do endpoint real, com filtro de carteira e paginação; verificar com widget test em que `Somente minha carteira` mantém `WEGE3` + macro e esconde emissores de fora.

## 4. Integração

- [x] 4.1 Rodar `flutter analyze --no-pub`, `flutter test --no-pub` e os testes da API com 0 issues e 100% verde.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- Implementar depois de `flutter-ux-foundation-pagination-charts-live-quotes`. Reusar hidratação de ativo novo de `flutter-portfolio-assets-dividends-depth` quando o filtro de notícias/calendário depender de eventos do ticker.
