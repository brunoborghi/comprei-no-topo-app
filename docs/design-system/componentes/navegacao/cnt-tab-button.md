# CntTabButton

Uma aba sozinha, com alvo, foco e traço. É a peça de [CntUnderlineTabs](cnt-underline-tabs.md) e da barra inferior do celular.

![CntTabButton no tema claro: uma aba selecionada e uma normal](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-tab-button-claro.png#only-light)
![CntTabButton no tema escuro: uma aba selecionada e uma normal](https://brunoborghi.github.io/comprei-no-topo-app/img/navegacao/cnt-tab-button-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fnavega%C3%A7%C3%A3o%2Fcnttabbutton%2Festados)

## Anatomia

1. **Conteúdo** (`child`), de quem usa.
2. **Linha de base** ou, na aba escolhida, o **traço** violeta.

## Variantes

| Opção | O que muda | Quando escolher |
|---|---|---|
| Normal | Linha de base e traço próprios | Abas dentro da página |
| `indicator` falso | Só a linha de base | Quem usa desenha o traço que desliza |
| `chrome` | Sem linha e com o foco da moldura | A barra inferior do app |

## Estados

| Estado | O que muda |
|---|---|
| Escolhida (`selected`) | Traço violeta. A cor do texto é de quem usa |
| Cursor em cima e pressionada | Véu cinza |
| Foco | Anel por dentro, porque a fila de abas recorta a borda |
| Desabilitada (`enabled` falso) | Esmaece. Sem exemplo no catálogo |

## Quando usar e quando não usar

Use para:

- construir outro controle de abas, dentro do design system.

Não use para:

- abas de uma tela: use [CntUnderlineTabs](cnt-underline-tabs.md), que alinha, rola e move o traço;
- um botão: use [CntButton](../acoes/cnt-button.md).

## Acessibilidade

- **Teclado:** Tab chega à aba; Enter e Espaço abrem. As setas são de quem reúne as abas.
- **Leitor de tela:** lê o conteúdo e se está escolhida.
- **Alvo de toque:** ao menos 44 px de altura e de largura.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `primary`, `borderFaint`, `focus`, `focusOnChrome`.
- [Medidas](../../fundamentos/_gerado/size.md): `touch`.
- [Traço](../../fundamentos/_gerado/stroke.md): `focus`.

## Código

- Componente: [cnt_tabs.dart](../../../../lib/core/widgets/cnt_tabs.dart)
- História: [navigation_stories.dart](../../../../lib/widgetbook/stories/navigation_stories.dart)

```dart
CntTabButton(
  selected: selected,
  onTap: open,
  child: Text('Resumo', style: context.cntText.body),
)
```

## Relacionados

- [CntUnderlineTabs](cnt-underline-tabs.md): as abas de uma tela.
- [CntDesktopSidebar](cnt-desktop-sidebar.md): a barra inferior, que usa esta peça.

Conferido em 2027-01-02.
