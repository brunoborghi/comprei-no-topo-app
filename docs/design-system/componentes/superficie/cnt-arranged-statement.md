# CntArrangedStatement

O Extrato com um arranjo já gravado. É uma peça só do catálogo, com uma carteira fictícia e sem rede.

![CntArrangedStatement no tema claro: o Extrato com o resumo e o que falta receber em meia, em um e dois terços e na largura inteira](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-statement-claro.png#only-light)
![CntArrangedStatement no tema escuro: o Extrato com o resumo e o que falta receber em meia, em um e dois terços e na largura inteira](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-statement-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangedstatement%2Festados)

## Anatomia

1. **Filtros:** fixos no topo.
2. **Resumo do extrato:** aceita meia, dois terços e inteira.
3. **A receber:** aceita todas as larguras.
4. **Proventos realizados:** sempre no fim.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Meia, a 1920 px | Os dois blocos lado a lado |
| A receber em um terço, antes do resumo, a 1920 px | A ordem trocada, com larguras diferentes |
| Inteira, a 1440 px | Um bloco por linha |

## Quando usar e quando não usar

Use para:

- conferir o resumo e o que falta receber em cada largura.

Não use para:

- montar a tela: declare o bloco em `statementSurface`;
- ver o modo aberto: esta prancha mostra o resultado, fora do modo.

## Acessibilidade

- **Teclado e leitor de tela:** os da página, na ordem do arranjo. Ver [CntArrangeBlocks](cnt-arrange-blocks.md).
- **Imagem parada:** a prancha não responde ao toque.

## Código

- Demonstração e história: [arrange_dividends.dart](../../../../lib/widgetbook/stories/arrange_dividends.dart)
- Blocos da tela: [dividends_surfaces.dart](../../../../lib/features/dividends/presentation/dividends_surfaces.dart)

## Relacionados

- [CntArrangedIncome](cnt-arranged-income.md): a análise de Proventos.

Conferido em 2027-01-02.
