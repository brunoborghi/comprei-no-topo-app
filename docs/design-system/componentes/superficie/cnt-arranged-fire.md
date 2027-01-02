# CntArrangedFire

A Independência financeira com um arranjo já gravado. É uma peça só do catálogo.

![CntArrangedFire no tema claro: a Independência financeira em meia, em um e dois terços, em dois terços e um e na largura total](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-fire-claro.png#only-light)
![CntArrangedFire no tema escuro: a Independência financeira em meia, em um e dois terços, em dois terços e um e na largura total](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-fire-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangedfire%2Festados)

## Anatomia

1. **Resposta e indicadores:** fixos no alto.
2. **Blocos:**

| Bloco | Larguras aceitas |
|---|---|
| Caminhos | Todas |
| Parâmetros e projeção | Meia, dois terços, inteira |
| Resultado, renda e composição | Meia, dois terços, inteira |
| Magic Number | Todas |

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Meia | Dois pares |
| Um e dois terços | O texto na coluna estreita, o gráfico na larga |
| Dois terços e um | O par invertido, com os gráficos inteiros abaixo |
| Total, com o resultado antes | Um bloco por linha, em outra ordem |

Todas a 1440 px.

## Quando usar e quando não usar

Use para:

- conferir a projeção e o resultado em cada largura.

Não use para:

- montar a tela: declare o bloco em `fireSurface`;
- ver o modo aberto: esta prancha mostra o resultado, fora do modo.

## Acessibilidade

- **Teclado e leitor de tela:** os da página, na ordem do arranjo. Ver [CntArrangeBlocks](cnt-arrange-blocks.md).

## Código

- Demonstração e história: [arrange_explore_fire_tax.dart](../../../../lib/widgetbook/stories/arrange_explore_fire_tax.dart)
- Blocos da tela: [explore_fire_tax_surfaces.dart](../../../../lib/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart). O nome Magic Number vem de [cnt_terms.dart](../../../../lib/core/copy/cnt_terms.dart).

## Relacionados

- [CntArrangedExplore](cnt-arranged-explore.md) e [CntArrangedTax](cnt-arranged-tax.md): as outras telas da mesma área.

Conferido em 2027-01-02.
