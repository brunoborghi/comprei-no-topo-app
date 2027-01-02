# CntArrangedIncome

A análise de Proventos com um arranjo já gravado. É uma peça só do catálogo: a página é a de verdade, com uma carteira fictícia e sem rede.

![CntArrangedIncome no tema claro: a análise de Proventos com os blocos em cada largura permitida, em 1920, 1440 e 390 px](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-income-claro.png#only-light)
![CntArrangedIncome no tema escuro: a análise de Proventos com os blocos em cada largura permitida, em 1920, 1440 e 390 px](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-income-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangedincome%2Festados)

## Anatomia

1. **Recebido no ano:** fixo no alto, com os indicadores.
2. **Blocos**, montados ao rolar:

| Bloco | Larguras aceitas |
|---|---|
| Caminhos | Inteira |
| Proventos mensais | Meia, dois terços, inteira |
| Proventos anuais | Meia, dois terços, inteira |
| Proventos por classe | Todas |
| Maiores pagadores | Dois terços, inteira |
| Conferência com o arquivo | Meia, dois terços, inteira |
| Proventos de stocks | Meia, dois terços, inteira |

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Meia, e terço com dois terços, a 1920 px | Três combinações na mesma página |
| Mensais em dois terços, classes em um terço, a 1920 px | O anel cabe na coluna estreita |
| Anuais e classes em metades, a 1920 px | O par de mesma largura |
| Conferência em dois terços, a 1920 px | O bloco recolhível mais largo |
| Stocks em dois terços, a 1920 px | O mesmo, com o outro bloco |
| Dois terços ao lado de um terço, a 1440 px | O par numa janela menor |
| Inteira, com blocos ocultos, a 390 px | O celular, com a linha de ocultos no fim |

## Quando usar e quando não usar

Use para:

- conferir um gráfico de Proventos em cada largura que ele aceita.

Não use para:

- montar a tela: declare o bloco em `incomeSurface`;
- ver o modo aberto: esta prancha mostra o resultado, fora do modo.

## Acessibilidade

- **Teclado e leitor de tela:** os da página, na ordem do arranjo. Ver [CntArrangeBlocks](cnt-arrange-blocks.md).
- **Imagem parada:** a prancha não responde ao toque.

## Código

- Demonstração e história: [arrange_dividends.dart](../../../../lib/widgetbook/stories/arrange_dividends.dart)
- Blocos da tela: [dividends_surfaces.dart](../../../../lib/features/dividends/presentation/dividends_surfaces.dart)

## Relacionados

- [CntArrangedStatement](cnt-arranged-statement.md): o Extrato, da mesma área.

Conferido em 2027-01-02.
