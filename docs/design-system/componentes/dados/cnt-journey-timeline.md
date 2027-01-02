# CntJourneyTimeline

Os marcos da carteira em lista, por ano, do mais recente ao mais antigo. É a história da Travessia em texto.

![CntJourneyTimeline no tema claro: marcos da carteira em lista, agrupados por ano, com título, data e detalhe](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-journey-timeline-claro.png#only-light)
![CntJourneyTimeline no tema escuro: marcos da carteira em lista, agrupados por ano, com título, data e detalhe](https://brunoborghi.github.io/comprei-no-topo-app/img/dados/cnt-journey-timeline-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fdados%2Fcntjourneytimeline%2Festados)

## Anatomia

1. **Ano**, em letra grande, ou um título de seção, com `title`.
2. **Marca do marco**, com a forma do grupo.
3. **Fio** até o marco seguinte do mesmo ano.
4. **Título.**
5. **Valor e detalhe**, opcionais.
6. **Data**, à direita.

## Variantes

A forma da marca diz o grupo (`CntJourneyGroup`):

| Grupo | Forma |
|---|---|
| `tops` | Triângulo |
| `marks` | Círculo |
| `habits` | Losango |

Com 640 px ou mais de largura, o ano fica numa coluna ao lado dos marcos. Abaixo disso, fica em cima.

## Estados

| Estado | O que muda |
|---|---|
| Primeira exibição | As marcas entram uma depois da outra |
| Ano sem marcos | A frase de `empty` |
| Valores ocultos | `amount` vira pontos. Título, data e detalhe continuam |

Por isso dinheiro só entra em `amount`, e nunca no título nem no detalhe.

## Quando usar e quando não usar

Use para:

- a lista de marcos da Travessia.

Não use para:

- extrato de operações: use [CntPagedList](cnt-paged-list.md);
- marcos sobre a linha do patrimônio: use `CntPinChart`;
- dentro de uma coluna comum: é um sliver e precisa de `CustomScrollView` ou de `CntPageScaffold.slivers`.

## Conteúdo

- Ordene os anos e os marcos antes de passar: o componente mantém a ordem.
- O título celebra um hábito ou um marco, e nunca a rentabilidade.
- Data curta, sem o ano: "31 out".

## Acessibilidade

- **Leitor de tela:** o ano é cabeçalho. Cada marco é lido de uma vez, com título, detalhe e data.
- **Teclado e toque:** não há controle na lista.
- **Cor:** o grupo também tem forma própria.
- **Movimento reduzido:** as marcas aparecem direto.

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `poster`, `pageTitle`, `heading`, `label`, `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`, `borderStrong`.
- [Medidas](../../fundamentos/_gerado/size.md): `avatarSm`. [Traço](../../fundamentos/_gerado/stroke.md): `emphasis`.

## Código

- Componente: [cnt_journey_timeline.dart](../../../../lib/core/widgets/cnt_journey_timeline.dart)
- História: [journey_stories.dart](../../../../lib/widgetbook/stories/journey_stories.dart)

```dart
CntJourneyTimeline([
  (
    year: 2026,
    title: null,
    entries: [
      CntJourneyEntry(group: group, title: title, date: '31 out'),
    ],
  ),
])
```

## Relacionados

- [CntAmount](cnt-amount.md): o valor do marco.
- `CntJourneyScope`: o fundo violeta da Travessia.

Conferido em 2027-01-02.
