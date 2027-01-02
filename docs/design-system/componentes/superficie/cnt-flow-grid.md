# CntFlowGrid

Uma grade que decide quantas colunas cabem. Os itens de uma linha têm a mesma altura.

![CntFlowGrid no tema claro: três colunas, duas colunas com sobra, sobra dividindo a linha e uma coluna no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-flow-grid-claro.png#only-light)
![CntFlowGrid no tema escuro: três colunas, duas colunas com sobra, sobra dividindo a linha e uma coluna no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-flow-grid-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntflowgrid%2Festados)

## Anatomia

1. **Itens** (`children`), da esquerda para a direita.
2. **Vão** entre as colunas (`gap`) e entre as linhas (`rowGap`).

## Variantes

| Parâmetro | Quando usar |
|---|---|
| `minItemWidth` | Sempre. É a menor largura em que o item se lê, e cresce com o tamanho do texto |
| `maxColumns` | Quando muitas colunas espalhariam demais o conteúdo |
| `fillLastRow` | Quando a última linha incompleta deve ocupar a largura toda |
| `rowGap` | Para um ritmo diferente do espaço entre seções, que é o padrão |

## Estados

| Estado | O que muda |
|---|---|
| Área larga | Mais colunas, até `maxColumns` |
| Área estreita | Uma coluna |
| Mudança de largura | Os itens mudam de lugar e não perdem o que tinham |

A conta usa a largura da área, e não a da janela: a mesma grade cabe na página e no painel.

## Quando usar e quando não usar

Use para:

- cards do mesmo tipo, em número que varia.

Não use para:

- duas peças com proporção definida: use [CntEqualHeightRow](cnt-equal-height-row.md);
- blocos que a pessoa reordena: use [CntArrangeBlocks](cnt-arrange-blocks.md);
- linhas de dados comparáveis: use uma tabela.

Numa lista que muda, dê uma chave a cada item. Chave repetida é erro de desenvolvimento.

## Acessibilidade

- **Teclado:** a grade não recebe foco. A ordem do Tab é a dos itens.
- **Leitor de tela:** os itens são lidos na ordem em que foram dados.
- **Texto ampliado:** a largura mínima cresce junto, e a grade perde colunas antes de apertar o texto.

## Tokens

- [Espaço](../../fundamentos/_gerado/space.md): `x6` entre as colunas. [Densidade](../../fundamentos/_gerado/density.md): `sectionGap` entre as linhas.

## Código

- Componente: [cnt_flow_grid.dart](../../../../lib/core/widgets/cnt_flow_grid.dart)
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
CntFlowGrid(
  minItemWidth: 280,
  maxColumns: 3,
  children: cards,
)
```

## Relacionados

- [CntEqualHeightRow](cnt-equal-height-row.md): uma linha só, que não quebra.

Conferido em 2027-01-02.
