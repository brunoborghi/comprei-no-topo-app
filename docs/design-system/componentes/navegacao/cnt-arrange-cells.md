# CntArrangeCells

Abas e indicadores que a pessoa põe na ordem dela. Fora do modo Organizar, aparece o controle de sempre.

![CntArrangeCells no tema claro: três abas com alça e menu, no modo Organizar](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-arrange-cells-claro.png#only-light)
![CntArrangeCells no tema escuro: três abas com alça e menu, no modo Organizar](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-arrange-cells-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcntarrangecells%2Festados)

## Anatomia

1. **Alça** (`CntArrangeHandle`), para arrastar.
2. **Conteúdo**, que não responde ao toque durante o modo.
3. **Menu**, com as mesmas mudanças sem arrastar.

## Variantes

| Forma | Quando aparece |
|---|---|
| Em linha (`inline`) | Abas: alça, nome e menu lado a lado |
| Em bloco | Indicadores: alça e menu em cima, conteúdo embaixo. Sem exemplo no catálogo |

## Estados

| Estado | O que muda |
|---|---|
| Fora do modo | Só o controle normal, na ordem da pessoa |
| No modo | Cada item ganha contorno, alça e menu |
| Erguido | Fundo e contorno violetas. Os vizinhos abrem espaço |
| Primeiro ou último | O menu desabilita o que não faz sentido |

## Quando usar e quando não usar

Use para:

- um conjunto em que só a ordem muda.

Não use para:

- abas de uma tela: passe `order` a [CntUnderlineTabs](cnt-underline-tabs.md) ou a [CntSegmentedTabs](cnt-segmented-tabs.md), que já usam esta peça;
- uma faixa de indicadores: use `CntArrangedStrip`;
- bloco que se esconde ou muda de largura: use `CntArrangeBlocks`.

Aba e indicador não se escondem. Só mudam de lugar.

## Acessibilidade

- **Teclado:** na alça, Enter ou Espaço erguem o item, as setas o movem, e Enter ou Espaço o soltam. Esc devolve ao lugar. Sair da alça com o item erguido o solta onde está.
- **Sem arrastar:** o menu move um passo ou leva ao início.
- **Leitor de tela:** lê o nome e a posição, e anuncia a nova posição: "Proventos, posição 1 de 3".
- **Alvo de toque:** ao menos 44 px na alça e no menu.
- **Vibração:** média ao erguer e leve ao soltar. Só no aparelho.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `borderSubtle`, `primarySoft`, `primaryBorder`.
- [Raio](../../fundamentos/_gerado/radius.md): `control`.
- [Espaço](../../fundamentos/_gerado/space.md): `x3`.

## Código

- Componente: [cnt_arrange_cells.dart](../../../../lib/core/widgets/cnt_arrange_cells.dart)
- História: [arrange_stories.dart](../../../../lib/widgetbook/stories/arrange_stories.dart)

```dart
CntUnderlineTabs<String>.labels(
  items: tabs,
  selected: tab,
  onChanged: openTab,
  order: (surface: tabsSurface, idOf: (id) => id),
)
```

## Relacionados

- [CntArrangeBar](cnt-arrange-bar.md): entra e sai do modo.
- [CntArrangingColumns](cnt-arranging-columns.md): as colunas da Tabela.

Conferido em 2027-01-02.
