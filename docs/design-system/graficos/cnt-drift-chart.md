# CntDriftChart

Mostra quanto cada classe está acima ou abaixo da meta, da mais distante para a mais próxima.

![CntDriftChart no tema claro: normal, com aporte sugerido, as três mais distantes no celular, tudo na meta, sem metas e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-drift-chart-claro.png#only-light)
![CntDriftChart no tema escuro: normal, com aporte sugerido, as três mais distantes no celular, tudo na meta, sem metas e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-drift-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntdriftchart%2Festados)

**Pergunta que responde:** onde estou longe da meta?

## Anatomia

1. **Cabeçalho:** "Abaixo da meta" à esquerda e "Acima da meta" à direita.
2. **Nome da classe**, com a cor dela.
3. **Linha central:** a meta.
4. **Faixa da tolerância**, em volta da meta. O padrão é de 2 pontos percentuais.
5. **Barra do desvio**, para a direita acima e para a esquerda abaixo, com o valor na ponta.
6. **"18% de 25%":** o atual e a meta.
7. **Aporte sugerido**, na variante `CntDriftChart.withSuggestion`.

Dentro da tolerância, a barra fica neutra e a classe recebe o selo "Na meta". Em largura pequena, cada classe ocupa duas linhas.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Todas as classes, com a maior distância no topo |
| Com aporte sugerido | Uma coluna a mais, em reais |
| As três mais distantes, no celular | `limit` corta a lista |
| Tudo na meta | Barras neutras e o selo "Na meta" em todas |
| Sem metas | "Sem metas para comparar" |
| Carregando | O esqueleto das linhas |
| Valores ocultos | Some só o aporte sugerido. Os percentuais ficam. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- decidir onde aportar;
- mostrar só o que mais se afastou, com `limit`.

Não use para:

- metas que o app sugeriu como se fossem da pessoa;
- a divisão da carteira sem meta: use [CntAllocationBar](cnt-allocation-bar.md).

## Conteúdo

- A medida se chama "Desvio da meta". Na tabela, "Desvio".
- O desvio é em pontos percentuais, com sinal: "+7,0 p.p.".
- Estar acima ou abaixo não é ganho nem perda. Não escreva como elogio nem como alerta.

## Acessibilidade

- **Teclado e leitor de tela:** por `CntChartItems`. As setas trocam de classe, e cada uma é lida com atual, meta e desvio.
- **Tabela:** classe, atual, meta, desvio e, se houver, aporte sugerido.
- **Cor:** a direção da barra e o sinal do número dizem o mesmo que a cor.
- **Movimento reduzido:** as barras aparecem prontas. Sem isso, crescem da meta uma vez, e os textos não se movem.

## Tokens

- [Cor de dado](../fundamentos/_gerado/data.md): `diverging`, violeta acima e turquesa abaixo, e `assetClass` no nome.
- [Cor por papel](../fundamentos/_gerado/color.md): `elevated` na tolerância, `textTertiary` na barra dentro dela.
- [Gráfico](../fundamentos/_gerado/chart.md): `zeroLine`, `grid`.
- [Medidas](../fundamentos/_gerado/size.md): `touch`, a altura mínima da linha.

## Código

- Componente: [cnt_drift_chart.dart](../../../lib/core/widgets/cnt_drift_chart.dart)
- História: [chart_new_a_stories.dart](../../../lib/widgetbook/stories/chart_new_a_stories.dart)

```dart
CntDriftChart(
  items: const [
    CntDriftItem(label: 'Ações BR', current: 42, target: 35),
    CntDriftItem(label: 'FIIs', current: 28, target: 30),
  ],
  tolerance: 2,
)
```

## Relacionados

- [CntAllocationBar](cnt-allocation-bar.md), variante `withTarget`: a mesma comparação, sem o número do desvio.

Conferido em 2027-01-02.
