# CntAllocationDonutChart

Mostra como o dinheiro se divide entre as classes, num anel com o total no centro.

![CntAllocationDonutChart no tema claro: normal com a lista, uma classe só, valores ocultos, vazio, carregando e uma classe escolhida com metas](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-allocation-donut-chart-claro.png#only-light)
![CntAllocationDonutChart no tema escuro: normal com a lista, uma classe só, valores ocultos, vazio, carregando e uma classe escolhida com metas](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-allocation-donut-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntallocationdonutchart%2Festados)

**Pergunta que responde:** como meu dinheiro está dividido?

## Anatomia

1. **Anel**, com uma fatia por classe, na cor fixa de cada uma. A ordem é sempre a da tabela de classes.
2. **Centro:** "Total" e o valor. Com uma fatia em foco, o nome da classe, o percentual e o valor.
3. **Marca da meta**, opcional: um traço por fora do anel, onde a fatia terminaria se estivesse na meta.
4. **Lista**, com `showList`: cor, classe, percentual e valor. Fica ao lado a partir de 480 px e embaixo em largura menor.

Classe sem saldo não entra. Duas ou mais classes abaixo de 1,5% se somam em "Outros". Uma só mantém o nome.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Seis classes, com a lista. Cripto e ETFs, as duas pequenas, viram "Outros" |
| Um ponto | Uma classe com 100%: o anel inteiro |
| Valores ocultos | O dinheiro some do centro e da lista. Os percentuais ficam |
| Vazio | O aviso de gráfico sem dados |
| Carregando | O esqueleto do anel |
| Classe escolhida, com metas e sem lista | A fatia cresce, as outras esmaecem, e as marcas de meta aparecem |
| Lacuna, plano, negativo e 250 pontos | Não se aplicam: não é uma série no tempo |

## Estados

| Estado | O que muda |
|---|---|
| Ponteiro sobre a fatia | A fatia cresce e o centro passa a falar dela |
| Fatia escolhida | O mesmo, fixo. Outro toque na mesma fatia solta |
| "Outros" em foco | Fica só no gráfico. Não é uma classe que a tela possa filtrar |

## Quando usar e quando não usar

Use para:

- a divisão por classe, com até dez partes;
- filtrar a tela pela classe tocada, como em Proventos.

Não use para:

- pouco espaço, ou quando o anel não acrescenta: use [CntAllocationBar](cnt-allocation-bar.md);
- a distância até a meta: use [CntDriftChart](cnt-drift-chart.md);
- o peso de cada ativo: use [CntTreemap](cnt-treemap.md).

## Conteúdo

- Sem `showList`, a tela precisa mostrar a própria lista. O anel sozinho não diz os nomes.
- Os nomes são os da tabela de classes: a cor depende deles.

## Acessibilidade

- **Teclado:** o anel não recebe foco. A escolha por teclado é pela lista, do gráfico ou da tela.
- **Leitor de tela:** o anel é uma imagem com a frase "Alocação por classe" e o percentual de cada uma.
- **Tabela:** a lista faz esse papel. Não há botão de tabela.
- **Cor:** em alto contraste, cada classe ganha um padrão de preenchimento.
- **Toque:** a área de toque passa da borda interna do anel, que é fino.
- **Movimento reduzido:** o anel aparece pronto, sem a entrada em sentido horário.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `donutStroke`, `donutGap` e o grupo `pattern`.
- [Cor de dado](../fundamentos/_gerado/data.md): `assetClass`.
- [Opacidade](../fundamentos/_gerado/opacity.md): `dimmed` nas fatias fora de foco.

O diâmetro padrão está em `size`, no componente.

## Código

- Componente: [cnt_allocation_donut_chart.dart](../../../lib/core/widgets/charts/cnt_allocation_donut_chart.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntAllocationDonutChart(
  slices: slices,
  totalBrl: total,
  selectedIndex: selected,
  onSliceTapped: (i) => setState(() => selected = i),
  showList: true,
  isMasked: masked,
)
```

## Relacionados

- [CntAllocationBar](cnt-allocation-bar.md): a mesma pergunta numa barra.
- `CntLegend`: a lista ao lado do anel.

Conferido em 2027-01-02.
