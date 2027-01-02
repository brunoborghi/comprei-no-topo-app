# CntChartTabs

Troca o período ou o assunto de um gráfico.

![CntChartTabs no tema claro: as abas de período e as abas de assunto](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-chart-tabs-claro.png#only-light)
![CntChartTabs no tema escuro: as abas de período e as abas de assunto](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-chart-tabs-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntcharttabs%2Festados)

**Pergunta que responde:** nenhuma. É um controle: muda o que o gráfico responde.

## Anatomia

1. **Trilho de opções**, na forma comum: 6 meses, 12 meses, 10 anos. Desenhado por `CntSegmentedTabs`.
2. **Abas sublinhadas**, com `heading`: trocam o assunto, como Patrimônio e Retorno. Desenhadas por `CntUnderlineTabs`.

Fica acima do desenho, do lado direito quando couber.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Período | Três opções no trilho, com uma escolhida |
| Assunto | Duas abas sublinhadas, com uma escolhida |

## Quando usar e quando não usar

Use para:

- escolher período, unidade ou recorte de um gráfico.

Não use para:

- ligar e desligar séries: use [CntChartReference](cnt-chart-reference.md);
- navegar entre partes de uma página: use as abas da página.

## Conteúdo

- Rótulos curtos, da mesma família: todos períodos, ou todos assuntos.

## Acessibilidade

- **Teclado, leitor de tela e toque:** os de `CntSegmentedTabs` e `CntUnderlineTabs`, que ele só escolhe.

## Código

- Componente: [cnt_chart_controls.dart](../../../lib/core/widgets/cnt_chart_controls.dart)
- História: [chart_stories.dart](../../../lib/widgetbook/stories/chart_stories.dart)

```dart
CntChartTabs<int>(
  items: const [(id: 6, label: '6 meses'), (id: 12, label: '12 meses')],
  selected: months,
  onChanged: (value) => setState(() => months = value),
)
```

## Relacionados

- [CntRiskReturnScatter](cnt-risk-return-scatter.md): usa estas abas para trocar entre classe e ativo.

Conferido em 2027-01-02.
