# CntArrangedExplore

Duas abas de Explorar, o Comparador e os Alertas de preço, com um arranjo já gravado. É uma peça só do catálogo.

![CntArrangedExplore no tema claro: o Comparador e os Alertas de preço em meia, em um e dois terços e na largura total](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-explore-claro.png#only-light)
![CntArrangedExplore no tema escuro: o Comparador e os Alertas de preço em meia, em um e dois terços e na largura total](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arranged-explore-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangedexplore%2Festados)

## Anatomia

| Aba | Bloco | Larguras aceitas |
|---|---|---|
| Comparador | Comparar até 4 ativos | Um terço, meia, inteira. Não se oculta |
| Comparador | Indicadores | Inteira |
| Comparador | DY e ROE | Meia, dois terços, inteira |
| Alertas | Criar alerta de preço | Todas |
| Alertas | Seus alertas | Todas |

Sem a escolha dos ativos não há o que comparar: por isso ela não se oculta. Buscar ativos e Fundos imobiliários só participam da ordem das abas.

## Variantes

| Arranjo da prancha | O que conferir |
|---|---|
| Comparador: meia, um e dois terços, total | A escolha ao lado do gráfico, e o gráfico antes dela |
| Alertas: meia, um e dois terços, dois e um terço, total | O formulário e a lista em cada lado |

Todas a 1440 px.

## Quando usar e quando não usar

Use para:

- conferir os blocos do Comparador e dos Alertas em cada largura.

Não use para:

- montar a tela: declare o bloco em `exploreSurfaces`;
- ver o modo aberto: esta prancha mostra o resultado, fora do modo.

## Acessibilidade

- **Teclado e leitor de tela:** os da página, na ordem do arranjo. Ver [CntArrangeBlocks](cnt-arrange-blocks.md).

## Código

- Demonstração e história: [arrange_explore_fire_tax.dart](../../../../lib/widgetbook/stories/arrange_explore_fire_tax.dart)
- Blocos da tela: [explore_fire_tax_surfaces.dart](../../../../lib/features/explore_fire_tax/presentation/explore_fire_tax_surfaces.dart)

## Relacionados

- [CntArrangedFire](cnt-arranged-fire.md) e [CntArrangedTax](cnt-arranged-tax.md): as outras telas da mesma área.

Conferido em 2027-01-02.
