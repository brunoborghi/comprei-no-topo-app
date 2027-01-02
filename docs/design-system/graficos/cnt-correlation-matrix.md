# CntCorrelationMatrix

Mostra quanto cada par de classes se move junto.

![CntCorrelationMatrix no tema claro: normal com um par sem dado, com a leitura ligada, lista, lista e grade no celular, um par, uma classe só e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-correlation-matrix-claro.png#only-light)
![CntCorrelationMatrix no tema escuro: normal com um par sem dado, com a leitura ligada, lista, lista e grade no celular, um par, uma classe só e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-correlation-matrix-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntcorrelationmatrix%2Festados)

**Pergunta que responde:** o que anda junto na minha carteira?

## Anatomia

1. **Grade**, só com a metade de baixo. A de cima repetiria os mesmos pares.
2. **Número** em cada célula. Em célula pequena, some, e a correlação negativa ganha hachura.
3. **Quadro do par**, ao lado da célula em foco: "FIIs e Ações BR andam juntos na maior parte do tempo (0,72)".
4. **Legenda** em escala: "−1, opostos" até "+1, juntos".
5. **Botão da tabela.**

`CntCorrelationLayout.list` troca a grade por uma lista dos pares, da maior correlação para a menor, com uma barra a partir do centro.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal, com um par sem dado | "—" na célula do par |
| Com a leitura ligada | A frase fica acima da grade, também em repouso |
| Lista | Os pares em ordem |
| Lista e grade, no celular | A grade rola de lado, com os nomes presos |
| Um par | Uma célula |
| Uma classe só | O vazio: não há par |
| Carregando | O esqueleto da grade |
| Valores ocultos | Nada some: são índices |

## Quando usar e quando não usar

Use para:

- a correlação entre classes, em Risco.

Não use para:

- muitos ativos. A grade cresce ao quadrado. Com muitos itens, a lista lê melhor;
- risco contra retorno: use [CntRiskReturnScatter](cnt-risk-return-scatter.md).

## Conteúdo

A frase traduz o número:

| Correlação | Frase |
|---|---|
| Acima de 0,70 | andam juntos na maior parte do tempo |
| De 0,30 a 0,70 | têm alguma relação |
| De −0,30 a 0,30 | são independentes |
| Abaixo de −0,30 | andam em sentidos opostos |

Sem meses em comum, a frase diz isso. `shortLabels` traz nomes menores para os cabeçalhos.

## Acessibilidade

- **Teclado:** as quatro setas vão à célula vizinha; Home e End, às pontas; Esc solta. A primeira seta começa no par de maior correlação.
- **Leitor de tela:** ouve a frase do par, mesmo sem ela na tela.
- **Tabela:** par, correlação e, se informada, a amostra.
- **Cor:** o número acompanha a cor. Onde ele não cabe, a hachura marca o negativo.
- **Movimento:** não tem entrada.

## Tokens

- [Cor de dado](../fundamentos/_gerado/data.md): `diverging`.
- [Cor por papel](../fundamentos/_gerado/color.md): `elevated`, `textPrimary`, `textSecondary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `stackGap`, `mediumWidth`.

## Código

- Componente: [cnt_correlation_matrix.dart](../../../lib/core/widgets/cnt_correlation_matrix.dart)
- História: [chart_new_b_stories.dart](../../../lib/widgetbook/stories/chart_new_b_stories.dart)

```dart
CntCorrelationMatrix(
  labels: const ['Ações BR', 'FIIs', 'Tesouro'],
  matrix: matrix,
  layout: narrow
      ? CntCorrelationLayout.list
      : CntCorrelationLayout.grid,
)
```

## Relacionados

- [CntHeatGrid](cnt-heat-grid.md): grade de intensidade, sem sinal.

Conferido em 2027-01-02.
