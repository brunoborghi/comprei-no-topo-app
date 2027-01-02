# showCntSheet

A folha que sobe de baixo, com a altura do conteúdo. Serve ao que é próprio do celular, como a folha "Mais".

![showCntSheet no tema claro: a folha "Mais seções" no celular, com dois itens](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-sheet-claro.png#only-light)
![showCntSheet no tema escuro: a folha "Mais seções" no celular, com dois itens](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-sheet-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fshowcntsheet%2Festados)

## Anatomia

1. **Véu** sobre a página.
2. **Alça**, no topo.
3. **Cabeçalho:** título, subtítulo e fechar.
4. **Conteúdo**, com rolagem própria.
5. **Rodapé**, opcional.

**De onde vem a sombra.** De `CntElevation.floating`.

## Variantes

| Variante | Quando escolher |
|---|---|
| Altura do conteúdo (padrão) | Lista curta ou escolha |
| `scrollBody` falso | O conteúdo tem a própria rolagem. A folha ocupa 90% da tela |

**Largura da tela.** É sempre uma folha. No celular ocupa a largura toda. Numa janela larga, tem até 768 px e fica no centro. A altura nunca passa de 90% da tela.

## Estados

| Estado | O que muda |
|---|---|
| Arrastada para baixo | Fecha. Solta no começo, volta ao lugar |
| Com alteração (`unsaved`) | Pergunta antes de descartar |
| Com o teclado aberto | Sobe junto |

## Quando usar e quando não usar

Use para:

- uma lista de destinos ou de opções no celular.

Não use para:

- detalhe e formulário: use [showCntRightDrawer](show-cnt-right-drawer.md), que já vira folha;
- confirmar: use [CntActionDialog](cnt-action-dialog.md);
- um menu de poucas ações junto de um botão: use `CntActionMenu`.

## Conteúdo

- O título diz o que há na folha: "Mais seções".
- Itens em linha: [CntLinkCard](../superficie/cnt-link-card.md), em geral `flat`.

## Acessibilidade

- **Teclado:** o foco fica dentro da folha, Esc fecha, e o foco volta a quem abriu.
- **Leitor de tela:** o título é lido ao abrir. A alça não é lida: o caminho é o fechar.
- **Gesto:** arrastar é um atalho. O fechar faz o mesmo.
- **Movimento reduzido:** abre e fecha na hora.

## Tokens

- [Elevação](../../fundamentos/_gerado/elevation.md): `CntElevation.floating`. [Raio](../../fundamentos/_gerado/radius.md): `overlay`, só em cima.
- [Cor por papel](../../fundamentos/_gerado/color.md): `scrim`, `overlay`, `borderStrong` e `borderControl`.
- [Movimento](../../fundamentos/_gerado/motion.md): `slow` e `base`. [Larguras de tela](../../fundamentos/_gerado/breakpoint.md): `tablet`.

## Código

- Componente: [cnt_layers.dart](../../../../lib/core/widgets/cnt_layers.dart)
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
showCntSheet<void>(
  context: context,
  title: 'Mais seções',
  body: destinations,
)
```

## Relacionados

- [showCntRightDrawer](show-cnt-right-drawer.md): painel no computador, folha no celular.
- [CntBottomSheetContainer](cnt-bottom-sheet-container.md): o respiro no fim de uma folha própria.

Conferido em 2027-01-02.
