# CntPopover

Um balão com conteúdo livre, preso a um botão. Serve a uma explicação curta ou a uns poucos controles.

![CntPopover no tema claro: um balão aberto abaixo do gatilho, sem seta e com seta](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-popover-claro.png#only-light)
![CntPopover no tema escuro: um balão aberto abaixo do gatilho, sem seta e com seta](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-popover-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fcntpopover%2Festados)

## Anatomia

1. **Gatilho** (`builder`), que recebe o foco e sabe se o balão está aberto.
2. **Balão** (`content`), com até 320 px de largura e rolagem quando não cabe.
3. **Seta** (`arrow`), opcional, apontando para o gatilho.

**De onde vem a sombra.** De `CntElevation.raised`, a camada dos menus.

## Variantes

| Parâmetro | Quando usar |
|---|---|
| `arrow` | O gatilho é pequeno ou está no meio de um texto |
| `anchorOf` | O balão aponta para uma parte do gatilho |
| `announce` | O conteúdo é só texto, e precisa ser lido ao abrir |
| `auto` | O app abre o balão sem a pessoa pedir. O foco fica onde estava |
| `maxWidth` | O conteúdo pede outra largura |

**Largura da tela.** Não muda de forma: no celular também é um balão. Ele respeita a margem da tela e abre para cima quando falta espaço embaixo.

## Estados

| Estado | O que muda |
|---|---|
| Aberto | O balão cresce a partir do gatilho |
| Fechado | Com Esc, um toque fora, outro toque no gatilho ou quando o foco sai |

## Quando usar e quando não usar

Use para:

- a ajuda de um termo, que já vem pronta em `CntTermHelp`;
- escolher colunas ou ajustar um gráfico.

Não use para:

- uma lista de ações ou de opções: use `CntActionMenu` ou `CntDropdown`;
- uma frase sobre um controle: use [CntTooltip](cnt-tooltip.md);
- um formulário: use [showCntRightDrawer](show-cnt-right-drawer.md).

Sobre o gráfico do TradingView, na Web, avise a página por `onOpenChanged`. O balão não é uma rota, e sem o aviso o gráfico continua a receber o ponteiro.

## Acessibilidade

- **Teclado:** o Tab passa do gatilho ao conteúdo, e sair dele fecha o balão. Esc fecha e devolve o foco ao gatilho.
- **Leitor de tela:** com `announce`, o texto é lido ao abrir.
- **Botão voltar do Android:** fecha o balão antes de sair da tela.
- **Movimento reduzido:** abre e fecha na hora.

## Tokens

- [Elevação](../../fundamentos/_gerado/elevation.md): `CntElevation.raised`. [Raio](../../fundamentos/_gerado/radius.md): `panel`.
- [Espaço](../../fundamentos/_gerado/space.md): `x1`, `x2` e `x4`. [Movimento](../../fundamentos/_gerado/motion.md): `base` para entrar e `fast` para sair.

## Código

- Componente: [cnt_popover.dart](../../../../lib/core/widgets/cnt_popover.dart)
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
CntPopover(
  announce: true,
  builder: (_, node, toggle, open) => CntButton.secondary(
    label: 'P/L',
    focusNode: node,
    selected: open,
    onPressed: toggle,
  ),
  content: (_) => const Text(explanation),
)
```

## Relacionados

- [CntTooltip](cnt-tooltip.md): uma frase, sem toque.

Conferido em 2027-01-02.
