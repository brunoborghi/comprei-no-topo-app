# CntCardSurface

O card: a superfície que separa um assunto do fundo da página. Não tem título nem rodapé; quem precisa deles usa [CntSectionCard](cnt-section-card.md).

![CntCardSurface no tema claro: os cinco tons lado a lado e um card clicável escolhido entre três](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-card-surface-claro.png#only-light)
![CntCardSurface no tema escuro: os cinco tons lado a lado e um card clicável escolhido entre três](https://brunoborghi.github.io/comprei-no-topo-app/img/superficie/cnt-card-surface-escuro.png#only-dark)

[Abrir no catálogo](https://brunoborghi.github.io/comprei-no-topo-app/catalogo/#/?path=componentes%2Fsuperf%C3%ADcie%2Fcntcardsurface%2Festados)

## Anatomia

1. **Superfície:** fundo e borda de 1 px, conforme o tom. Não tem sombra.
2. **Conteúdo:** livre, com a margem interna da densidade em uso. `padding` troca a margem.

## Variantes

| Tom (`tone`) | Aparência | Quando escolher |
|---|---|---|
| `standard` | Fundo de card e borda discreta | O card comum. É o padrão |
| `featured` | Borda violeta | O item em destaque. Um por grupo |
| `inset` | Fundo um degrau acima, canto menor, sem borda | Um bloco dentro de outro card |
| `outline` | Só a borda, sem fundo | Agrupar sem pesar |
| `danger` | Borda vermelha | Uma área em que algo pode ser apagado |

## Estados

| Estado | O que muda |
|---|---|
| Clicável (`onTap`) | O card inteiro vira um botão |
| Cursor em cima | A borda fica mais forte |
| Pressionado | O card encolhe de leve |
| Escolhido (`selected`) | Fundo violeta suave e borda violeta de 2 px. O tamanho não muda |

## Quando usar e quando não usar

Use para:

- um assunto sem cabeçalho, ou com um cabeçalho próprio;
- uma opção grande, que se escolhe ou se abre com um toque.

Não use para:

- uma seção com título, ação ou rodapé: use [CntSectionCard](cnt-section-card.md);
- um item com ícone, título e seta: use [CntLinkCard](cnt-link-card.md);
- um card dentro de outro com a mesma aparência: o de dentro é `inset`;
- uma camada que flutua: use [CntPopover](../camadas/cnt-popover.md), [showCntDialog](../camadas/show-cnt-dialog.md) ou [showCntRightDrawer](../camadas/show-cnt-right-drawer.md).

## Acessibilidade

- **Teclado:** com `onTap`, Tab chega ao card, e Enter e Espaço acionam. O anel de foco fica em volta dele. Sem `onTap`, não recebe foco.
- **Leitor de tela:** clicável, é lido como um botão só, com todo o texto de dentro. Escolhido, isso também é dito.
- **Alvo de toque:** o card inteiro.
- **Contraste:** em alto contraste, `inset` ganha borda, e as bordas de `featured` e `danger` ficam na cor cheia.
- **Cor:** o tom não é lido. Diga no texto o que está em destaque ou em risco.

## Tokens

- [Cor por papel](../../fundamentos/_gerado/color.md): `card`, `elevated`, `borderSubtle`, `borderStrong`, `primaryBorder`, `primary`, `primarySoft`, `negative`.
- [Raio](../../fundamentos/_gerado/radius.md): `card`, e `panel` em `inset`.
- [Densidade](../../fundamentos/_gerado/density.md): `cardPadding`. [Espaço](../../fundamentos/_gerado/space.md): `x3` em `inset`.
- [Traço](../../fundamentos/_gerado/stroke.md): `focus`, na borda de quem está escolhido. [Movimento](../../fundamentos/_gerado/motion.md): `instant`.

## Código

- Componente: [cnt_card.dart](../../../../lib/core/widgets/cnt_card.dart)
- História: [surface_stories.dart](../../../../lib/widgetbook/stories/surface_stories.dart)

```dart
CntCardSurface(
  tone: CntCardTone.featured,
  child: Text('Conteúdo do card'),
)
```

## Relacionados

- [CntSectionCard](cnt-section-card.md): o mesmo card, com cabeçalho e rodapé.
- [CntLinkCard](cnt-link-card.md): o card que leva a algum lugar.
- [CntStage](cnt-stage.md): a superfície violeta da Travessia.

Conferido em 2027-01-02.
