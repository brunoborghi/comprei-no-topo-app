# CntMarketArrange

O Mercado ao vivo e uma seção do Panorama no modo Organizar. É uma peça só do catálogo, e o conteúdo dos blocos é um texto de exemplo.

![CntMarketArrange no tema claro: a ordem padrão do Mercado e de uma seção do Panorama, na tela larga e no celular, com o modo Organizar aberto](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-market-arrange-claro.png#only-light)
![CntMarketArrange no tema escuro: a ordem padrão do Mercado e de uma seção do Panorama, na tela larga e no celular, com o modo Organizar aberto](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-market-arrange-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntmarketarrange%2Festados)

## Anatomia

| Bloco do Mercado | Larguras aceitas |
|---|---|
| Gráfico e carteira. No celular, dois blocos: Gráfico e Carteira | Inteira |
| Busca de ativo | Meia, dois terços, inteira |
| Referências | Meia, dois terços, inteira |
| Caminhos | Todas |
| Brasil no exterior | Meia, dois terços, inteira |

Na seção de indicadores do Panorama, os blocos são os indicadores macroeconômicos e a curva de juros, com as abas acima.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Mercado, tela larga | Referências, Caminhos, Busca, Gráfico e carteira, Brasil no exterior |
| Mercado, celular | O gráfico abre a tela |
| Panorama, tela larga e celular | As abas com alça e os dois blocos |

O Mercado tem uma ordem padrão para o celular e outra para a tela larga.

## Quando usar e quando não usar

Use para:

- conferir a ordem padrão e as larguras ao mudar um bloco do Mercado ou do Panorama.

Não use para:

- montar a tela: declare o bloco em `marketSurface` ou `panoramaSurface`;
- conferir o gráfico de velas: aqui ele é só um texto.

## Acessibilidade

- **Teclado, leitor de tela e alvos:** os de [CntArrangeBoard](cnt-arrange-board.md).

## Código

- Demonstração e história: [arrange_market_news.dart](../../../../lib/widgetbook/stories/arrange_market_news.dart)
- Blocos das telas: [market_news_surfaces.dart](../../../../lib/features/market_news/presentation/market_news_surfaces.dart)

## Relacionados

- [CntArrangeBlocks](cnt-arrange-blocks.md): a peça que monta estes blocos.

Conferido em 2027-01-02.
