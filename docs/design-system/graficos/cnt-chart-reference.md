# CntChartReference

Liga ou desliga um índice no gráfico e serve de legenda.

![CntChartReference no tema claro: ligado com valor, ligado e desligado](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-chart-reference-claro.png#only-light)
![CntChartReference no tema escuro: ligado com valor, ligado e desligado](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-chart-reference-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntchartreference%2Festados)

**Pergunta que responde:** nenhuma. É um controle: escolhe com o que comparar.

## Anatomia

1. **Amostra da linha**, na cor e no tracejado que a série tem no gráfico.
2. **Nome** do índice.
3. **Valor**, opcional. Só aparece com o índice ligado.

Desligado, continua visível, em `textSecondary` e com a amostra vazada.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Ligado com valor | CDI com a variação ao lado |
| Ligado | Ibovespa, sem valor |
| Desligado | IFIX, sem a cor |

## Quando usar e quando não usar

Use para:

- a escolha de índices ao lado de [CntBenchmarkReturnChart](cnt-benchmark-return-chart.md).

Não use para:

- a legenda de séries fixas: a moldura já tem a dela;
- filtrar dados: o botão muda o que se desenha, não o que existe.

## Conteúdo

- O nome é o do índice, sem "contra" nem "vs".
- Passe a mesma cor e o mesmo `dash` da série. Um índice tem sempre os dois iguais, em qualquer tela.

## Acessibilidade

- **Teclado e leitor de tela:** é um botão com estado de selecionado.
- **Cor:** o tracejado e a amostra vazada também dizem o estado.
- **Toque:** o alvo tem o tamanho de `touch`, mesmo com nome curto.

## Tokens

- [Medidas](../fundamentos/_gerado/size.md): `touch`.
- [Cor por papel](../fundamentos/_gerado/color.md): `textPrimary`, `textSecondary`.
- [Cor de dado](../fundamentos/_gerado/data.md): `benchmark`, passada por quem usa.
- [Gráfico](../fundamentos/_gerado/chart.md): os tracejados de `benchmark`.

## Código

- Componente: [cnt_chart_controls.dart](../../../lib/core/widgets/cnt_chart_controls.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntChartReference(
  label: key.label,
  color: key.colorFor(context.cnt),
  dash: key.dash,
  selected: active.contains(key),
  onTap: () => toggle(key),
)
```

## Relacionados

- [CntChartTabs](cnt-chart-tabs.md): troca o período ou o assunto.

Conferido em 2027-01-02.
