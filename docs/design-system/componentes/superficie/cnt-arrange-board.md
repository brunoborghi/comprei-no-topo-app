# CntArrangeBoard

O quadro em que a pessoa organiza a tela: move, oculta e muda a largura dos blocos. Fora do modo, só desenha os blocos na ordem dela.

![CntArrangeBoard no tema claro: o modo Organizar sem blocos ocultos, com um bloco erguido e o marcador de destino, mudando a largura, com um bloco oculto e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arrange-board-claro.png#only-light)
![CntArrangeBoard no tema escuro: o modo Organizar sem blocos ocultos, com um bloco erguido e o marcador de destino, mudando a largura, com um bloco oculto e no celular](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-arrange-board-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntarrangeboard%2Festados)

## Anatomia

1. **Grade** de 12 colunas, e uma coluna lateral quando a janela tem espaço.
2. **Cabeçalho do bloco**, só no modo: a alça (`CntArrangeHandle`), o nome, o selo de largura e o menu "Opções de" com o nome do bloco.
3. **Conteúdo do bloco**, recortado, esmaecido na base e sem responder ao toque.
4. **Alça de largura**, na borda direita, só em tela larga.
5. **Marcador de destino**, tracejado, onde o bloco erguido vai cair.
6. **Ocultos** (`CntArrangeHidden`), no fim: os blocos fora da tela, com "Mostrar" em cada um.

## Variantes

| Variante | O que muda |
|---|---|
| Tela larga | Blocos lado a lado, selo e alça de largura, conteúdo recortado em 200 px |
| Celular | Uma coluna, sem largura, conteúdo recortado em 120 px |

As larguras são quatro: Terço, Meia, Dois terços e Inteira. Cada bloco diz quais aceita. Um bloco sem espaço para a menor largura útil desce de linha.

## Estados

| Estado | O que muda |
|---|---|
| Em repouso no modo | Cada bloco tem cabeçalho |
| Erguido | O bloco vira uma placa que segue o dedo ou o ponteiro. Perto do topo ou da base, a tela rola sozinha |
| Mudando a largura | As 12 colunas aparecem ao fundo |
| Com ocultos | A lista aparece em "Ocultos". Soltar um bloco ali também o oculta |
| Sem ocultos | "Ocultos" explica como ocultar |

O bloco erguido é a única parte com sombra. Ela vem de `CntElevation.floating`.

## Quando usar e quando não usar

Use para:

- conferir o modo no catálogo. Numa tela, ele chega pronto com [CntPageScaffold](cnt-page-scaffold.md), por `arrange` e `blocks`.

Não use para:

- uma tela do app, diretamente: use [CntPageScaffold](cnt-page-scaffold.md) ou [CntArrangeBlocks](cnt-arrange-blocks.md);
- reordenar uma lista de dados;
- blocos que são uma sequência, como passos: eles ficam num bloco só.

`lifted` e `resizing` existem só para o catálogo mostrar o bloco em movimento.

## Conteúdo

- O nome do bloco é o título dele na tela.
- O menu diz a ação por extenso: "Mover para cima", "Largura", "Ocultar".

## Acessibilidade

- **Teclado:** na alça, Espaço ou Enter ergue e solta, as setas movem e Esc devolve. Perder o foco solta. Na alça de largura, as setas para os lados mudam a largura. Tudo isso também está no menu.
- **Leitor de tela:** ao mover, anuncia o nome, a posição e a largura. A alça é "Mover" com o nome do bloco. A largura é um controle deslizante. O título traz as ações de mover e ocultar.
- **Alvo de toque:** 44 px na alça.
- **Toque longo:** segurar o título por 400 ms abre o modo com o bloco já erguido. Só com o dedo.
- **Movimento reduzido:** os blocos trocam de lugar sem deslizar.

## Tokens

- [Modo Organizar](../../fundamentos/_gerado/arrange.md): `preview`, `previewPhone`, `fade`, `edge`, `edgeSpeed`, `gripWidth`, `gripLength` e `dash`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `primarySoft`, `primaryBorder`, `borderSubtle`, `hover`, `textPrimary`, `textSecondary`.
- [Elevação](../../fundamentos/_gerado/elevation.md): `CntElevation.floating`, no bloco erguido. [Medidas](../../fundamentos/_gerado/size.md): `touch`.
- [Tipografia](../../fundamentos/_gerado/typography.md): `labelStrong`, `sectionTitle` e `body`. [Movimento](../../fundamentos/_gerado/motion.md): `fast`.

## Código

- Componente: [cnt_arrange_board.dart](../../../../lib/core/widgets/cnt_arrange_board.dart), com o desenho em [cnt_arrange_frame.dart](../../../../lib/core/widgets/cnt_arrange_frame.dart) e a grade em [cnt_arrange_render.dart](../../../../lib/core/widgets/cnt_arrange_render.dart).
- Alça e ocultos: [cnt_arrange_handle.dart](../../../../lib/core/widgets/cnt_arrange_handle.dart) e [cnt_arrange_hidden.dart](../../../../lib/core/widgets/cnt_arrange_hidden.dart)
- História: [arrange_stories.dart](../../../../lib/widgetbook/stories/arrange_stories.dart)

```dart
CntPageScaffold(
  arrange: surface,
  blocks: {'alocacao': allocationCard, 'caminhos': paths},
)
```

## Relacionados

- [CntArrangeBlocks](cnt-arrange-blocks.md): o que a tela usa.
- [CntArrangeHiddenLine](cnt-arrange-hidden-line.md): a linha que lembra os ocultos fora do modo.

Conferido em 2027-01-02.
