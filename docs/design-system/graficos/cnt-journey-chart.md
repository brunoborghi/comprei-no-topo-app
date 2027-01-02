# CntJourneyChart

Mostra o patrimônio da história inteira, com um alfinete em cada mês que teve marco.

![CntJourneyChart no tema claro: alfinetes com o mais recente escolhido, ponteiro sobre um mês, meses sem saldo, topo no começo sem marcos e celular](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-journey-chart-claro.png#only-light)
![CntJourneyChart no tema escuro: alfinetes com o mais recente escolhido, ponteiro sobre um mês, meses sem saldo, topo no começo sem marcos e celular](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-journey-chart-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntjourneychart%2Festados)

**Pergunta que responde:** o que aconteceu em cada mês da minha história?

## Anatomia

1. **Linha do patrimônio mensal**, em `primary`.
2. **Faixas dos anos**, alternadas, com o nome de cada um.
3. **Nível do topo**, tracejado, com o rótulo "Topo" e o mês.
4. **Alfinetes:** um por mês, com o desenho do grupo. Com mais de um marco, a contagem no lugar do desenho.
5. **Ponto de hoje**, com uma onda lenta.

O gráfico não escreve dinheiro. A leitura do mês é publicada em `reading`, e a tela a mostra.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Alfinetes, com o mais recente escolhido | As hastes de alturas alternadas e o alfinete escolhido |
| Ponteiro sobre um mês | O cursor no mês |
| Meses sem saldo | A linha se interrompe |
| Topo no começo, sem marcos | O nível cruza a tela inteira |
| Celular | A forma menor |
| Valores ocultos | O desenho não muda. Quem esconde o valor é a leitura da tela |

## Estados

| Estado | O que muda |
|---|---|
| Mês sob o ponteiro ou o dedo | `reading` recebe o mês. Só o cursor é redesenhado |
| Mês escolhido | Por toque no alfinete. `onSelected` recebe o mês, e a tela lista os marcos dele |

## Quando usar e quando não usar

Use para:

- a aba Linha da Travessia.

Não use para:

- o patrimônio na Visão geral: use [CntSummitChart](cnt-summit-chart.md), que tem eixo, controles e tabela.

## Conteúdo

- `label` resume o gráfico, e `describe` diz cada mês. Os dois são para o leitor de tela.
- O filtro por grupo vale para o gráfico e para a lista ao lado. Quem o aplica é a tela.

## Acessibilidade

- **Teclado:** as setas trocam de mês; Home e End vão às pontas; Esc solta.
- **Leitor de tela:** cada alfinete é um botão: "Outubro de 2026, 2 marcos".
- **Tabela:** não tem. A lista de marcos da tela e a leitura do mês fazem esse papel.
- **Cor:** cada grupo tem um desenho próprio.
- **Movimento reduzido:** sem entrada e sem onda.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `primary`, `borderFaint`, `textPrimary`, `textSecondary`, `textTertiary`.
- [Gráfico](../fundamentos/_gerado/chart.md): `linePrimary`, `zoneFill`, `readBand`, `surface`.
- [Medidas](../fundamentos/_gerado/size.md): `pin`, `touch`.
- [Movimento](../fundamentos/_gerado/motion.md): `story`, na onda.

## Código

- Componente: [cnt_journey_chart.dart](../../../lib/core/widgets/charts/cnt_journey_chart.dart)
- História: [journey_chart_stories.dart](../../../lib/widgetbook/stories/journey_chart_stories.dart)

```dart
CntJourneyChart(
  data: months,
  pins: pins,
  selected: selected,
  onSelected: choose,
  reading: reading,
  label: summary,
  describe: describeMonth,
)
```

## Relacionados

- [CntJourneyPin](cnt-journey-pin.md): o alfinete.

Conferido em 2027-01-02.
