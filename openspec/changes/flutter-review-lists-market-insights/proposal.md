# Proposal: Revisão de listas, mercado, Focus, calendário e carregamento

## Why

A revisão do app na identidade nova mostrou atrito de leitura e dados incompletos: listas longas demais, pager apertado, cards que não ocupam a largura, faixa de referência que não aplica, Focus sem 2028/2029, calendário só com Copom, fluxo B3 sem leitura e telas que esperam a rede com um spinner genérico.

## What Changes

- Remover as linhas do header e da faixa da marca no chrome.
- `Meus Ativos` deixa de paginar, sobe a tipografia da lista para o piso da identidade e tira as faixas `Outros Ativos` e `Importar / Exportar`. Esses atalhos permanecem no `⌘K` e no menu da conta.
- O pager passa a usar fonte menor, janela de páginas numeradas e seletor de quantidade por página. O lote padrão cai de 20 para 10.
- `Risco e Metas` organiza os cards de KPI na largura útil, inclusive em viewport médio.
- O filtro da carteira em `Mercado ao Vivo` deixa de paginar e mostra só ticker e variação: do dia com o mercado aberto, do último fechamento com o mercado fechado.
- A faixa de referência aplica a seleção, busca as cotações escolhidas e permanece utilizável com o gráfico aberto.
- O feed de notícias pagina o total real devolvido pela API, sem prender o badge no teto de uma página.
- O Boletim Focus mostra 2026, 2027, 2028 e 2029 quando o snapshot trouxer esses anos, com cards menos apertados.
- O calendário pede os tickers da carteira e passa a incluir Copom, Fed, balanços e datas-com.
- `Fluxo B3` ganha leitura do período: saldo por perfil, sequência e comparação com o intervalo anterior.
- Requisições pendentes usam componente de carregamento e skeletons no lugar do spinner solto.

## Capabilities

### New Capabilities

- Nenhuma. Os ajustes entram em capabilities já existentes.

### Modified Capabilities

- `list-pagination`: lote padrão 10, seletor de quantidade por página, janela de páginas e exceções sem paginação em `Meus Ativos` e no filtro da carteira do mercado ao vivo.
- `shell-and-design-system`: chrome sem as linhas do header; pager com fonte menor; skeletons e estado de carregamento nas superfícies que esperam rede.
- `assets-and-custom-curves`: lista de ativos sem paginação, tipografia maior e sem as faixas duplicadas de importação e outros ativos.
- `live-market-and-news-focus`: chips da carteira, faixa de referência, notícias, Focus e calendário.
- `risk-and-cerrado`: grade dos cards de KPI em `Risco e Metas`.
- `dados-de-mercado-public-and-dumps`: Focus com 2028 e 2029; Fluxo B3 com insights do período.
- `portfolio-api-and-persistence`: macro Focus com horizontes 2028/2029 e calendário com as origens além do Copom.
- `explore-fire-and-tax`: o cenário do Buscador acompanha o lote padrão 10.

## Impact

- **`comprei-no-topo-app`:** shell, pager, lista de ativos, risco, mercado ao vivo, notícias, Focus, calendário, fluxo B3 e estados de carregamento.
- **API `.NET 10`:** `GET /api/market/macro` passa a expor 2028 e 2029; `GET /api/market/calendar` precisa devolver as origens que hoje não entram; o cliente passa a enviar os tickers da carteira.
- **Regras Firestore:** fora desta change. A correção de `textScale`, `highContrast` e `reduceMotion` ficou na change de identidade.
- **Fora de escopo:** redesenho das 9 seções além destes pontos, Widgetbook Cloud e publicação das regras Firestore.
