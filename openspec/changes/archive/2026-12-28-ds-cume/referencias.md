# Referências

Pesquisa de 27/12/2026. Cada item diz o que foi aproveitado. O que não tem fonte primária está marcado como **não verificado** e não sustenta nenhuma decisão sozinho.

## Sistemas de cor e tokens

| Fonte | O que traz | Onde entrou |
|---|---|---|
| [Linear: redesenho da interface](https://linear.app/now/how-we-redesigned-the-linear-ui) e [atualização recente](https://linear.app/now/behind-the-latest-design-refresh) | Tema gerado em LCH a partir de base, acento e contraste. Barra lateral mais apagada que o conteúdo. Menos divisores | D2, D5 |
| [Vercel Geist: cores](https://vercel.com/geist/colors) | Escala com papel fixo por passo: fundos, bordas, sólidos e textos | D2 |
| [Radix Colors: a escala](https://www.radix-ui.com/colors/docs/palette-composition/understanding-the-scale) | Doze passos. Três forças de borda. Passo de foco | D2, D4 |
| [Stripe: cores acessíveis](https://stripe.com/blog/accessible-color-systems) | Rampa em espaço perceptual para contraste previsível entre matizes | D2 |
| [Design Tokens (W3C), versão 2025.10](https://www.designtokens.org/tr/2025.10/) | Formato estável com cor em OKLCH e temas por resolvedor | D11, como possibilidade futura |
| [Material: tema escuro](https://m2.material.io/design/color/dark-theme) e [Atlassian: elevação](https://atlassian.design/foundations/elevation) | No escuro, a camada sobe por luminosidade, não por sombra | D6 |

## Movimento

| Fonte | O que traz | Onde entrou |
|---|---|---|
| [Carbon: movimento](https://carbondesignsystem.com/elements/motion/overview/) | Seis durações e curvas "produtiva" e "expressiva" | D7 |
| [Family: valores](https://benji.org/family-values) | Orçamento de encanto: ação rara ganha destaque, ação frequente quase não anima. Leitura do gráfico atualiza valor e variação juntos | D7, D10 |
| [Coinbase: RollingNumber](https://cds.coinbase.com/components/numbers/RollingNumber/) | Dígito rola para cima na alta e para baixo na queda. Exige algarismos tabulares | D9 |

## Gráficos

| Fonte | O que traz | Onde entrou |
|---|---|---|
| [Smashing: acessibilidade e desenho de gráficos](https://smashingmagazine.com/2024/02/accessibility-standards-empower-better-chart-visual-design) | 3:1 para marcas, 4,5:1 para rótulos. Rótulo direto no lugar de legenda. Forma e traço como segundo sinal | D10, D12 |
| [Carbon: paletas de dados](https://carbondesignsystem.com/data-visualization/color-palettes/) | Ordem categórica fixa. Divergente roxo e turquesa para taxas. No escuro, o passo mais claro é o maior valor | D2 |
| [Koyfin: notas de versão](https://www.koyfin.com/help/release-notes/v3-75-2025-updates/) | Painel de desvio em relação à alocação alvo | `CntDriftChart` |
| [Lightweight Charts: notas de versão](https://tradingview.github.io/lightweight-charts/docs/release-notes) | Versão 5 com vários painéis, marcadores e gradiente relativo | Onda 7 |
| [fl_chart: histórico](https://pub.dev/packages/fl_chart/changelog) | 1.3.2 é a mais recente e já é a do projeto. Raio na rosca, rótulo na barra, área com gradiente | Onda 5 |

## Flutter

| Fonte | O que traz | Onde entrou |
|---|---|---|
| [Impeller](https://docs.flutter.dev/perf/impeller) e [Wasm na Web](https://docs.flutter.dev/platform-integration/web/wasm) | A Web continua em Skia. Filtro por shader só funciona no Impeller | D6: sem desfoque |
| [Peso de fonte e eixo `wght`](https://docs.flutter.dev/release/breaking-changes/font-weight-variation) | `FontVariation` cobre peso, largura, inclinação e tamanho óptico | D3 |
| [alchemist](https://pub.dev/packages/alchemist) e [testes de imagem no Widgetbook](https://docs.widgetbook.io/glossary/golden-tests) | Sucessor do `golden_toolkit`, que foi descontinuado | D12 |

## Não verificado

- Detalhes de Robinhood, Mercury, Copilot Money, Monarch, Kubera, Revolut, Nubank e Trade Republic. Só há reconstruções de terceiros.
- `tnum` e `lnum` nas três fontes candidatas. A tarefa 0.1 confere nos arquivos.
- Realce interno de 1 px como convenção. É prática comum, sem especificação pública encontrada.
- Custo de sombra e de pulso de esqueleto no Flutter Web. A tarefa 9.5 mede.
- Par azul e laranja como alternativa para daltonismo. Não foi adotado.

## Verificação das fontes (tarefa 0.1)

A preencher.

| Fonte | Versão | `tnum` | `lnum` | Acentos pt-BR | Tamanho recortado |
|---|---|---|---|---|---|
| Bricolage Grotesque | | | | | |
