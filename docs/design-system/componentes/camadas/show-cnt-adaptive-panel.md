# showCntAdaptivePanel

A camada do painel lateral, sem título nem rodapé. Serve a um conteúdo que já traz os dois.

![showCntAdaptivePanel no tema claro: a camada no computador e no celular, com conteúdo livre](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-adaptive-panel-claro.png#only-light)
![showCntAdaptivePanel no tema escuro: a camada no computador e no celular, com conteúdo livre](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/show-cnt-adaptive-panel-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fshowcntadaptivepanel%2Festados)

## Anatomia

1. **Véu** sobre a página.
2. **Conteúdo** (`builder`), na altura toda.
3. **Alça**, só na folha do celular.

**De onde vem a sombra.** Esta camada não desenha superfície: quem usa pinta o fundo com `CntElevation.floating`. A prancha mostra só um fundo liso.

## Variantes

| Parâmetro | Quando usar |
|---|---|
| `width` | O conteúdo precisa de mais que 560 px |
| `maxWidth` | O conteúdo não ganha nada com mais espaço |

**Largura da tela.** Como em [showCntRightDrawer](show-cnt-right-drawer.md): painel à direita a partir de 768 px, e folha abaixo disso. Aqui a folha tem sempre 90% da altura.

## Estados

| Estado | O que muda |
|---|---|
| Sobre outro painel | Cobre o primeiro, sem outro véu |
| Mudança de largura | Troca de forma sem perder o rascunho |

Não há `unsaved`: o conteúdo cuida da própria pergunta.

## Quando usar e quando não usar

Use para:

- uma tela inteira que abre como painel, com cabeçalho próprio.

Não use para:

- qualquer outro caso: use [showCntRightDrawer](show-cnt-right-drawer.md).

## Acessibilidade

- **Teclado:** o foco fica dentro, Esc fecha, e o foco volta a quem abriu.
- **Leitor de tela:** o conteúdo precisa dar nome à camada, com um título marcado como nome da rota.
- **Fechar:** o conteúdo precisa trazer o botão.
- **Movimento reduzido:** abre e fecha na hora.

## Tokens

- [Medidas](../../fundamentos/_gerado/size.md): `drawerMin`, `drawerMax` e `drawerFraction`. [Cor por papel](../../fundamentos/_gerado/color.md): `scrim` e `borderControl`.
- [Movimento](../../fundamentos/_gerado/motion.md): `slow` e `base`.

## Código

- Componente: [cnt_layers.dart](../../../../lib/core/widgets/cnt_layers.dart)
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
showCntAdaptivePanel<void>(
  context: context,
  builder: (_) => assetDetails,
)
```

## Relacionados

- [showCntRightDrawer](show-cnt-right-drawer.md): com cabeçalho, rodapé e aviso de alteração.

Conferido em 2027-01-02.
