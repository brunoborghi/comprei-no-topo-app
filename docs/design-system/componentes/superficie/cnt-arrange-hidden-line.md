# CntArrangeHiddenLine

A última linha de uma tela com blocos ocultos: diz quantos são e leva ao modo Organizar.

![CntArrangeHiddenLine no tema claro: a linha com um bloco oculto e com vários, e o botão Organizar](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arrange-hidden-line-claro.png#only-light)
![CntArrangeHiddenLine no tema escuro: a linha com um bloco oculto e com vários, e o botão Organizar](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arrange-hidden-line-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangehiddenline%2Festados)

## Anatomia

1. **Contagem:** "1 bloco oculto" ou "3 blocos ocultos".
2. **Botão** "Organizar", leve.

## Variantes

| Variante | Quando aparece |
|---|---|
| Um bloco | Texto no singular |
| Vários | Texto no plural |

## Quando usar e quando não usar

Use para:

- o fim de uma tela organizada, fora do modo. [CntArrangeBlocks](cnt-arrange-blocks.md) já a inclui.

Não use para:

- o modo aberto: ali quem mostra os ocultos é `CntArrangeHidden`, em [CntArrangeBoard](cnt-arrange-board.md);
- uma tela sem ocultos;
- contar itens filtrados: use o resultado do filtro.

## Acessibilidade

- **Teclado:** Tab chega ao botão, e Enter e Espaço abrem o modo.
- **Leitor de tela:** lê a contagem e depois o botão.
- **Alvo de toque:** o de [CntButton](../acoes/cnt-button.md).

## Tokens

- [Tipografia](../../fundamentos/_gerado/typography.md): `body`. [Cor por papel](../../fundamentos/_gerado/color.md): `textSecondary`. [Espaço](../../fundamentos/_gerado/space.md): `x2`.

## Código

- Componente: [cnt_arrange_hidden.dart](../../../../lib/core/widgets/cnt_arrange_hidden.dart)
- História: [arrange_stories.dart](../../../../lib/widgetbook/stories/arrange_stories.dart)

## Relacionados

- [CntArrangeBlocks](cnt-arrange-blocks.md): põe esta linha no lugar.

Conferido em 2027-01-02.
