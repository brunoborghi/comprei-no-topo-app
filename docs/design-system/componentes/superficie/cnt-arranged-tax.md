# CntArrangedTax

O Imposto de Renda com um arranjo já gravado. É uma peça só do catálogo.

![CntArrangedTax no tema claro: o Imposto de Renda em meia, em um e dois terços, em dois terços e um e na largura total](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-tax-claro.png#only-light)
![CntArrangedTax no tema escuro: o Imposto de Renda em meia, em um e dois terços, em dois terços e um e na largura total](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-tax-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangedtax%2Festados)

## Anatomia

| Bloco | Larguras aceitas |
|---|---|
| Período | Todas |
| Caminhos | Todas |
| Passos da declaração | Inteira. Não se oculta |
| Recursos da Receita | Todas |

Os três passos são uma sequência. Por isso ficam num bloco só, e os outros mudam de lugar em volta dele.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Meia | Período ao lado dos recursos |
| Um e dois terços | O período na coluna estreita |
| Dois terços e um | O contrário |
| Total, com os recursos antes | Um bloco por linha, em outra ordem |

Todas a 1440 px.

## Quando usar e quando não usar

Use para:

- conferir os blocos do Imposto de Renda em cada largura.

Não use para:

- montar a tela: declare o bloco em `taxSurface`;
- ver o modo aberto: esta prancha mostra o resultado, fora do modo.

## Acessibilidade

- **Teclado e leitor de tela:** os da página, na ordem do arranjo. Ver [CntArrangeBlocks](cnt-arrange-blocks.md).

## Código

- Demonstração e história: [arrange_explore_fire_tax.dart](../../../../lib/widgetbook/stories/arrange_explore_fire_tax.dart)
- Blocos da tela: [explore_fire_tax_surfaces.dart](../../../../lib/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart)

## Relacionados

- [CntArrangedExplore](cnt-arranged-explore.md) e [CntArrangedFire](cnt-arranged-fire.md): as outras telas da mesma área.

Conferido em 2027-01-02.
