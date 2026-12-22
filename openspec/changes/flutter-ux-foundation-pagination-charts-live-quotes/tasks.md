# Tasks: Fundação Flutter de Paginação, Gráficos e Cotações ao Vivo

## 1. Paginação de plataforma

- [x] 1.1 Criar o modelo de coleção paginada com lote 20, página atual, total e reset ao mudar filtro; verificar com teste unitário cobrindo 47 itens em 3 páginas e reset após troca de busca.
- [x] 1.2 Implementar `CntPager` para viewports `>= 768px` e a lista lazy com sentinela para `< 768px`; verificar com widget tests em 1200px (página 1 de 3, avançar) e 390px (anexar o segundo lote ao rolar).
- [x] 1.3 Exibir empty state com ação de limpar filtros quando o resultado paginado for vazio; verificar com widget test em que o pager some e o empty state aparece.

## 2. Linguagem visual dos gráficos

- [x] 2.1 Aplicar área com degradê e tooltip editorial alinhado à esquerda em `CntBenchmarkReturnChart` e `CntFocusHistoryChart`; verificar com widget test de que o modo Retorno % e o Focus renderizam preenchimento e tooltip com data/valores da coluna.
- [x] 2.2 Unificar o tooltip dos gráficos de barras analíticos para rótulo do período e séries da coluna, alinhados à esquerda; verificar com widget test em um gráfico de proventos ou DRE.
- [x] 2.3 Dar preenchimento sutil às sparklines da mesma cor da variação; verificar com widget test do painter/sparkline positivo e negativo.

## 3. Pulse de cotações da Visão Geral

- [x] 3.1 Disparar atualização de cotações a cada 15s enquanto a Visão Geral estiver visível, reusando `PortfolioLiveQuotesRequested`; verificar com teste de bloc/widget em que um segundo tick reaplica preços e variação diária.
- [x] 3.2 Pausar o pulse em background e retomar com fetch imediato ao voltar ao primeiro plano; verificar com teste que nenhum request ocorre enquanto pausado e que um request sai na retomada.
- [x] 3.3 Garantir que Previdência, Tesouro e Renda Fixa não mudam de preço pelo pulse; verificar com teste de valuation em que só ativos listados recebem `changePct`.

## 4. Integração

- [x] 4.1 Rodar `flutter analyze --no-pub` e `flutter test --no-pub` com 0 issues e 100% verde.

## Workflow follow-up

- Archive the change after the project's review requirements are satisfied.
- As changes seguintes MUST consumir o pager/lazy load e o pulse desta fundação.
