# CntStage

O palco: a superfície em gradiente violeta que abre cada aba da Travessia. É igual no tema claro e no escuro.

![CntStage no tema claro: o palco violeta na Travessia, com um card de apoio, e a versão em alto contraste](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-stage-claro.png#only-light)
![CntStage no tema escuro: o palco violeta na Travessia, com um card de apoio, e a versão em alto contraste](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-stage-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntstage%2Festados)

## Anatomia

1. **Fundo** em gradiente, com o canto do card.
2. **Borda** de 1 px, na cor do palco.
3. **Conteúdo**, montado por `builder` com as cores do palco.

`CntJourneyScope` é a outra metade: dá à página e ao cabeçalho sobre ela o fundo e as cores da Travessia. A barra lateral fica fora e continua neutra.

## Variantes

| Variante | Quando escolher |
|---|---|
| Margem da densidade (padrão) | O conteúdo é texto e número |
| `padding` próprio | O conteúdo vai até a borda, como em [CntStoryStage](cnt-story-stage.md) |
| `CntJourneyScope` com `ground` | Quem usa precisa também pintar o fundo |
| `CntJourneyScope` com `active` falso | A mesma árvore fora da Travessia: nada muda |

## Estados

| Estado | O que muda |
|---|---|
| Alto contraste | O palco vira um [CntCardSurface](cnt-card-surface.md) comum, e a página volta às cores do tema |

## Quando usar e quando não usar

Use para:

- a abertura de uma aba da Travessia, um palco por aba.

Não use para:

- qualquer outra página: use [CntCardSurface](cnt-card-surface.md);
- destacar um card: use o tom `featured`;
- um segundo bloco na mesma aba.

## Acessibilidade

- **Teclado e leitor de tela:** o palco é só fundo. Valem o foco e a leitura do conteúdo.
- **Contraste:** use as cores que chegam pelo `builder`, e não as da página em volta. Elas são feitas para o gradiente.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `borderSubtle` e `textPrimary`, na versão do palco. O gradiente está em `CntColors.stageGround`.
- [Raio](../../fundamentos/_gerado/radius.md): `card`. [Densidade](../../fundamentos/_gerado/density.md): `cardPadding`.

## Código

- Componente: [cnt_stage.dart](../../../../lib/core/widgets/cnt_stage.dart)
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
CntStage(
  builder: (context) => Text(
    'Constância',
    style: context.cntText.sectionTitle,
  ),
)
```

## Relacionados

- [CntStoryStage](cnt-story-stage.md): a retrospectiva, que usa este palco.
- [CntCardSurface](cnt-card-surface.md): os cards de apoio ao redor.

Conferido em 2027-01-02.
