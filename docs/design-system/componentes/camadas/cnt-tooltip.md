# CntTooltip

Uma frase curta sobre um controle. Aparece com o cursor em cima, no foco pelo teclado e no toque longo.

![CntTooltip no tema claro: um balão de texto aberto acima de um botão](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-tooltip-claro.png#only-light)
![CntTooltip no tema escuro: um balão de texto aberto acima de um botão](https://brunoborghi.github.io/comprei-no-topo-app/img/camadas/cnt-tooltip-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fcamadas%2Fcnttooltip%2Festados)

## Anatomia

1. **Controle** (`child`).
2. **Balão** com o texto (`message`), de até 280 px. Fica acima do controle, ou abaixo quando não cabe.

**De onde vem a sombra.** De `CntElevation.raised`.

## Variantes

Uma só. Com `message` vazia, não há balão.

`excludeFromSemantics` evita a leitura repetida quando o controle já diz o mesmo.

**Largura da tela.** É igual em toda largura. No celular, sem cursor, só o toque longo o mostra.

## Estados

| Estado | O que muda |
|---|---|
| Cursor em cima | O balão espera um instante antes de abrir |
| Foco pelo teclado | Abre na hora |
| Foco que volta depois de um clique | Não abre |

## Quando usar e quando não usar

Use para:

- o nome de um botão só com ícone. `CntIconButton` já traz;
- o atalho ou o detalhe de um controle.

Não use para:

- informação necessária: deixe na tela. No celular, quase ninguém a acharia;
- explicar um termo do mercado: use `CntTermHelp`;
- link, botão ou mais de uma frase: use [CntPopover](cnt-popover.md).

## Conteúdo

- Uma frase. Não repita o rótulo que já está à vista.

## Acessibilidade

- **Teclado:** aparece quando o controle recebe o foco e some quando ele perde.
- **Leitor de tela:** o texto é lido como dica do controle, salvo com `excludeFromSemantics`.
- **Toque:** o balão não recebe toque nem fica no caminho do cursor.
- **Movimento reduzido:** aparece e some na hora.

## Tokens

- [Elevação](../../fundamentos/_gerado/elevation.md): `CntElevation.raised`. [Raio](../../fundamentos/_gerado/radius.md): `control`. [Tipografia](../../fundamentos/_gerado/typography.md): `caption`.
- [Cor por papel](../../fundamentos/_gerado/color.md): `textPrimary`. [Espaço](../../fundamentos/_gerado/space.md): `x2`, `x3` e `x6`.
- [Movimento](../../fundamentos/_gerado/motion.md): `tooltipWait`, `base` e `fast`.

## Código

- Componente: [cnt_popover.dart](../../../../lib/core/widgets/cnt_popover.dart). As medidas estão em [cnt_interactive_theme.dart](../../../../lib/core/theme/cnt_interactive_theme.dart).
- História: [layer_stories.dart](../../../../lib/widgetbook/stories/layer_stories.dart)

```dart
CntTooltip(
  message: 'Média do que você pagou, com as taxas.',
  child: button,
)
```

## Relacionados

- [CntPopover](cnt-popover.md): conteúdo que se toca.

Conferido em 2027-01-02.
