# Proposal: Experiência mapeada na inspeção do Comprei no Topo

## Why

A inspeção cruzou specs, código, Widgetbook, benches e a carteira autenticada. O produto já tem identidade, shell e login gate, mas números parecem oficiais sem serem, a privacidade vaza, o primeiro minuto trava e várias listas perdem a borda de leitura. Esta change reúne tudo o que foi mapeado.

## What Changes

- Raio-X, score da home, saúde da carteira e login deixam de exibir fundamento, retorno ou curva inventados. Dado ausente aparece como `—`.
- O 4º KPI passa a se chamar `Score Fundamentalista`. O Diagrama do Cerrado permanece nota de convicção `1–10`.
- Privacidade mascara valores pessoais que hoje continuam visíveis: heatmap, custo de Bens e Direitos, aportes e metas em reais, pesos e `Rent.`. Preço, P/L, P/VP, DY público e variação do dia permanecem visíveis.
- Login coloca o Google acima da dobra, usa a identidade grafite/papel e não mostra retorno de vitrine.
- No mobile, `Proventos` entra na barra inferior no lugar de `Explorar`. Carteira vazia oferece importar, lançar ou explorar.
- Mercado abre no maior peso da carteira, ou num índice se ela estiver vazia, e o gráfico sobe acima da dobra no telefone.
- Explorar mostra carregamento real e os filtros e colunas que a spec já pede. FIRE, Risco e IR ganham caminho de volta. FIRE usa o mesmo nome e o mesmo percentual em todas as telas.
- Listas voltam à borda: sparkline de ativos à direita, notícias à esquerda, pager compacto.
- Tipografia, `pt_BR`, alvos `44x44dp`, drawer `460px`, empty states, Widgetbook e restos de visitante/Obsidian entram no mesmo fechamento.

## Capabilities

### New Capabilities

- Nenhuma. Os ajustes entram em capabilities já existentes.

### Modified Capabilities

- `assets-and-custom-curves`: linha alinhada à direita, Raio-X sem fallback inventado, drawer e datas honestos.
- `portfolio-overview`: score, FIRE, pulso, KPI sem truncar e empty state de ação.
- `dividends-and-ledger`: heatmap mascarado e cobertura FIRE com o mesmo percentual da home.
- `explore-fire-and-tax`: screener completo, carga real, privacidade e tipografia de IR e FIRE.
- `risk-and-cerrado`: Selic de referência, saúde compartilhada e privacidade do aporte.
- `live-market-and-news-focus`: feed alinhado, manchetes antes do briefing, símbolo inicial e gráfico mobile.
- `list-pagination`: item na largura da lista e pager compacto.
- `shell-and-design-system`: pager intrínseco, privacidade pessoal, barra mobile com Proventos, toque, tipo e copy vigente.
- `auth-and-security`: login sem número de vitrine, CTA visível e identidade atual.
- `auth-and-sync`: sessão obrigatória, sem modo visitante.
- `app-branding-and-splash`: viewport web ativo e canvas da identidade no primeiro acesso.

## Impact

- **`comprei-no-topo-app`:** login, shell, Visão Geral, Ativos, Raio-X, Proventos, Mercado, Notícias, Explorar, Risco, FIRE, IR, pager e Widgetbook.
- **API:** o Raio-X consome perfil e demonstrativos já contratados. Esta change não abre pipeline novo. A prova da `Rent.` contra o Investidor10 permanece na change `portfolio-profitability-twr-engine`.
- **Fora de escopo:** reescrever o motor TWR, o pipeline oficial B3/BCB e a conciliação admin de proventos. Manchete sem título em português permanece no idioma da fonte; a UI não inventa tradução.
