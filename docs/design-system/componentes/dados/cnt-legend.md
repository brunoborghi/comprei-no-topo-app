# CntLegend

Diz o que cada cor, traço ou hachura do gráfico significa. Pode trazer o valor de cada item e isolar uma série.

![CntLegend no tema claro: legenda em linha com traços e hachura, em lista com valores, com a série isolada e faixa contínua de cor](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-legend-claro.png#only-light)
![CntLegend no tema escuro: legenda em linha com traços e hachura, em lista com valores, com a série isolada e faixa contínua de cor](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-legend-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntlegend%2Festados)

## Anatomia

1. **Marca:** ponto, traço ou quadrado, com o desenho da série.
2. **Nome.**
3. **Valor**, opcional.
4. **Percentual**, opcional, menor e em cinza.

`CntLegendScale` é a legenda de uma escala contínua de cor: uma faixa com o nome das duas pontas. Serve ao mapa de calor.

## Variantes

| Layout (`layout`) | Quando escolher |
|---|---|
| `inline` | Nomes curtos, sobre ou sob o gráfico. É o padrão |
| `list` | Cada item tem valor: um por linha, com o valor à direita |

| Marca (`mark`) | Para |
|---|---|
| `dot` | Fatia e barra |
| `line` | Linha, com o mesmo tracejado, em `dash` |
| `square` | Área, com a mesma hachura, em `hatched`, ou transparência, em `fill` |

## Estados

| Estado | O que muda |
|---|---|
| Com `onIsolate` | Cada item é um botão. Tocar isola a série; tocar de novo traz todas de volta |
| Uma série isolada | As outras ficam apagadas, com a marca vazada |
| Com `onHover` | O gráfico destaca a série sob o cursor |
| Valores ocultos | Com `masked`, o valor vira pontos e o percentual continua. Quem monta a legenda lê a preferência |

## Quando usar e quando não usar

Use para:

- gráfico com duas séries ou mais;
- hachura ou tracejado que precisa de nome.

Não use para:

- gráfico de uma série só: o título já diz o que é;
- escolher o que ver na tela: use `CntChoiceChips`.

## Conteúdo

- A marca repete o desenho do gráfico: linha tracejada tem traço tracejado.
- `hint` diz o que o toque faz. Aparece no balão e é lido.

## Acessibilidade

- **Teclado:** com `onIsolate`, cada item recebe foco, e Enter e Espaço acionam.
- **Leitor de tela:** lê nome, valor e percentual de uma vez. A marca não é lida.
- **Alvo de toque:** 44 px de altura, só quando o item é um botão.
- **Cor:** o nome está sempre escrito, e o traço e a hachura diferem além da cor.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `label`, `bodyStrong`, `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`. As cores das séries vêm de [Cor de dado](../../fundamentos/_gerado/data.md).
- [Opacidade](../../fundamentos/_gerado/opacity.md): `disabled`, na série apagada.
- [Medidas](../../fundamentos/_gerado/size.md): `dot`, `iconXs`, `touch`.

## Código

- Componente: [cnt_legend.dart](../../../../lib/core/widgets/cnt_legend.dart)
- História: [data_stories.dart](../../../../lib/widgetbook/stories/data_stories.dart)

```dart
CntLegend(
  items: [
    CntLegendItem(label: 'Carteira', color: line),
    CntLegendItem(label: 'CDI', color: cdi, dash: [4, 3]),
  ],
  isolated: isolated,
  onIsolate: (i) => setState(() => isolated = i),
)
```

## Relacionados

- [CntSplitBar](cnt-split-bar.md): barra de partes, que já traz a legenda.
- `CntChartFrame`: a moldura do gráfico.

Conferido em 2027-01-02.
