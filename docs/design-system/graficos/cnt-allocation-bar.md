# CntAllocationBar

Mostra a alocação por classe numa barra de 100%, com a lista embaixo.

![CntAllocationBar no tema claro: normal, com a meta, em linha só com percentual, em linha no celular, classe escolhida, uma classe, sem dados e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-allocation-bar-claro.png#only-light)
![CntAllocationBar no tema escuro: normal, com a meta, em linha só com percentual, em linha no celular, classe escolhida, uma classe, sem dados e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-allocation-bar-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntallocationbar%2Festados)

**Pergunta que responde:** como meu dinheiro está dividido? É a mesma do anel, em menos espaço.

## Anatomia

1. **Barra**, com uma parte por classe, na cor fixa de cada uma e na ordem da tabela de classes.
2. **Barra da meta**, na variante `withTarget`: mais fina, logo abaixo, com a divisão desejada.
3. **Lista:** cor, classe, percentual e valor.
4. **Botão da tabela.**

O percentual é calculado da soma das partes.

**Variantes**

- **`CntAllocationBar`:** barra e lista com valor.
- **`CntAllocationBar.withTarget`:** acrescenta a barra da meta.
- **`CntAllocationBar.compact`:** só percentuais, sem valor e sem tabela. Serve a uma linha de card.

A barra usa duas peças comuns aos gráficos sem eixo de tempo. `CntChartItems` dá o teclado e o leitor de tela às partes. `CntChartData` troca o desenho pela tabela.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Barra e lista com valor e percentual |
| Com a meta embaixo | A segunda barra, para comparar posição a posição |
| Em linha, só percentual | A variante `compact` |
| Em linha, no celular | A mesma, com a lista em mais de uma linha |
| Classe escolhida | A parte cresce e as outras esmaecem |
| Uma classe | A barra inteira de uma cor |
| Sem dados | "Sem dados de alocação" |
| Carregando | O esqueleto da barra e da lista |
| Valores ocultos | O dinheiro some da lista. Barra e percentuais ficam. Sem exemplo no catálogo |

## Estados

| Estado | O que muda |
|---|---|
| Parte em foco | Cresce na altura |
| Parte escolhida | O mesmo, fixo. Outro toque na mesma parte devolve nulo em `onSelected` |

## Quando usar e quando não usar

Use para:

- a divisão por classe no celular, em card ou em cabeçalho;
- comparar a divisão atual com a desejada, de relance.

Não use para:

- o tamanho exato do desvio: use [CntDriftChart](cnt-drift-chart.md);
- o peso de cada ativo: use [CntTreemap](cnt-treemap.md).

## Conteúdo

- Para o leitor de tela, o resumo começa por "A maior parte é". Com meta, por "A mais distante da meta é" ou "Todas estão na meta".

## Acessibilidade

- **Teclado:** as setas trocam de parte; Home e End vão às pontas; Enter escolhe; Esc solta.
- **Leitor de tela:** lê o resumo e cada parte.
- **Tabela:** o botão "Ver dados do gráfico", menos na variante `compact`.
- **Cor:** em alto contraste, cada classe ganha um padrão.
- **Movimento:** não tem entrada.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `stackGap` e o grupo `pattern`.
- [Cor de dado](../fundamentos/_gerado/data.md): `assetClass`.
- [Opacidade](../fundamentos/_gerado/opacity.md): `dimmed`.

## Código

- Componente: [cnt_allocation_bar.dart](../../../lib/core/widgets/cnt_allocation_bar.dart)
- História: [chart_new_a_stories.dart](../../../lib/widgetbook/stories/chart_new_a_stories.dart)

```dart
CntAllocationBar(
  parts: const [
    CntAllocationPart(label: 'Ações BR', value: 60),
    CntAllocationPart(label: 'FIIs', value: 40),
  ],
  selected: selected,
  onSelected: choose,
)
```

## Relacionados

- [CntAllocationDonutChart](cnt-allocation-donut-chart.md): a mesma pergunta num anel.

Conferido em 2027-01-02.
