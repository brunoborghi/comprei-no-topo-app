# CntFireProjectionChart

Projeta o patrimônio até a independência financeira e marca o ano em que a meta é alcançada.

![CntFireProjectionChart no tema claro: normal, um ponto, plano, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-fire-projection-chart-claro.png#only-light)
![CntFireProjectionChart no tema escuro: normal, um ponto, plano, valores ocultos, vazio e carregando](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-fire-projection-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntfireprojectionchart%2Festados)

**Pergunta que responde:** quando chego lá?

## Anatomia

1. **Leitura:** o patrimônio projetado no ano em foco.
2. **Linha da base**, tracejada inteira: tudo aqui é projeção.
3. **Faixa dos cenários**, com `showScenarios`: do conservador ao otimista, em volta da base.
4. **Linha da meta**, horizontal e tracejada.
5. **"Hoje"**, no início.
6. **Ponto de chegada**, onde a base cruza a meta, com o ano e a idade: "2041 · aos 52 anos".

Se a base não cruza a meta, o rótulo fica na borda direita, como "Depois de 2066". Se já passou dela, diz "Meta já alcançada".

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Normal | Vinte e um anos, três cenários, meta e idade fictícias |
| Um ponto | O aviso de que o gráfico aparece a partir do segundo ano |
| Plano | O patrimônio não cresce, e a chegada fica "Depois de" o último ano |
| Valores ocultos | Só a forma das curvas. Somem a meta, a chegada e a frase |
| Vazio | "Sem dados para este período" |
| Carregando | O esqueleto de linha |
| Meta já alcançada | Sem exemplo no catálogo |
| Lacuna, negativo e 250 pontos | Não se aplicam: a série é calculada |

## Quando usar e quando não usar

Use para:

- o resultado do simulador de independência.

Não use para:

- o que já aconteceu: use [CntSummitChart](cnt-summit-chart.md);
- prometer um prazo. A tela diz que é simulação.

## Conteúdo

- Os valores são em reais de hoje. Diga isso na tela.
- A frase "Você chega lá em 2041" fica só no leitor de tela: a tela do simulador já abre com a chegada em destaque.
- A idade só aparece se `currentAge` vem preenchido, com um ponto por ano.

**Por que o prazo some com valores ocultos.** O prazo revela o tamanho da carteira. Pela mesma razão, com valores ocultos a escala deixa de partir do zero: a altura da curva permitiria estimar o ano.

## Acessibilidade

- **Teclado e tabela:** os da moldura.
- **Leitor de tela:** ouve a frase da chegada, menos com valores ocultos.
- **Cor:** base e meta têm tracejados diferentes. Os cenários são uma faixa, não duas linhas de outra cor.
- **Movimento reduzido:** a curva aparece pronta.

## Tokens

- [Gráfico](../fundamentos/_gerado/chart.md): `linePrimary`, `bandFill`.
- [Cor por papel](../fundamentos/_gerado/color.md): `primary` e `textSecondary`, na meta.
- [Medidas](../fundamentos/_gerado/size.md): `endDot`, na chegada.

## Código

- Componente: [cnt_analytical_charts.dart](../../../lib/core/widgets/cnt_analytical_charts.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntFireProjectionChart(
  data: years,
  fireTargetBrl: target,
  isMasked: masked,
  showScenarios: true,
  currentAge: age,
)
```

## Relacionados

- [CntIncomeStairs](cnt-income-stairs.md): a renda passiva em degraus, sem prazo.
- [CntWaterfall](cnt-waterfall.md): de que é feito o resultado do simulador.

Conferido em 2027-01-02.
