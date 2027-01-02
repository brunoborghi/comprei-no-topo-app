# CntJourneyPin

Marca um acontecimento da Travessia, com o desenho do grupo a que ele pertence.

![CntJourneyPin no tema claro: topos, marcos e hábitos, mais de um marco com haste longa, selecionado, pequeno e só a cabeça](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-journey-pin-claro.png#only-light)
![CntJourneyPin no tema escuro: topos, marcos e hábitos, mais de um marco com haste longa, selecionado, pequeno e só a cabeça](https://brunoborghi.github.io/comprei-no-topo-app/img/graficos/cnt-journey-pin-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=gr%C3%A1ficos%2Fcntjourneypin%2Festados)

**Pergunta que responde:** que tipo de coisa aconteceu aqui?

## Anatomia

1. **Cabeça**, com o desenho do grupo.
2. **Haste**, curta (`stemShort`) ou longa (`stemLong`). Vizinhos alternam para não se cobrir.

| Grupo | Desenho | Cor |
|---|---|---|
| Topos | Triângulo | `warning` |
| Marcos | Círculo | `textPrimary` |
| Hábitos | Losango | `positive` |

Com mais de um marco no mês, a contagem ocupa o lugar do desenho.

`CntJourneyHead` é só a cabeça, para listas e filtros, onde não há linha a marcar.

## Conjuntos de dados

| Conjunto | O que aparece |
|---|---|
| Topos, marcos e hábitos | Os três grupos |
| Mais de um marco, haste longa | A contagem na cabeça |
| Selecionado | Cabeça maior, com um anel |
| Pequeno | A forma `small`, do celular |
| Só a cabeça | `CntJourneyHead` |

## Quando usar e quando não usar

Use para:

- os meses com marco em [CntJourneyChart](cnt-journey-chart.md);
- a imagem de compartilhar da Travessia.

Não use para:

- uma compra num gráfico de preço: use o alfinete de [CntSummitChart](cnt-summit-chart.md);
- enfeitar card, menu ou título. Alfinete marca um ponto de uma linha.

## Acessibilidade

- **Leitor de tela:** com `label`, é lido. Sem, fica fora da leitura, e quem usa descreve.
- **Cor:** cada grupo tem um desenho, não só uma cor.
- **Movimento:** `drop` recebe de quem usa o andamento da entrada. Sem ele, o alfinete aparece pronto.

## Tokens

- [Cor por papel](../fundamentos/_gerado/color.md): `warning`, `textPrimary`, `positive`, `card`.
- [Medidas](../fundamentos/_gerado/size.md): `avatarSm`, `avatarMd`, `logoXs`, `dot`.

## Código

- Componente: [cnt_journey_pin.dart](../../../lib/core/widgets/cnt_journey_pin.dart)
- História: [journey_stories.dart](../../../lib/widgetbook/stories/journey_stories.dart)

```dart
CntJourneyPin(
  CntJourneyGroup.tops,
  count: 2,
  selected: true,
  label: 'Outubro de 2026, 2 marcos',
)
```

## Relacionados

- [CntMonthDots](cnt-month-dots.md): meses sem linha do tempo.

Conferido em 2027-01-02.
